"""Validate directory theme discovery without the user's desktop or files."""
import importlib.util
import tempfile
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/theme_catalog.py"
spec = importlib.util.spec_from_file_location("directory_themes", ROOT)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class DirectoryThemeTest(unittest.TestCase):
    def test_modern_named_colors_and_fallbacks(self):
        result = module.translate({"background": "#1e1e2e", "foreground": "#cdd6f4",
                                   "accent": "#89b4fa", "red": "#f38ba8", "green": "#a6e3a1"})
        self.assertEqual(result["desktop"], "#1e1e2e")
        self.assertEqual(result["accent"], "#89b4fa")
        self.assertEqual(result["ansi"][1], "#f38ba8")
        self.assertEqual(len(result["ansi"]), 16)
        self.assertTrue(all(module.color(value) for value in result["ansi"]))

    def test_legacy_alacritty_palette(self):
        normal = {name: f"0x{i:06x}" for i, name in enumerate(module.NAMES)}
        result = module.translate(module.legacy_palette({"colors": {"normal": normal,
            "primary": {"background": "0x112233", "foreground": "#eeeeee"}}}))
        self.assertEqual(result["desktop"], "#112233")
        self.assertEqual(result["ansi"][1], "#000001")
        self.assertEqual(result["ansi"][9], "#000001")
        with self.assertRaises(ValueError):
            module.legacy_palette({"colors": {"normal": {}}})

    def test_roots_precedence_preview_background_and_invalid(self):
        with tempfile.TemporaryDirectory() as temporary:
            base = Path(temporary)
            first, second = base / "first", base / "second"
            for root in (first, second):
                theme = root / "test_theme+1"
                theme.mkdir(parents=True)
                (theme / "colors.toml").write_text('background="#101010"\nforeground="#eeeeee"\n')
            (first / "test_theme+1" / "preview.png").write_bytes(b"fixture")
            (first / "test_theme+1" / "backgrounds").mkdir()
            (first / "test_theme+1" / "backgrounds/one.png").write_bytes(b"fixture")
            (first / "test_theme+1" / "foot.ini").write_text("fixture")
            broken = first / "broken"
            broken.mkdir()
            (broken / "colors.toml").write_text("not valid toml")
            (first / "link").symlink_to(first / "test_theme+1", target_is_directory=True)
            result = module.discover([first, second])
            self.assertEqual([item["id"] for item in result["themes"]], ["test_theme+1"])
            theme = result["themes"][0]
            self.assertTrue(theme["preview"].endswith("/preview.png"))
            self.assertTrue(theme["backgroundDir"].endswith("/backgrounds"))
            self.assertTrue(theme["firstBackground"].endswith("/backgrounds/one.png"))
            self.assertIn("application-overrides", theme["compatibility"])
            self.assertEqual(result["invalid"], ["broken"])
            self.assertEqual(module.discover([first], ["test_theme+1"])["themes"], [])

    def test_invalid_color_rejected(self):
        with self.assertRaises(ValueError):
            module.translate({"background": "not-a-color", "foreground": "#ffffff"})
        for original in ("#123456", "123456", "#123456aa", "0x123456", "0xff123456", 0x123456,
                         "rgb(18, 52, 86)", "rgba(18,52,86,0.5)"):
            self.assertEqual(module.color(original), "#123456")
        self.assertIsNone(module.color("rgb(999,0,0)"))

    def test_light_mode_and_video_warning(self):
        with tempfile.TemporaryDirectory() as temporary:
            theme = Path(temporary) / "light-theme"
            theme.mkdir()
            (theme / "colors.toml").write_text('background="#eeeedd"\nforeground="#333333"\n')
            (theme / "light.mode").touch()
            (theme / "backgrounds").mkdir()
            (theme / "backgrounds/example.webm").touch()
            result = module.discover([temporary])["themes"][0]
            self.assertEqual(result["colors"]["mode"], "light")
            self.assertIn("animated-backgrounds", result["compatibility"])


if __name__ == "__main__":
    unittest.main()
