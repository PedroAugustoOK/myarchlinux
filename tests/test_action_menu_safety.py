"""Static safety check for the reachable synthetic action panel components."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
PANELS = ROOT / 'experiments/visual/preview/panels'

class InertActionMenus(unittest.TestCase):
    def test_reachable_menu_components_are_inert(self):
        scene = (ROOT / 'experiments/visual/preview/PreviewScene.qml').read_text()
        self.assertIn('Panels.PowerMenu', scene)
        self.assertIn('Panels.ScreenCapture', scene)
        self.assertNotIn('original/', scene)
        for name in ('PowerMenu.qml', 'ScreenCapture.qml', 'ActionMenu.qml'):
            source = (PANELS / name).read_text()
            for forbidden in ('Quickshell', 'Process', 'execDetached', 'RecorderService',
                              'systemctl', 'hyprctl', 'socat', 'grim', 'slurp', 'ffmpeg',
                              'wl-copy', 'wl-paste', 'Qt.openUrlExternally', 'file://'):
                self.assertNotIn(forbidden, source, (name, forbidden))
        self.assertIn('ActionMenu {', (PANELS / 'PowerMenu.qml').read_text())
        self.assertIn('ActionMenu {', (PANELS / 'ScreenCapture.qml').read_text())
        self.assertIn('onIntent: actionId => scene.lastActionIntent=', scene)
