"""Test recording selection, cancellation and graceful stop with fake tools."""
import os
from pathlib import Path
import select
import subprocess
import tempfile
import time
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/screenrecord.py"
SCREENSHOT = SCRIPT.with_name("screenshot.sh")


class RecordingTest(unittest.TestCase):
    def test_screenshot_default_and_override(self):
        with tempfile.TemporaryDirectory(prefix="myarch pictures ") as directory:
            root = Path(directory)
            tool = root / "omasnap"
            tool.write_text("""#!/bin/sh
printf '%s\\n' "$OMASNAP_SCREENSHOT_DIR" "$@"
""")
            tool.chmod(0o755)
            env = {**os.environ, "HOME": str(root), "PATH": str(root) + ":/usr/bin:/bin"}
            env.pop("OMASNAP_SCREENSHOT_DIR", None)
            result = subprocess.run([str(SCREENSHOT), "region"], env=env, text=True,
                                    capture_output=True, check=True)
            self.assertEqual(result.stdout.splitlines(), [str(root / "Pictures/Screenshots"), "region"])
            env["OMASNAP_SCREENSHOT_DIR"] = str(root / "custom")
            result = subprocess.run([str(SCREENSHOT)], env=env, text=True,
                                    capture_output=True, check=True)
            self.assertEqual(result.stdout.strip(), str(root / "custom"))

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
