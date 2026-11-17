"""Static checks of the synthetic tray menu's reachable source files."""
from pathlib import Path
import re
import unittest

ROOT=Path(__file__).resolve().parents[1]
class SyntheticTraySafety(unittest.TestCase):
    def test_menu_uses_no_real_tray_or_external_activations(self):
        preview=ROOT/'experiments/visual/preview'
        scene=(preview/'PreviewScene.qml').read_text()
        self.assertIn('Panels.TrayMenu',scene)
        for path in (preview/'panels/TrayMenu.qml',preview/'panels/TrayMenuItem.qml',preview/'imports/qs/Modules/Bar/Components/SyntheticTray.qml'):
            source=path.read_text()
            for forbidden in ('Quickshell.Services.SystemTray','QsMenuOpener','execDetached','Qt.openUrlExternally','XMLHttpRequest','file://'):
                self.assertNotIn(forbidden,source,path.name)
            self.assertIsNone(re.search(r'\bProcess\s*\{',source),path.name)
        self.assertNotIn('import Quickshell.Services.SystemTray',scene)
        self.assertIn('scene.recordTrayAction',scene)
