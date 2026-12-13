"""Fullscreen notification policy must distinguish maximized windows."""
import importlib.util
from pathlib import Path
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'experiments/visual/straight-bar/notification_fullscreen.py'
spec = importlib.util.spec_from_file_location('notification_fullscreen', SCRIPT)
context = importlib.util.module_from_spec(spec)
spec.loader.exec_module(context)


class NotificationFullscreenTest(unittest.TestCase):
    def test_hyprland_internal_fullscreen_modes(self):
        self.assertFalse(context.classify({}))
        self.assertFalse(context.classify({'fullscreen': 0}))
        self.assertFalse(context.classify({'fullscreen': 1}))
        self.assertTrue(context.classify({'fullscreen': 2}))
        self.assertTrue(context.classify({'fullscreen': 3}))
        self.assertIsNone(context.classify({'fullscreen': True}))
        self.assertIsNone(context.classify({'fullscreen': 5}))
        self.assertIsNone(context.classify({'fullscreenClient': 2}))
        self.assertIsNone(context.classify(None))


if __name__ == '__main__':
    unittest.main()
