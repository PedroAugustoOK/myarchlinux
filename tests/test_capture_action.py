"""Verify capture behavior without accessing a real display or clipboard."""
import importlib.util
import os
import tempfile
from pathlib import Path
import subprocess
import unittest
from unittest.mock import Mock, patch

path = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/capture_action.py"
spec = importlib.util.spec_from_file_location("capture_action", path)
capture = importlib.util.module_from_spec(spec)
spec.loader.exec_module(capture)


class CaptureTest(unittest.TestCase):
    def test_ocr_cancellation_without_copy(self):
        selection = subprocess.CompletedProcess(["slurp"], 1, "")
        with patch.object(capture, "run", return_value=selection) as runner:
            capture.perform("text")
        self.assertEqual(runner.call_count, 1)
        self.assertEqual(runner.call_args.kwargs["timeout"], 120)

    def test_ocr_copies_only_nonempty_text(self):
        responses = [
            subprocess.CompletedProcess([], 0, "10,20 100x50\n"),
            subprocess.CompletedProcess([], 0, b"private png"),
            subprocess.CompletedProcess([], 0, "Olá mundo\n".encode()),
            subprocess.CompletedProcess([], 0),
        ]
        with patch.object(capture, "notify") as notification, \
             patch.object(capture, "run", side_effect=responses) as runner:
            capture.perform("text")
        self.assertEqual(runner.call_args.kwargs["input"], "Olá mundo\n".encode())
        notification.assert_called_once()

    def test_empty_ocr_and_bad_color_do_not_copy(self):
        responses = [subprocess.CompletedProcess([], 0, "1,2 40x50"),
                     subprocess.CompletedProcess([], 0, b"png"),
                     subprocess.CompletedProcess([], 0, b"  ")]
        with patch.object(capture, "run", side_effect=responses) as runner:
            with self.assertRaises(ValueError):
                capture.perform("text")
        self.assertEqual(runner.call_count, 3)
        with patch.object(capture, "run", return_value=subprocess.CompletedProcess([], 0, b"not-a-color")) as runner:
            with self.assertRaises(ValueError):
                capture.perform("color")
        self.assertEqual(runner.call_count, 1)

    def test_sequential_cancel_then_text_and_color(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            bin_dir = root / "bin"
            bin_dir.mkdir()
            calls = root / "clipboard"
            scripts = {
                "slurp": '#!/bin/sh\nif [ -f "$XDG_RUNTIME_DIR/cancel" ]; then exit 1; fi\nprintf "1,2 10x10\n"\n',
                "grim": '#!/bin/sh\nprintf "image"\n',
                "tesseract": '#!/bin/sh\ncat >/dev/null\nprintf "texto teste"\n',
                "hyprpicker": '#!/bin/sh\nprintf "#112233\n"\n',
                "wl-copy": '#!/bin/sh\ncat >> "$XDG_RUNTIME_DIR/clipboard"\nprintf "\n" >> "$XDG_RUNTIME_DIR/clipboard"\n',
                "notify-send": '#!/bin/sh\nexit 0\n',
            }
            for name, contents in scripts.items():
                command = bin_dir / name
                command.write_text(contents)
                command.chmod(0o755)
            env = {**os.environ, "XDG_RUNTIME_DIR": str(root), "PATH": str(bin_dir) + ":/usr/bin"}
            def invoke(mode):
                return subprocess.run(["/usr/bin/python3", str(path), mode], env=env, capture_output=True, timeout=5)
            (root / "cancel").touch()
            self.assertEqual(invoke("text").returncode, 0)
            self.assertFalse(calls.exists())
            (root / "cancel").unlink()
            self.assertEqual(invoke("text").returncode, 0)
            self.assertEqual(invoke("color").returncode, 0)
            self.assertEqual(calls.read_text(), "texto teste\n#112233\n")

    def test_selector_receives_eof_when_parent_stdin_remains_open(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            binary = root / "bin"
            binary.mkdir()
            for name, body in {
                "slurp": 'cat >/dev/null; exit 1',
                "hyprpicker": 'cat >/dev/null; exit 1',
            }.items():
                program = binary / name
                program.write_text("#!/bin/sh\n" + body + "\n")
                program.chmod(0o755)
            env = {**os.environ, "XDG_RUNTIME_DIR": directory, "PATH": str(binary) + ":/usr/bin"}
            for mode in ("text", "color", "text"):
                process = subprocess.Popen(["/usr/bin/python3", str(path), mode], env=env,
                                           stdin=subprocess.PIPE, stdout=subprocess.DEVNULL,
                                           stderr=subprocess.DEVNULL)
                try:
                    self.assertEqual(process.wait(timeout=3), 0)
                finally:
                    if process.poll() is None:
                        process.kill()
                        process.wait()
                    process.stdin.close()

    def test_timeout_releases_lock_for_next_attempt(self):
        with tempfile.TemporaryDirectory() as directory:
            with patch.dict(os.environ, {"XDG_RUNTIME_DIR": directory}), \
                 patch.object(capture.sys, "argv", ["capture_action.py", "text"]), \
                 patch.object(capture, "run", side_effect=subprocess.TimeoutExpired("slurp", 120)):
                self.assertEqual(capture.main(), 1)
            color = [subprocess.CompletedProcess([], 0, b"#123456"),
                     subprocess.CompletedProcess([], 0)]
            with patch.dict(os.environ, {"XDG_RUNTIME_DIR": directory}), \
                 patch.object(capture.sys, "argv", ["capture_action.py", "color"]), \
                 patch.object(capture, "notify"), patch.object(capture, "run", side_effect=color):
                self.assertEqual(capture.main(), 0)

    def test_color_and_cancel(self):
        for output in (b"#aabbCC\n", b""):
            with self.subTest(output=output):
                responses = [subprocess.CompletedProcess([], 0, output),
                             subprocess.CompletedProcess([], 0)]
                with patch.object(capture, "notify") as notification, \
                     patch.object(capture, "run", side_effect=responses) as runner:
                    capture.perform("color")
                self.assertEqual(runner.call_count, 2 if output else 1)
                self.assertEqual(notification.call_count, 1 if output else 0)
                if output:
                    self.assertEqual(runner.call_args.kwargs["input"], b"#aabbCC")
