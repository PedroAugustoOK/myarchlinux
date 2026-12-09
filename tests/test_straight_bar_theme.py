"""Exercise theme application and Foot launch without a real compositor."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar"
PALETTE = {"foreground": "#e9e1f1", "frame": "#1d1b25", "accent": "#cbb8f4", "border": "#51485f"}


class ThemeTest(unittest.TestCase):
    def test_theme_and_terminal_use_selected_colors(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            fake = root / "bin"
            fake.mkdir()
            for program in ("hyprctl", "foot"):
                path = fake / program
                path.write_text("#!/bin/sh\nprintf '%s\\n' \"$@\" > \"$THEME_TEST_OUTPUT\"\n"
                                + ("echo ok\n" if program == "hyprctl" else ""))
                path.chmod(0o755)
            env = {**os.environ, "XDG_CONFIG_HOME": str(root / "config"),
                   "PATH": f"{fake}:/usr/bin:/bin", "THEME_TEST_OUTPUT": str(root / "output")}
            result = subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(PALETTE)],
                                    env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            saved = json.loads((root / "config/myarchlinux/terminal-colors.json").read_text())
            self.assertEqual(saved, PALETTE)
            self.assertIn("rgb(cbb8f4)", (root / "output").read_text())
            subprocess.run([str(ROOT / "myarch-foot.py")], env=env, check=True)
            output = (root / "output").read_text()
            self.assertIn("colors-dark.background=1d1b25", output)
            self.assertIn("colors-dark.foreground=e9e1f1", output)
            invalid = {**PALETTE, "accent": 'bad"); dangerous'}
            self.assertNotEqual(subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(invalid)],
                                                env=env, capture_output=True).returncode, 0)
            self.assertEqual(json.loads((root / "config/myarchlinux/terminal-colors.json").read_text()), PALETTE)


if __name__ == "__main__":
    unittest.main()
