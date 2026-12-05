"""Static isolation checks for the reachable synthetic System Usage components."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
PANELS = ROOT / 'experiments/visual/preview/panels'

class SyntheticUsageSafety(unittest.TestCase):
    def test_usage_components_have_no_hardware_or_process_access(self):
        scene = (ROOT / 'experiments/visual/preview/PreviewScene.qml').read_text()
        self.assertIn('Panels.SystemUsage', scene)
        self.assertRegex(scene, r'\bPanels\.SystemUsage\s*\{[^}]*\busageState\s*:\s*usageFixture\b')
        for name in ('SystemUsage.qml', 'UsageCard.qml', 'UsageRing.qml'):
            source = (PANELS / name).read_text()
            for forbidden in ('SystemStats', 'Quickshell', 'execDetached',
                              '/proc/', '/sys/', 'lscpu', 'nvidia-smi', 'lsblk',
                              'XMLHttpRequest', 'file://'):
                self.assertNotIn(forbidden, source, (name, forbidden))
            self.assertIsNone(re.search(r"\bProcess\s*\{", source), name)
