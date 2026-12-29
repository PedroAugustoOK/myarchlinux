"""Validate directory theme discovery without the user's desktop or files."""
import importlib.util
import io
import tempfile
import json
import os
from pathlib import Path
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/theme_catalog.py"
spec = importlib.util.spec_from_file_location("directory_themes", ROOT)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class DirectoryThemeTest(unittest.TestCase):
    def test_updates_publish_only_complete_valid_pairs_and_retain_local_artwork(self):
        root = ROOT.parent / "appearance/themes"
        by_suffix = {suffix: name for name, suffix in module.PALETTE_SOURCES.items()}
        self.assertEqual(set(by_suffix.values()), set(module.PAIRED_THEMES))

        def source(url, timeout):
            suffix = url.split("/")[-3].removeprefix("omarchy-").removesuffix("-theme")
            data = (root / by_suffix[suffix] / "colors.toml").read_bytes()
            return io.BytesIO(data.replace(b"#E63950", b"#112233") + b'command = "ignored"')

        with (tempfile.TemporaryDirectory() as tmp, mock.patch.dict(os.environ, XDG_DATA_HOME=tmp),
              mock.patch.object(module, "urlopen", side_effect=source) as download):
            self.assertTrue(module.refresh_palettes())
            self.assertFalse(module.refresh_palettes())
            path = module.updates_path()
            saved = path.read_bytes()
            self.assertNotIn(b"command", saved)
            catalog = module.discover([root], module.PAIRED_THEMES, root, updates=module.read_updates())
            entry = next(entry for entry in catalog["themes"] if entry["id"] == "lula-dark")
            self.assertEqual(entry["colors"]["accent"], "#112233")
            self.assertEqual(entry["backgroundDir"], (root / "lula-dark/backgrounds").as_uri())
            for data in (b"bad", b"x" * 65537, b'mode = "light"'):
                download.side_effect = lambda *args, **kwargs: io.BytesIO(data)
                with self.assertRaises(ValueError):
                    module.refresh_palettes()
                self.assertEqual(path.read_bytes(), saved)
            path.write_text("broken")
            self.assertEqual(module.read_updates(), {})

    def test_owned_pairs_keep_modes_and_local_artwork(self):
        root = ROOT.parent / "appearance"
        source = json.loads((root / "themes.json").read_text())["themes"]
        with tempfile.TemporaryDirectory() as temporary, mock.patch.dict(os.environ, {"XDG_DATA_HOME": temporary}):
            local = Path(temporary) / "myarchlinux/theme-assets/oraculo-dark"
            (local / "backgrounds").mkdir(parents=True)
            (local / "preview.png").write_bytes(b"fixture")
            (local / "backgrounds/one.png").write_bytes(b"fixture")
            result = module.discover([root / "themes"], [entry["id"] for entry in source], root / "themes")
            pairs = {entry["id"]: entry for entry in result["themes"]}
            self.assertEqual(len(pairs), 6)
            for family in ("lula", "oraculo", "veredas"):
                for mode in ("light", "dark"):
                    entry = pairs[f"{family}-{mode}"]
                    self.assertEqual(entry["colors"]["mode"], mode)
                    self.assertEqual(entry["colors"]["iconTheme"], "Colloid")
                    self.assertNotIn("shell-gradient", entry["compatibility"])
            self.assertEqual(pairs["oraculo-dark"]["firstBackground"], (local / "backgrounds/one.png").as_uri())
            self.assertIn("missing-artwork", pairs["veredas-dark"]["compatibility"])

    def test_bundled_directory_migration_preserves_palettes(self):
        root = ROOT.parent / "appearance"
        source = json.loads((root / "themes.json").read_text())["themes"]
        result = module.discover([root / "themes"], [entry["id"] for entry in source], root / "themes")
        self.assertEqual(result["invalid"], [])
        self.assertEqual(len(result["themes"]), len(source))
        by_id = {item["id"]: item for item in result["themes"]}
        for entry in source:
            actual = by_id[entry["id"]]
            self.assertTrue(actual["bundled"])
            self.assertEqual(actual["name"], entry["name"])
            self.assertEqual(actual["artwork"], entry["artwork"])
            self.assertEqual(actual["colors"], entry["colors"])

    def test_modern_named_colors_and_fallbacks(self):
        result = module.translate({"background": "#1e1e2e", "foreground": "#cdd6f4",
                                   "accent": "#89b4fa", "red": "#f38ba8", "green": "#a6e3a1"})
        self.assertEqual(result["desktop"], "#1e1e2e")
        self.assertEqual(result["accent"], "#89b4fa")
        self.assertEqual(result["ansi"][1], "#f38ba8")
        self.assertEqual(len(result["ansi"]), 16)
        self.assertTrue(all(module.color(value) for value in result["ansi"]))
        self.assertEqual(module.translate({"background": "#101010", "foreground": "#eeeeee",
                          "icon_mark": "#f4b8e4"})["iconTheme"], "Colloid")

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
            (first / "test_theme+1" / "hyprland.lua").write_text("fixture")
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

    def test_light_mode_and_video_background(self):
        with tempfile.TemporaryDirectory() as temporary:
            theme = Path(temporary) / "light-theme"
            theme.mkdir()
            (theme / "colors.toml").write_text('background="#eeeedd"\nforeground="#333333"\nicon_mark="#ff1234"\n')
            (theme / "icons.theme").write_text("unused icon data")
            (theme / "light.mode").touch()
            (theme / "backgrounds").mkdir()
            (theme / "backgrounds/example.webm").touch()
            result = module.discover([temporary])["themes"][0]
            self.assertEqual(result["colors"]["mode"], "light")
            self.assertEqual(result["colors"]["iconTheme"], "Colloid")
            self.assertNotIn("application-overrides", result["compatibility"])
            self.assertTrue(result["firstBackground"].endswith("/example.webm"))

    def test_foot_template_colors_are_data_only(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            theme = root / "themes/example"
            theme.mkdir(parents=True)
            (theme / "colors.toml").write_text('background="#000000"\nforeground="#ffffff"\naccent="#204060"\n')
            template = root / "templates"
            template.mkdir()
            (template / "foot.ini.tpl").write_text(
                '[colors-dark]\nforeground={{ foreground_strip }}\n'
                'background={{ mix_strip background accent 50 }}\nregular1=cc0000\n'
                '[main]\nshell=/bin/false\n')
            result = module.discover([theme.parent], template_roots=[template])["themes"][0]
            self.assertEqual(result["colors"]["footOverrides"]["foreground"], "#ffffff")
            self.assertEqual(result["colors"]["footOverrides"]["background"], "#102030")
            self.assertEqual(result["colors"]["footOverrides"]["regular1"], "#cc0000")
            self.assertIn("foot-options", result["compatibility"])
            (theme / "foot.ini").write_text('[colors-dark]\nbackground=abcdef\n')
            direct = module.discover([theme.parent], template_roots=[template])["themes"][0]
            self.assertEqual(direct["colors"]["footOverrides"]["background"], "#abcdef")

    def test_template_expressions_are_bounded(self):
        values = {"background": "#000000", "foreground": "#ffffff",
                  "border": "rgba(112233ff) rgba(445566ff) 45deg"}
        rendered = module.render("{{ foreground_strip }} {{ mix_rgb background foreground 50 }}", values)
        self.assertEqual(rendered, "ffffff 128,128,128")
        self.assertEqual(module.render("{{ gradient_start border foreground }}", values), "#112233")
        self.assertEqual(module.render("{{ shell_gradient missing foreground }}", values), "#ffffff")
        self.assertIn('"rgba(112233ff)"', module.render("{{ hypr_gradient border foreground }}", values))
        with self.assertRaises(ValueError):
            module.render("{{ __import__ os }}", values)
        with self.assertRaises(ValueError):
            module.render("{{ mix background foreground 101 }}", values)

    def test_gradient_warning_tracks_invalid_values(self):
        with tempfile.TemporaryDirectory() as temporary:
            theme = Path(temporary) / "example"
            theme.mkdir()
            colors = theme / "colors.toml"
            base = 'background="#101010"\nforeground="#eeeeee"\n'
            colors.write_text(base + 'hyprland_active_border="rgba(112233ff) rgba(445566ff) 45deg"\n')
            valid = module.discover([temporary])["themes"][0]
            self.assertNotIn("shell-gradient", valid["compatibility"])
            self.assertIn("hyprActiveBorder", valid["colors"])
            colors.write_text(base + 'hyprland_active_border="invalid gradient"\n')
            invalid = module.discover([temporary])["themes"][0]
            self.assertIn("shell-gradient", invalid["compatibility"])
            self.assertNotIn("hyprActiveBorder", invalid["colors"])

    def test_shell_override_colors_and_unsupported_roles(self):
        with tempfile.TemporaryDirectory() as temporary:
            theme = Path(temporary) / "sample"
            theme.mkdir()
            (theme / "colors.toml").write_text('background="#101010"\nforeground="#eeeeee"\n')
            (theme / "shell.toml").write_text('[bar]\nbackground="#123456"\ntext="#abcdef"\n[lock]\ntext="#fff000"\n')
            (theme / "shell.menu.toml").write_text('background="#222222"\n')
            result = module.discover([temporary])["themes"][0]
            self.assertEqual(result["colors"]["bar"], "#123456")
            self.assertEqual(result["colors"]["barText"], "#abcdef")
            self.assertEqual(result["colors"]["frame"], "#222222")
            self.assertEqual(result["colors"]["footOverrides"]["background"], "#101010")
            self.assertIn("shell-options", result["compatibility"])


if __name__ == "__main__":
    unittest.main()
