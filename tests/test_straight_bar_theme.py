"""Exercise theme application and Foot launch without a real compositor."""
import json
import importlib.util
import pty
import select
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar"
PALETTE = {"foreground": "#e9e1f1", "frame": "#1d1b25", "accent": "#cbb8f4", "border": "#51485f"}


class ThemeTest(unittest.TestCase):
    def test_existing_foot_receives_terminal_colors(self):
        spec = importlib.util.spec_from_file_location("theme_helper", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        master, slave = pty.openpty()
        try:
            with tempfile.TemporaryDirectory() as directory:
                process = Path(directory) / "123"
                (process / "fdinfo").mkdir(parents=True)
                (process / "comm").write_text("foot\n")
                number = Path(os.ttyname(slave)).name
                (process / "fdinfo/4").write_text(f"tty-index:\t{number}\n")
                module.retint_foot(PALETTE, proc_root=Path(directory))
                self.assertTrue(select.select([master], [], [], 1)[0])
                sequence = os.read(master, 4096)
                self.assertIn(b"\x1b]10;#e9e1f1\x07", sequence)
                self.assertIn(b"\x1b]11;#1d1b25\x07", sequence)
                self.assertIn(b"\x1b]12;#cbb8f4\x07", sequence)
        finally:
            os.close(master)
            os.close(slave)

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
                   "XDG_CACHE_HOME": str(root / "cache"),
                   "PATH": f"{fake}:/usr/bin:/bin", "THEME_TEST_OUTPUT": str(root / "output"),
                   "MYARCH_THEME_TEST_NO_RETINT": "1", "GSETTINGS_BACKEND": "memory"}
            result = subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(PALETTE)],
                                    env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            saved = json.loads((root / "config/myarchlinux/terminal-colors.json").read_text())
            self.assertEqual(saved, PALETTE)
            foot_config = root / "config/foot/foot.ini"
            self.assertIn("include=", foot_config.read_text())
            self.assertIn("background=1d1b25", (root / "config/myarchlinux/foot-colors.ini").read_text())
            css = root / "cache/myarchlinux/nautilus/colors.css"
            self.assertIn("--window-bg-color: #1d1b25;", css.read_text())
            self.assertIn("--accent-bg-color: #cbb8f4;", css.read_text())
            self.assertIn("rgb(cbb8f4)", (root / "output").read_text())
            subprocess.run([str(ROOT / "myarch-foot.py")], env=env, check=True)
            output = (root / "output").read_text()
            self.assertIn("colors-dark.background=1d1b25", output)
            self.assertIn("colors-dark.foreground=e9e1f1", output)
            foot_config.write_text("[main]\nfont=monospace\n")
            subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(PALETTE)], env=env, check=True)
            self.assertEqual(foot_config.read_text(), "[main]\nfont=monospace\n")
            invalid = {**PALETTE, "accent": 'bad"); dangerous'}
            self.assertNotEqual(subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(invalid)],
                                                env=env, capture_output=True).returncode, 0)
            self.assertEqual(json.loads((root / "config/myarchlinux/terminal-colors.json").read_text()), PALETTE)
            self.assertIn("--accent-bg-color: #cbb8f4;", css.read_text())
            invalid_tile = {**PALETTE, "tile": "red; invalid-css"}
            self.assertNotEqual(subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(invalid_tile)],
                                                env=env, capture_output=True).returncode, 0)
            self.assertIn("--accent-bg-color: #cbb8f4;", css.read_text())

    def test_icon_theme_selection_and_missing_fallback(self):
        spec = importlib.util.spec_from_file_location("theme_icons", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            old_env = dict(os.environ)
            try:
                os.environ["XDG_DATA_HOME"] = str(root)
                os.environ["XDG_DATA_DIRS"] = str(root / "empty")
                base = root / "icons/Colloid"
                (base / "places/scalable").mkdir(parents=True)
                (base / "index.theme").touch()
                (base / "places/scalable/folder.svg").touch()
                palette = {**PALETTE, "iconTheme": "MyArch-Colloid-Purple-Catppuccin"}
                self.assertEqual(module.available_icon_theme(palette), "Colloid")
                variant = root / "icons/MyArch-Colloid-Purple-Catppuccin"
                (variant / "places/scalable").mkdir(parents=True)
                (variant / "index.theme").touch()
                (variant / "places/scalable/folder.svg").touch()
                self.assertEqual(module.available_icon_theme(palette), palette["iconTheme"])
                with self.assertRaises(ValueError):
                    module.available_icon_theme({**palette, "iconTheme": "../../untrusted"})
                (base / "index.theme").unlink()
                (variant / "index.theme").unlink()
                self.assertIsNone(module.available_icon_theme(palette))
            finally:
                os.environ.clear()
                os.environ.update(old_env)


if __name__ == "__main__":
    unittest.main()
