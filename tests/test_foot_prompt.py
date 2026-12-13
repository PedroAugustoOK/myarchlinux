"""Check the optional Foot prompt effect in isolated interactive shells."""
import os
from pathlib import Path
import pty
import select
import subprocess
import tempfile
import time
import unittest

PROMPT = Path(__file__).resolve().parents[1] / "config/bash/myarch-prompt.bash"


class FootPrompt(unittest.TestCase):
    def session(self, term, preview=False):
        with tempfile.TemporaryDirectory() as directory:
            rc = Path(directory) / "bashrc"
            rc.write_text(f'PS1="BASE> "\nsource "{PROMPT}"\n')
            master, slave = pty.openpty()
            env = {**os.environ, "HOME": directory, "TERM": term, "HISTFILE": "/dev/null"}
            env.pop("MYARCH_FOOT_MINFLAIR_PREVIEW", None)
            if preview:
                env["MYARCH_FOOT_MINFLAIR_PREVIEW"] = "1"
                subprocess.run(["git", "init", "-q", "-b", "preview-branch", directory], check=True)
            process = subprocess.Popen(["/usr/bin/bash", "--noprofile", "--rcfile", str(rc), "-i"],
                                       stdin=slave, stdout=slave, stderr=slave, env=env, cwd=directory, start_new_session=True)
            os.close(slave)
            try:
                result = b""
                target = ("" if preview else "❯").encode() if term == "foot" else b"BASE> "
                deadline = time.monotonic() + 5
                while target not in result and time.monotonic() < deadline:
                    if select.select([master], [], [], .1)[0]:
                        result += os.read(master, 65536)
                self.assertIn(target, result)
                os.write(master, b"printf 'COMMAND_DONE\\n'\n")
                deadline = time.monotonic() + 5
                while b"COMMAND_DONE\r\n" not in result and time.monotonic() < deadline:
                    if select.select([master], [], [], .1)[0]:
                        result += os.read(master, 65536)
                self.assertIn(b"COMMAND_DONE\r\n", result)
                os.write(master, b"exit\n")
                process.wait(timeout=5)
                self.assertEqual(process.returncode, 0)
                return result
            finally:
                if process.poll() is None:
                    process.kill()
                    process.wait()
                os.close(master)

    def test_animation_once_and_command_output(self):
        result = self.session("foot")
        self.assertEqual(result.count(b"\x1b[2K"), 4)
        self.assertIn("━━━━━━━━━━━━━━".encode(), result)

    def test_preview_prompt_shows_git_and_accepts_commands(self):
        result = self.session("foot", preview=True)
        self.assertIn(b"preview-branc", result)
        self.assertIn("󰉋".encode(), result)

    def test_other_terminal_keeps_original_prompt(self):
        result = self.session("xterm-256color")
        self.assertNotIn("━━".encode(), result)
        self.assertIn(b"BASE> ", result)

    def test_noninteractive_execution_does_not_animate(self):
        env = {**os.environ, "TERM": "foot"}
        result = subprocess.check_output(["bash", "-c", f'source "{PROMPT}"; printf clean'], env=env)
        self.assertEqual(result, b"clean")
