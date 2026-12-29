"""Exercise isolated Codex profile management with synthetic credentials."""
import base64
import json
import os
from pathlib import Path
import stat
import subprocess
import tempfile
import time
import unittest


ROOT = Path(__file__).resolve().parents[1]
HELPER = ROOT / 'tools/cx-add'
SWITCH = ROOT / 'tools/cx-switch'


def auth(subject, account, *, refreshed=None):
    payload = base64.urlsafe_b64encode(json.dumps({'sub': subject}).encode()).decode().rstrip('=')
    data = {'auth_mode': 'chatgpt', 'tokens': {'id_token': 'e30.' + payload + '.signature',
            'access_token': 'synthetic-access', 'refresh_token': 'synthetic-refresh', 'account_id': account}}
    if refreshed:
        data['last_refresh'] = refreshed
        data['tokens']['refresh_token'] += refreshed
    return data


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
import json, os, pathlib, sys, time
if sys.argv[1] == '--no-daemon':
    pathlib.Path(os.environ['TEST_CALLED']).write_text(json.dumps(sys.argv[2:]))
    if 'TEST_WAIT' in os.environ:
        while not pathlib.Path(os.environ['TEST_WAIT']).exists():
            time.sleep(0.01)
    sys.exit(0)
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

    def run_add(self, number, *, renew=False, **overrides):
        flags = ['--renew'] if renew else []
        return subprocess.run([str(HELPER), *flags, str(number)], env={**self.env, **overrides}, text=True,
                              capture_output=True, timeout=10)

    def run_switch(self, number, *args):
        return subprocess.run([str(SWITCH), str(number), *args], env=self.env, text=True,
                              capture_output=True, timeout=10)

    def save(self, path, data):
        path.write_text(json.dumps(data))

    def test_switch_follows_identity_and_preserves_the_refreshed_outgoing_profile(self):
        old = auth('active', 'shared', refreshed='2026-12-16T01:00:00Z')
        fresh = auth('active', 'shared', refreshed='2026-12-28T01:00:00Z')
        other = auth('other', 'shared', refreshed='2026-12-20T01:00:00Z')
        first = self.profiles / '1-label.json'
        second = self.profiles / '2.json'
        marker = self.home / 'active_account'
        self.save(first, old)
        self.save(second, other)
        self.save(self.active, fresh)
        marker.write_text('2\n')

        result = self.run_switch(1, 'resume', '--last')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(self.active.read_text()), fresh)
        self.assertEqual(json.loads(Path(self.env['TEST_CALLED']).read_text()), ['resume', '--last'])
        self.assertEqual(json.loads(first.read_text()), fresh)
        later = auth('active', 'shared', refreshed='2026-12-29T01:00:00Z')
        self.save(self.active, later)
        marker.write_text('2\n')

        result = self.run_switch(2)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(first.read_text()), later)
        self.assertEqual(json.loads(self.active.read_text()), other)
        self.assertEqual(stat.S_IMODE(self.active.stat().st_mode), 0o600)
        self.assertEqual(marker.read_text(), '2\n')
        result = self.run_switch(1)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(self.active.read_text()), later)

    def test_unknown_active_identity_preserves_credentials(self):
        saved = self.profiles / '1.json'
        self.save(saved, auth('someone-else', 'account-1'))
        original = self.active.read_bytes(), saved.read_bytes()
        result = self.run_switch(1)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual((self.active.read_bytes(), saved.read_bytes()), original)
        self.assertFalse((self.root / 'called').exists())

    def test_renewal_keeps_the_number_and_selects_the_newer_saved_login(self):
        old = auth('active', 'account-1', refreshed='2026-12-16T01:00:00Z')
        fresh = auth('active', 'account-1', refreshed='2026-12-29T01:00:00Z')
        saved = self.profiles / '1-label.json'
        self.save(saved, old)
        self.save(self.active, old)
        original = saved.read_bytes()
        other = auth('other', 'account-1', refreshed='2026-12-29T01:00:00Z')
        result = self.run_add(1, renew=True, TEST_AUTH=json.dumps(other))
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(saved.read_bytes(), original)
        initial_active = self.active.read_bytes()
        result = self.run_add(1, renew=True, TEST_AUTH=json.dumps(fresh))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.active.read_bytes(), initial_active)
        self.assertEqual(json.loads(saved.read_text()), fresh)
        result = self.run_switch(1)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(self.active.read_text()), fresh)

    def test_switch_refuses_concurrent_switch_and_releases_the_lock(self):
        self.save(self.profiles / '1.json', auth('active', 'account-1'))
        self.save(self.profiles / '2.json', auth('other', 'account-2'))
        release = self.root / 'release'
        with subprocess.Popen([str(SWITCH), '1'], env={**self.env, 'TEST_WAIT': str(release)},
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True) as session:
            try:
                deadline = time.monotonic() + 5
                while not (self.root / 'called').exists() and time.monotonic() < deadline:
                    self.assertIsNone(session.poll())
                    time.sleep(0.01)
                self.assertTrue((self.root / 'called').exists())
                result = self.run_switch(2)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn('other cx-switch session', result.stderr)
                self.assertEqual((self.home / 'active_account').read_text(), '1\n')
            finally:
                release.touch()
                session.communicate(timeout=5)
        result = self.run_switch(2)
        self.assertEqual(result.returncode, 0, result.stderr)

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
