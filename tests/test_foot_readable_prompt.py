"""Exercise the Foot prompt in isolated interactive Bash sessions."""
import os
from pathlib import Path
import pty
import select
import subprocess
import tempfile
import time
import unittest

PROMPT = Path(__file__).resolve().parents[1] / 'config/bash/myarch-prompt.bash'


class FootPrompt(unittest.TestCase):
    def session(self, directory, term='foot'):
        rc = Path(directory).parent / 'bashrc'
        rc.write_text(f"PS1='BASE> '\nsource '{PROMPT}'\n")
        master, slave = pty.openpty()
        env = {**os.environ, 'HOME': str(Path(directory).parent), 'TERM': term,
               'HISTFILE': '/dev/null'}
        process = subprocess.Popen(['bash', '--noprofile', '--rcfile', str(rc), '-i'],
                                   cwd=directory, env=env, stdin=slave, stdout=slave,
                                   stderr=slave, start_new_session=True)
        os.close(slave)
        try:
            output = b''
            target = '❯'.encode() if term == 'foot' else b'BASE> '
            deadline = time.monotonic() + 5
            while target not in output and time.monotonic() < deadline:
                if select.select([master], [], [], .1)[0]:
                    output += os.read(master, 65536)
            self.assertIn(target, output)
            os.write(master, b"printf 'COMMAND_DONE\\n'\n")
            deadline = time.monotonic() + 5
            while b'COMMAND_DONE\r\n' not in output and time.monotonic() < deadline:
                if select.select([master], [], [], .1)[0]:
                    output += os.read(master, 65536)
            self.assertIn(b'COMMAND_DONE\r\n', output)
            os.write(master, b'exit\n')
            process.wait(timeout=5)
            return output
        finally:
            if process.poll() is None:
                process.kill()
                process.wait()
            os.close(master)

    def test_git_branch_and_directory_are_not_executed(self):
        with tempfile.TemporaryDirectory() as temp:
            directory = Path(temp) / '$(touch${IFS}DIRECTORY_INJECTED)'
            directory.mkdir()
            subprocess.run(['git', 'init', '-q', '-b', '$(touch${IFS}BRANCH_INJECTED)',
                            str(directory)], check=True)
            output = self.session(directory)
            self.assertIn(b'$(touch${IFS}BRANCH_INJECTED)', output)
            self.assertFalse((directory / 'BRANCH_INJECTED').exists())
            self.assertFalse((directory / 'DIRECTORY_INJECTED').exists())

    def test_non_git_and_other_terminal(self):
        with tempfile.TemporaryDirectory() as temp:
            directory = Path(temp) / 'plain'
            directory.mkdir()
            self.assertIn(b'plain', self.session(directory))
            self.assertIn(b'BASE> ', self.session(directory, term='xterm-256color'))

    def test_noninteractive_shell_is_unchanged(self):
        env = {**os.environ, 'TERM': 'foot'}
        output = subprocess.check_output(['bash', '-c', f'source "{PROMPT}"; printf clean'], env=env)
        self.assertEqual(output, b'clean')
