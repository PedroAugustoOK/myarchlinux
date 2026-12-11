"""Verify MyArch font selection in a disposable Fontconfig profile."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config/fontconfig/conf.d/60-myarch-fonts.conf"
FOOT = ROOT / "config/foot/myarch-fonts.ini"


@unittest.skipUnless(shutil.which("fc-match") and shutil.which("fc-query"), "Fontconfig is unavailable")
class TypographyTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="myarch-fonts-")
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        config = self.root / "config/fontconfig/conf.d"
        config.mkdir(parents=True)
        shutil.copy2(CONFIG, config / CONFIG.name)
        self.env = {"PATH": "/usr/bin:/bin", "LANG": "C.UTF-8", "HOME": str(self.root),
                    "XDG_CONFIG_HOME": str(self.root / "config"), "XDG_CACHE_HOME": str(self.root / "cache"),
                    "XDG_DATA_HOME": str(self.root / "data"), "GSETTINGS_BACKEND": "memory",
                    "DBUS_SESSION_BUS_ADDRESS": f"unix:path={self.root}/no-session-bus"}
        needed = ("IBM Plex Sans", "IBM Plex Mono", "Symbols Nerd Font Mono", "Noto Color Emoji")
        for family in needed:
            resolved = self.run_tool("fc-match", "--format", "%{family[0]}", family).strip()
            if resolved != family:
                self.skipTest(f"Required font is not installed: {family}")

    def run_tool(self, *args):
        return subprocess.run(args, env=self.env, capture_output=True, text=True, check=True, timeout=10).stdout

    def test_generic_faces_and_emoji_alias(self):
        for query, expected in (("sans-serif", "IBM Plex Sans"), ("monospace", "IBM Plex Mono"),
                                ("emoji", "Noto Color Emoji")):
            with self.subTest(query=query):
                self.assertEqual(self.run_tool("fc-match", "--format", "%{family[0]}", query), expected)

    def test_portuguese_nerd_and_emoji_fallback_are_shaped(self):
        script = '''
import json, gi
gi.require_version("Pango", "1.0"); gi.require_version("PangoCairo", "1.0")
from gi.repository import Pango, PangoCairo
results = []
for text in ("Olá, ação 123", "\\uf303", "😀"):
    context = PangoCairo.font_map_get_default().create_context()
    layout = Pango.Layout.new(context)
    layout.set_font_description(Pango.FontDescription.from_string("IBM Plex Mono 10"))
    layout.set_text(text, -1)
    iterator = layout.get_iter()
    families = []
    while True:
        run = iterator.get_run_readonly()
        if run is not None:
            families.append(run.item.analysis.font.describe().get_family())
        if not iterator.next_run():
            break
    results.append(families)
print(json.dumps(results))
'''
        result = subprocess.run(["/usr/bin/python", "-c", script], env=self.env, capture_output=True,
                                text=True, timeout=10)
        if result.returncode and ("Namespace PangoCairo not available" in result.stderr
                                  or "No module named 'gi'" in result.stderr):
            self.skipTest("PangoCairo is unavailable")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout), [["IBM Plex Mono"], ["Symbols Nerd Font Mono"], ["Noto Color Emoji"]])

    def test_foot_config_accepts_ordered_fallbacks(self):
        if not shutil.which("foot"):
            self.skipTest("Foot is unavailable")
        result = subprocess.run(["foot", "--check-config", "--config", str(FOOT)], env=self.env,
                                capture_output=True, text=True, timeout=10)
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
