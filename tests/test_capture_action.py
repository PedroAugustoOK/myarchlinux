"""Verify capture behavior without accessing a real display or clipboard."""
import importlib.util
from pathlib import Path
import subprocess
import unittest
from unittest.mock import Mock, patch

path = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/capture_action.py"
spec = importlib.util.spec_from_file_location("capture_action", path)
capture = importlib.util.module_from_spec(spec)
spec.loader.exec_module(capture)


class CaptureTest(unittest.TestCase):
    def test_ocr_cancellation_and_cleanup(self):
        freeze = Mock()
        freeze.poll.return_value = None
        selection = subprocess.CompletedProcess(["slurp"], 1, "")
        with patch.object(capture.subprocess, "Popen", return_value=freeze), \
             patch.object(capture.time, "sleep"), patch.object(capture, "run", return_value=selection) as run:
            capture.perform("text")
        self.assertEqual(run.call_count, 1)
        freeze.terminate.assert_called_once()
        freeze.wait.assert_called_once()

    def test_ocr_copies_only_nonempty_text(self):
        freeze = Mock()
        freeze.poll.return_value = None
        responses = [
            subprocess.CompletedProcess([], 0, "10,20 100x50\n"),
            subprocess.CompletedProcess([], 0, b"private png"),
            subprocess.CompletedProcess([], 0, "Olá mundo\n".encode()),
            subprocess.CompletedProcess([], 0),
        ]
        with patch.object(capture.subprocess, "Popen", return_value=freeze), \
             patch.object(capture.time, "sleep"), patch.object(capture, "notify") as notification, \
             patch.object(capture, "run", side_effect=responses) as runner:
            capture.perform("text")
        self.assertEqual(runner.call_args.kwargs["input"], "Olá mundo\n".encode())
        notification.assert_called_once()
        freeze.terminate.assert_called_once()

    def test_empty_ocr_and_bad_color_do_not_copy(self):
        freeze = Mock()
        freeze.poll.return_value = None
        responses = [subprocess.CompletedProcess([], 0, "1,2 40x50"),
                     subprocess.CompletedProcess([], 0, b"png"),
                     subprocess.CompletedProcess([], 0, b"  ")]
        with patch.object(capture.subprocess, "Popen", return_value=freeze), \
             patch.object(capture.time, "sleep"), patch.object(capture, "run", side_effect=responses) as runner:
            with self.assertRaises(ValueError):
                capture.perform("text")
        self.assertEqual(runner.call_count, 3)
        with patch.object(capture, "run", return_value=subprocess.CompletedProcess([], 0, b"not-a-color")) as runner:
            with self.assertRaises(ValueError):
                capture.perform("color")
        self.assertEqual(runner.call_count, 1)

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
