"""Test recording selection, cancellation and graceful stop with fake tools."""
import os
import importlib.util
import json
from pathlib import Path
import select
import shutil
import subprocess
import tempfile
import time
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/screenrecord.py"
SCREENSHOT = SCRIPT.with_name("screenshot.sh")


class RecordingTest(unittest.TestCase):
    def test_visible_window_rectangles_exclude_hidden_and_private_labels(self):
        spec = importlib.util.spec_from_file_location("myarch_screenrecord", SCRIPT)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        monitors = [{"activeWorkspace": {"id": 2}, "specialWorkspace": {"id": 0}}]
        clients = [
            {"mapped": True, "visible": True, "at": [-120, 25], "size": [300, 200], "title": "private"},
            {"mapped": True, "visible": False, "at": [0, 0], "size": [500, 500]},
            {"mapped": True, "hidden": True, "visible": True, "at": [0, 0], "size": [1, 1]},
            {"mapped": True, "workspace": {"id": 2}, "at": [10, 15], "size": [640, 480]},
            {"mapped": True, "workspace": {"id": 5}, "at": [0, 0], "size": [640, 480]},
            {"mapped": True, "visible": True, "at": [0, 0], "size": [0, 20]},
        ]
        self.assertEqual(module.visible_rectangles(clients, monitors),
                         b"-120,25 300x200\n10,15 640x480\n")

    def test_smart_selection_and_audio_modes(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            tools = root / "bin"
            tools.mkdir()
            (tools / "hyprctl").write_text(
                "#!/usr/bin/python3\nimport json,sys\n"
                "v = [{'activeWorkspace':{'id':2},'specialWorkspace':{'id':0}}] if sys.argv[-1]=='monitors' else "
                "[{'mapped':True,'visible':True,'at':[12,34],'size':[320,240],'title':'private'}]\n"
                "print(json.dumps(v))\n")
            (tools / "slurp").write_text(
                "#!/usr/bin/python3\nimport os,pathlib,sys\n"
                "pathlib.Path(os.environ['HOME'],'selector-input').write_bytes(sys.stdin.buffer.read())\n"
                "pathlib.Path(os.environ['HOME'],'selector-args').write_text(' '.join(sys.argv[1:]))\n"
                "print('320x240+12+34')\n")
            (tools / "gpu-screen-recorder").write_text(
                "#!/usr/bin/python3\nimport json,os,pathlib,signal,sys,time\n"
                "pathlib.Path(os.environ['HOME'],'recorder-args').write_text(json.dumps(sys.argv[1:]))\n"
                "output=pathlib.Path(sys.argv[sys.argv.index('-o')+1])\n"
                "signal.signal(signal.SIGINT,lambda *_:sys.exit(0))\n"
                "output.write_bytes(b'video')\n"
                "while True: time.sleep(.1)\n")
            for path in tools.iterdir(): path.chmod(0o755)
            env = {**os.environ, "PATH": str(tools) + ":/usr/bin:/bin", "HOME": str(root), "XDG_RUNTIME_DIR": str(root)}
            for mode, source in (("silent", None), ("system", "default_output"),
                                 ("microphone", "default_input"), ("both", "default_output|default_input")):
                with self.subTest(audio=mode):
                    args_path = root / "recorder-args"
                    args_path.unlink(missing_ok=True)
                    process = subprocess.Popen([str(SCRIPT), "start", "smart", mode], env=env,
                                               stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                    try:
                        for _ in range(100):
                            if args_path.exists() and subprocess.run([str(SCRIPT), "status"], env=env,
                                    capture_output=True, text=True).stdout.strip() == "recording": break
                            time.sleep(.05)
                        self.assertTrue(args_path.exists(), "recorder did not start")
                        arguments = json.loads(args_path.read_text())
                        self.assertEqual(arguments[arguments.index("-w") + 1], "region")
                        self.assertEqual(arguments[arguments.index("-region") + 1], "320x240+12+34")
                        self.assertEqual((root / "selector-input").read_bytes(), b"12,34 320x240\n")
                        self.assertIn("-o", (root / "selector-args").read_text())
                        if source is None: self.assertNotIn("-a", arguments)
                        else: self.assertEqual(arguments[arguments.index("-a") + 1], source)
                        result = subprocess.run([str(SCRIPT), "toggle"], env=env, capture_output=True, text=True, timeout=3)
                        self.assertEqual(result.stdout.strip(), "stopping")
                        _, error = process.communicate(timeout=5)
                        self.assertEqual(process.returncode, 0, error.decode())
                    finally:
                        if process.poll() is None:
                            process.kill()
                            process.wait()

    def test_screenshot_default_and_override(self):
        with tempfile.TemporaryDirectory(prefix="myarch pictures ") as directory:
            root = Path(directory)
            tool = root / "omasnap"
            tool.write_text("""#!/bin/sh
printf '%s\\n' "$OMASNAP_SCREENSHOT_DIR" "$@"
""")
            tool.chmod(0o755)
            bash = root / "bash"
            bash.symlink_to(shutil.which("bash"))
            config = root / "config"
            config.mkdir()
            env = {**os.environ, "HOME": str(root), "XDG_CONFIG_HOME": str(config), "PATH": str(root)}
            env.pop("OMASNAP_SCREENSHOT_DIR", None)

            def launch(*args):
                return subprocess.run([str(SCREENSHOT), *args], env=env, text=True,
                                      capture_output=True, check=True).stdout.splitlines()

            self.assertEqual(launch("region"), [str(root / "Pictures/Screenshots"), "region"])
            env["OMASNAP_SCREENSHOT_DIR"] = str(root / "custom")
            self.assertEqual(launch(), [str(root / "custom")])

            resolver = shutil.which("xdg-user-dir")
            if not resolver:
                self.skipTest("xdg-user-dir is required for XDG Pictures resolution")
            (root / "xdg-user-dir").symlink_to(resolver)
            folders = config / "user-dirs.dirs"
            self.assertEqual(launch(), [str(root / "custom")])
            env.pop("OMASNAP_SCREENSHOT_DIR")
            for value, expected in (
                ("$HOME/Imagens", root / "Imagens"),
                ("$HOME/写真 de famille/", root / "写真 de famille"),
                (str(root / "custom images"), root / "custom images"),
                ("$HOME/", root / "Pictures"),
            ):
                with self.subTest(pictures=value):
                    folders.write_text(f'XDG_PICTURES_DIR="{value}"\n')
                    self.assertEqual(launch(), [str(expected / "Screenshots")])

    def test_region_recording_and_stop(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            tools = root / "bin"
            tools.mkdir()
            (tools / "slurp").write_text("#!/bin/sh\nprintf '320x240+0+0\\n'\n")
            (tools / "gpu-screen-recorder").write_text(
                "#!/usr/bin/python3\nimport pathlib,signal,sys,time\n"
                "output=pathlib.Path(sys.argv[sys.argv.index('-o')+1])\n"
                "output.write_bytes(b'video')\n"
                "signal.signal(signal.SIGINT,lambda *_:sys.exit(0))\n"
                "while True: time.sleep(.1)\n")
            for path in tools.iterdir():
                path.chmod(0o755)
            env = {**os.environ, "PATH": str(tools) + ":/usr/bin:/bin",
                   "HOME": str(root), "XDG_RUNTIME_DIR": str(root)}
            watcher = subprocess.Popen([str(SCRIPT), "status", "--watch"], env=env,
                                       stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            def expect_state(expected):
                deadline = time.monotonic() + 5
                while time.monotonic() < deadline:
                    ready, _, _ = select.select([watcher.stdout], [], [], .2)
                    if ready and watcher.stdout.readline().decode().strip() == expected:
                        return
                self.fail(f"Watcher did not report {expected}")
            expect_state("idle")
            process = subprocess.Popen([str(SCRIPT), "start", "region", "silent"], env=env,
                                       stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            try:
                output = root / "Videos/Screenrecordings"
                for _ in range(100):
                    if output.exists() and list(output.glob("*.mp4")):
                        break
                    time.sleep(.05)
                self.assertEqual(len(list(output.glob("*.mp4"))), 1)
                result = subprocess.run([str(SCRIPT), "status"], env=env, capture_output=True, text=True, timeout=3)
                self.assertEqual(result.stdout.strip(), "recording")
                expect_state("recording")
                second = subprocess.run([str(SCRIPT), "start", "region", "silent"], env=env, timeout=3)
                self.assertEqual(second.returncode, 0)
                result = subprocess.run([str(SCRIPT), "toggle"], env=env, capture_output=True, text=True, timeout=3)
                self.assertEqual(result.stdout.strip(), "stopping")
                _, error = process.communicate(timeout=5)
                self.assertEqual(process.returncode, 0, error.decode())
                self.assertEqual(list(output.glob("*.mp4"))[0].read_bytes(), b"video")
                result = subprocess.run([str(SCRIPT), "toggle"], env=env, capture_output=True, text=True, timeout=3)
                self.assertEqual(result.stdout.strip(), "idle")
                result = subprocess.run([str(SCRIPT), "status"], env=env, capture_output=True, text=True, timeout=3)
                self.assertEqual(result.stdout.strip(), "idle")
                expect_state("idle")
            finally:
                if process.poll() is None:
                    process.kill()
                    process.wait()
                watcher.terminate()
                watcher.communicate(timeout=3)

    def test_cancel_smart_selection_closes_stdin_and_never_starts_recording(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "hyprctl").write_text("#!/bin/sh\nprintf '[]'\n")
            (root / "slurp").write_text(
                "#!/usr/bin/python3\nimport os,pathlib,sys,time\n"
                "sys.stdin.buffer.read()\n"
                "pathlib.Path(os.environ['HOME'],'ready').touch()\n"
                "time.sleep(30)\n")
            for program in root.iterdir(): program.chmod(0o755)
            env = {**os.environ, "PATH": str(root) + ":/usr/bin:/bin",
                   "HOME": str(root), "XDG_RUNTIME_DIR": str(root)}
            process = subprocess.Popen([str(SCRIPT), "start", "smart", "both"], env=env,
                                       stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            try:
                for _ in range(100):
                    if (root / "ready").exists(): break
                    time.sleep(.05)
                self.assertTrue((root / "ready").exists(), "selector did not receive EOF")
                status = subprocess.run([str(SCRIPT), "status"], env=env, capture_output=True, text=True, timeout=3)
                self.assertEqual(status.stdout.strip(), "selecting")
                result = subprocess.run([str(SCRIPT), "toggle"], env=env, capture_output=True, text=True, timeout=3)
                self.assertEqual(result.stdout.strip(), "stopping")
                process.communicate(timeout=5)
                self.assertEqual(process.returncode, 0)
                self.assertFalse((root / "Videos").exists())
            finally:
                if process.poll() is None:
                    process.kill()
                    process.wait()

    def test_stop_during_selection(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            tool = root / "slurp"
            tool.write_text("#!/usr/bin/python3\nimport time\ntime.sleep(30)\n")
            tool.chmod(0o755)
            env = {**os.environ, "PATH": str(root) + ":/usr/bin:/bin",
                   "HOME": str(root), "XDG_RUNTIME_DIR": str(root)}
            process = subprocess.Popen([str(SCRIPT), "start", "region", "silent"],
                                       env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            try:
                socket_path = root / "myarchlinux/screenrecord.sock"
                for _ in range(100):
                    if socket_path.exists():
                        break
                    time.sleep(.02)
                time.sleep(.1)
                status = subprocess.run([str(SCRIPT), "status"], env=env,
                                        capture_output=True, text=True, timeout=3)
                self.assertEqual(status.stdout.strip(), "selecting")
                result = subprocess.run([str(SCRIPT), "toggle"], env=env,
                                        capture_output=True, text=True, timeout=3)
                self.assertEqual(result.stdout.strip(), "stopping")
                process.communicate(timeout=5)
                self.assertEqual(process.returncode, 0)
                self.assertFalse((root / "Videos").exists())
                status = subprocess.run([str(SCRIPT), "status"], env=env,
                                        capture_output=True, text=True, timeout=3)
                self.assertEqual(status.stdout.strip(), "idle")
            finally:
                if process.poll() is None:
                    process.kill()
                    process.wait()

    def test_recorder_failure_is_reported(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for name, content in {
                "slurp": "printf '320x240+0+0\\n'\n",
                "gpu-screen-recorder": "exit 2\n",
            }.items():
                program = root / name
                program.write_text("#!/bin/sh\n" + content)
                program.chmod(0o755)
            env = {**os.environ, "PATH": str(root) + ":/usr/bin:/bin",
                   "HOME": str(root), "XDG_RUNTIME_DIR": str(root)}
            result = subprocess.run([str(SCRIPT), "start", "region", "silent"],
                                    env=env, capture_output=True, text=True, timeout=5)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("gravação", result.stderr)

    def test_cancelled_selection_does_not_create_video(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            tool = root / "slurp"
            tool.write_text("#!/bin/sh\nexit 1\n")
            tool.chmod(0o755)
            env = {**os.environ, "PATH": str(root) + ":/usr/bin:/bin",
                   "HOME": str(root), "XDG_RUNTIME_DIR": str(root)}
            result = subprocess.run([str(SCRIPT), "start", "region", "audio"], env=env, timeout=5)
            self.assertEqual(result.returncode, 0)
            self.assertFalse((root / "Videos").exists())


if __name__ == "__main__":
    unittest.main()
