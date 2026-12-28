"""Exercise editor theme publication without installing or launching editors."""

import importlib.util
import json
import os
from pathlib import Path
import subprocess
import tempfile
import tomllib
import unittest
from unittest import mock


ROOT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar"
SPEC = importlib.util.spec_from_file_location("editor_palette_helper", ROOT / "apply_theme.py")
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)
PALETTES = {item["id"]: item["colors"] for item in
            json.loads((ROOT / "appearance/themes.json").read_text())["themes"]}


class EditorThemeTest(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.home = Path(temporary.name)
        self.config = self.home / "config"
        self.code = self.home / ".vscode/extensions" / MODULE.editor_theme.CODE_EXTENSION
        self.oss = self.home / ".vscode-oss/extensions" / MODULE.editor_theme.CODE_EXTENSION
        self.zed = self.config / "zed/themes/myarch.json"
        self.helix = self.config / "helix/themes/myarch.toml"
        self.enterContext(mock.patch.dict(os.environ, {"HOME": str(self.home), "XDG_CONFIG_HOME": str(self.config),
                                                       "MYARCH_THEME_TEST_NO_RETINT": "1"}, clear=True))
        self.hyprland = self.enterContext(mock.patch.object(MODULE.subprocess, "run",
                                           return_value=subprocess.CompletedProcess([], 0, "ok", "")))

    def test_active_palette_reaches_all_native_formats_and_preserves_preferences(self):
        user_settings = {
            self.config / "Code/User/settings.json": b'{\n  // User theme\n  "workbench.colorTheme": "Other",\n}\n',
            self.config / "zed/settings.json": b'{"theme":"Other"}\n',
            self.config / "helix/config.toml": b'# user config\ntheme = "personal"\n',
        }
        for path, content in user_settings.items():
            path.parent.mkdir(parents=True)
            path.write_bytes(content)

        for palette in PALETTES.values():
            result = MODULE.apply(palette)
            self.assertTrue(result["ok"])
            for editor in ("VS Code", "Code - OSS / VSCodium", "Zed", "Helix"):
                self.assertEqual(result["adapters"][editor], "saved")
            for directory in (self.code, self.oss):
                manifest = json.loads((directory / "package.json").read_text())
                themes = manifest["contributes"]["themes"]
                self.assertEqual({theme["uiTheme"] for theme in themes}, {"vs", "vs-dark"})
                for theme in themes:
                    data = json.loads((directory / theme["path"]).read_text())
                    self.assertEqual(data["colors"]["editor.background"], palette["frame"])
                    self.assertEqual(data["colors"]["editor.selectionBackground"], palette["selected"])
                    self.assertEqual(data["colors"]["terminal.ansiBrightWhite"], palette["ansi"][-1])
            zed = json.loads(self.zed.read_text())["themes"][0]
            self.assertEqual(zed["appearance"], palette["mode"])
            self.assertEqual(zed["style"]["editor.background"], palette["frame"])
            self.assertEqual(zed["style"]["players"][0]["selection"], palette["selected"])
            helix = tomllib.loads(self.helix.read_text())
            self.assertEqual(helix["ui.background"]["bg"], "frame")
            self.assertEqual(helix["palette"]["frame"], palette["frame"])

        for path, content in user_settings.items():
            self.assertEqual(path.read_bytes(), content)
        before = self.zed.stat().st_ino
        MODULE.apply(palette)
        self.assertEqual(self.zed.stat().st_ino, before)

    def test_editor_publication_isolated_from_rejected_palettes_and_file_conflicts(self):
        dark, light = PALETTES["veredas-dark"], PALETTES["oraculo-light"]
        self.zed.parent.mkdir(parents=True)
        self.zed.write_bytes(b'{"name":"Personal theme"}\n')
        target = self.home / "unrelated.toml"
        target.write_text("keep = true\n")
        self.helix.parent.mkdir(parents=True)
        self.helix.symlink_to(target)
        result = MODULE.apply(dark)
        self.assertTrue(result["ok"])
        self.assertEqual(result["adapters"]["Zed"], "failed")
        self.assertEqual(result["adapters"]["Helix"], "failed")
        self.assertEqual(result["adapters"]["VS Code"], "saved")
        self.assertEqual(self.zed.read_bytes(), b'{"name":"Personal theme"}\n')
        self.assertTrue(self.helix.is_symlink())
        self.assertEqual(target.read_text(), "keep = true\n")

        previous = (self.code / "dark.json").read_bytes()
        self.hyprland.return_value = subprocess.CompletedProcess([], 1, "", "rejected")
        self.assertFalse(MODULE.apply(light)["ok"])
        self.assertEqual((self.code / "dark.json").read_bytes(), previous)

        self.hyprland.return_value = subprocess.CompletedProcess([], 0, "ok", "")
        write = MODULE.atomic_write

        def interrupted(path, content, mode=None):
            if path == self.code / "light.json":
                raise OSError("test write failure")
            write(path, content, mode)

        with mock.patch.object(MODULE, "atomic_write", side_effect=interrupted):
            result = MODULE.apply(light)
        self.assertTrue(result["ok"])
        self.assertEqual(result["adapters"]["VS Code"], "failed")
        self.assertEqual(result["adapters"]["Code - OSS / VSCodium"], "saved")
        self.assertEqual((self.code / "dark.json").read_bytes(), previous)

    def test_fresh_profiles_and_opt_out(self):
        config = self.config / "myarchlinux/theme-integrations.json"
        config.parent.mkdir(parents=True)
        config.write_text('{"editors": false}')
        dark = PALETTES["veredas-dark"]
        self.assertTrue(MODULE.apply(dark)["ok"])
        self.assertFalse(self.code.exists())
        self.assertFalse(self.zed.exists())
        self.assertFalse(self.helix.exists())
        config.write_text('{"editors": true}')
        self.assertTrue(MODULE.apply(dark)["ok"])
        self.assertEqual(json.loads((self.config / "zed/settings.json").read_text()), {"theme": "MyArch"})
        self.assertEqual(tomllib.loads((self.config / "helix/config.toml").read_text()), {"theme": "myarch"})


if __name__ == "__main__":
    unittest.main()
