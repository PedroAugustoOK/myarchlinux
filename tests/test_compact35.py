"""Risk-focused compact interaction checks in an isolated Qt window."""
from pathlib import Path
import tempfile
import unittest

from qt_runner import RUNNER, run_qt_tests

ROOT = Path(__file__).resolve().parents[1]

class Compact35Test(unittest.TestCase):
    def test_compact_interactions(self):
        if not RUNNER.exists():
            self.skipTest('Qt6 qmltestrunner unavailable')
        with tempfile.TemporaryDirectory(prefix='myarch-compact35-') as home:
            env = {'HOME': home, 'XDG_CONFIG_HOME': home+'/config', 'XDG_CACHE_HOME': home+'/cache',
                   'XDG_RUNTIME_DIR': home, 'QT_QPA_PLATFORM': 'offscreen', 'QT_QUICK_BACKEND': 'software',
                   'QT_SCALE_FACTOR': '1', 'DBUS_SESSION_BUS_ADDRESS': 'unix:path=/nonexistent',
                   'PATH': '/usr/bin:/bin', 'LANG': 'C'}
            run = run_qt_tests(
                [str(RUNNER), '-input', str(ROOT/'tests/compact35'), '-import',
                 str(ROOT/'experiments/visual/preview/imports')],
                cwd=ROOT, env=env, timeout=45, heading="Compact Qt Quick Test output",
            )
            self.assertEqual(run.returncode, 0, run.stdout)
            self.assertIn('PASS   : qmltestrunner::CompactAccessibility35::test_negative_clip_control', run.stdout)
            for name in ('test_calendar_keyboard_navigation', 'test_dashboard_nested_wheel', 'test_dashboard_keyboard_controls',
                         'test_latest_input_focus', 'test_music_keyboard_seek', 'test_notification_history_header_keyboard',
                         'test_notification_group_keyboard_toggle', 'test_notification_group_child_keyboard',
                         'test_notification_child_focus_on_resize', 'test_notification_child_keyboard_dismissal',
                         'test_clipboard_keyboard_in_short_viewport', 'test_launcher_action_in_short_viewport',
                         'test_usage_selectors_in_short_viewport', 'test_calendar_shell_in_short_viewport',
                         'test_long_tray_menu_in_short_viewport', 'test_wallpaper_gallery_in_short_viewport'):
                self.assertIn('PASS   : qmltestrunner::CompactAccessibility35::' + name, run.stdout)
            for tag in ('immediate', 'loader-ready', 'gallery-ready'):
                self.assertIn(f'PASS   : qmltestrunner::CompactAccessibility35::test_wallpaper_loader_lifecycle({tag})',
                              run.stdout)
            self.assertNotIn('TypeError:', run.stdout)
