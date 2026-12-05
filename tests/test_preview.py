"""Headless preview checks: no compositor, D-Bus or user configuration."""
from pathlib import Path
import tempfile
import unittest

from qt_runner import RUNNER, run_qt_tests

ROOT = Path(__file__).resolve().parents[1]

class PreviewTest(unittest.TestCase):
    def test_preview(self):
        if not RUNNER.exists():
            self.skipTest('Qt6 qmltestrunner unavailable')
        with tempfile.TemporaryDirectory(prefix='myarch-preview-') as home:
            env={'HOME':home, 'XDG_CONFIG_HOME':home+'/config', 'XDG_CACHE_HOME':home+'/cache',
                 'XDG_RUNTIME_DIR':home, 'QT_QPA_PLATFORM':'offscreen', 'QT_QUICK_BACKEND':'software', 'QT_SCALE_FACTOR':'1',
                 'DBUS_SESSION_BUS_ADDRESS':'unix:path=/nonexistent', 'PATH':'/usr/bin:/bin', 'LANG':'C'}
            run = run_qt_tests(
                [str(RUNNER), '-input', str(ROOT/'tests/preview'), '-import',
                 str(ROOT/'experiments/visual/preview/imports')],
                cwd=ROOT, env=env, timeout=75, heading="Integrated preview Qt Quick Test output",
            )
            self.assertEqual(run.returncode,0,run.stdout)
            self.assertRegex(run.stdout,r'Totals: [0-9]+ passed, 0 failed, 0 skipped')
            self.assertIn('PASS   : qmltestrunner::IntegratedIslandPreview::test_layout_and_interactions',run.stdout)
            self.assertIn('PASS   : qmltestrunner::IntegratedIslandPreview::test_animated_interruption',run.stdout)
            self.assertIn('PASS   : qmltestrunner::IntegratedIslandPreview::test_right_modes_and_switch',run.stdout)
            self.assertIn('PASS   : qmltestrunner::IntegratedIslandPreview::test_animated_target_switch',run.stdout)
            for name in ('test_center_geometry_and_loader','test_three_target_coordination','test_center_interruption_and_pending'):
                self.assertIn('PASS   : qmltestrunner::IntegratedIslandPreview::'+name,run.stdout)
            self.assertIn('PASS   : qmltestrunner::IntegratedIslandPreview::test_workspace_synthetic_states',run.stdout)
            self.assertIn('PASS   : qmltestrunner::SyntheticWallpaper::test_geometry_search_keyboard_and_intent',run.stdout)
            self.assertIn('PASS   : qmltestrunner::SyntheticWallpaper::test_window_shortcut_and_escape',run.stdout)
            for scenario in ('overlap', 'arrival', 'disable-motion'):
                self.assertIn(f'PASS   : qmltestrunner::NotificationCenter::test_pending_removals_survive_regrouping({scenario})',
                              run.stdout)
            self.assertIn('PASS   : qmltestrunner::NotificationCenter::test_pending_removal_settles_on_teardown', run.stdout)
            self.assertNotIn('TypeError:',run.stdout)
