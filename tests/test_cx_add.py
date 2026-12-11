"""Exercise isolated profile registration using only synthetic credentials."""
import base64
import json
import os
from pathlib import Path
import stat
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
HELPER = ROOT / 'tools/cx-add'


def auth(subject, account):
    payload = base64.urlsafe_b64encode(json.dumps({'sub': subject}).encode()).decode().rstrip('=')
    return {'auth_mode': 'chatgpt', 'tokens': {'id_token': 'e30.' + payload + '.signature',
            'access_token': 'synthetic-access', 'refresh_token': 'synthetic-refresh', 'account_id': account}}


class AddProfileTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='cx-add-test-')
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.home = self.root / 'codex'; self.home.mkdir(mode=0o700)
        self.profiles = self.home / 'accounts'; self.profiles.mkdir(mode=0o700)
        self.active = self.home / 'auth.json'
        self.active.write_text(json.dumps(auth('active', 'account-1')))
        self.bin = self.root / 'bin'; self.bin.mkdir()
        self.fake = self.bin / 'codex'
        self.fake.write_text('''#!/usr/bin/python3
import json, os, pathlib, sys
assert sys.argv[1:] == ["login", "--device-auth", "-c", 'cli_auth_credentials_store="file"']
assert "OPENAI_API_KEY" not in os.environ and "CODEX_ACCESS_TOKEN" not in os.environ
assert os.environ["DBUS_SESSION_BUS_ADDRESS"].endswith("/no-session-bus")
pathlib.Path(os.environ["TEST_CALLED"]).touch()
mode = os.environ.get("TEST_LOGIN", "ok")
if mode == "failed": sys.exit(9)
auth = pathlib.Path(os.environ["CODEX_HOME"]) / "auth.json"
auth.write_text("broken" if mode == "broken" else os.environ["TEST_AUTH"])
''')
        self.fake.chmod(0o755)
        self.env = {**os.environ, 'CODEX_HOME': str(self.home), 'PATH': str(self.bin) + ':/usr/bin:/bin',
                    'TEST_CALLED': str(self.root / 'called'), 'TEST_AUTH': json.dumps(auth('two', 'account-2')),
                    'OPENAI_API_KEY': 'synthetic-environment-key', 'CODEX_ACCESS_TOKEN': 'synthetic-environment-token'}

    def run_add(self, number, **overrides):
        return subprocess.run([str(HELPER), str(number)], env={**self.env, **overrides}, text=True,
                              capture_output=True, timeout=10)

    def test_two_different_profiles_preserve_active_session(self):
        original = self.active.read_bytes()
        result = self.run_add(2)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads((self.profiles / '2.json').read_text()), auth('two', 'account-2'))
        self.assertEqual(stat.S_IMODE((self.profiles / '2.json').stat().st_mode), 0o600)
        self.assertEqual(self.active.read_bytes(), original)
        self.assertFalse(list(self.home.glob('.cx-login-*')))
        result = self.run_add(3, TEST_AUTH=json.dumps(auth('three', 'account-3')))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads((self.profiles / '3.json').read_text()), auth('three', 'account-3'))
        self.assertEqual(self.active.read_bytes(), original)

    def test_existing_number_is_not_overwritten_or_logged_in(self):
        existing = self.profiles / '2-other.json'; existing.write_text('preserve')
        result = self.run_add(2)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(existing.read_text(), 'preserve')
        self.assertFalse((self.root / 'called').exists())

    def test_duplicate_account_is_not_saved_and_login_is_preserved(self):
        (self.profiles / '1.json').write_text(json.dumps(auth('two', 'account-2')))
        result = self.run_add(2)
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse((self.profiles / '2.json').exists())
        staging, = self.home.glob('.cx-login-2-*')
        self.assertTrue((staging / 'auth.json').is_file())
        self.assertEqual(stat.S_IMODE(staging.stat().st_mode), 0o700)
        self.assertNotIn('synthetic-access', result.stderr + result.stdout)

    def test_failed_login_cleans_empty_workspace_and_preserves_invalid_auth(self):
        result = self.run_add(2, TEST_LOGIN='failed')
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(list(self.home.glob('.cx-login-*')))
        result = self.run_add(2, TEST_LOGIN='broken')
        self.assertNotEqual(result.returncode, 0)
        staging, = self.home.glob('.cx-login-2-*')
        self.assertEqual((staging / 'auth.json').read_text(), 'broken')
        self.assertFalse((self.profiles / '2.json').exists())

    def test_private_directory_and_valid_number_required(self):
        self.profiles.chmod(0o755)
        self.assertNotEqual(self.run_add(2).returncode, 0)
        self.assertFalse((self.root / 'called').exists())
        self.assertNotEqual(self.run_add('0').returncode, 0)


if __name__ == '__main__':
    unittest.main()
