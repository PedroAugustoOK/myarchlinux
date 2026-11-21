"""Risk-focused compact interaction checks in an isolated Qt window."""
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
RUNNER = Path('/usr/lib/qt6/bin/qmltestrunner')

class Compact35Test(unittest.TestCase):
    def test_compact_interactions(self):
        if not RUNNER.exists():
            self.skipTest('Qt6 qmltestrunner unavailable')
        with tempfile.TemporaryDirectory(prefix='myarch-compact35-') as home:
            env = {'HOME': home, 'XDG_CONFIG_HOME': home+'/config', 'XDG_CACHE_HOME': home+'/cache',
                   'XDG_RUNTIME_DIR': home, 'QT_QPA_PLATFORM': 'offscreen', 'QT_QUICK_BACKEND': 'software',
                   'QT_SCALE_FACTOR': '1', 'DBUS_SESSION_BUS_ADDRESS': 'unix:path=/nonexistent',
                   'PATH': '/usr/bin:/bin', 'LANG': 'C'}
            run = subprocess.run([str(RUNNER), '-input', str(ROOT/'tests/compact35'), '-import',
                                  str(ROOT/'experiments/visual/preview/imports')], cwd=ROOT, env=env,
                                 stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=30)
            print('\nCompact 35 Qt output:\n'+run.stdout, flush=True)
            self.assertEqual(run.returncode, 0, run.stdout)
            self.assertIn('PASS   : qmltestrunner::CompactAccessibility35::test_negative_clip_control', run.stdout)
            self.assertNotIn('TypeError:', run.stdout)
