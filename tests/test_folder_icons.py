"""Folder-only Colloid overlays are isolated, licensed and never overwrite data."""
from concurrent.futures import ThreadPoolExecutor
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest import mock


ROOT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar"
spec = importlib.util.spec_from_file_location("myarch_folder_icons", ROOT / "folder_icons.py")
folders = importlib.util.module_from_spec(spec)
spec.loader.exec_module(folders)

SVG = (b'<svg><style>.ColorScheme-Highlight { color:#60c0f0; }</style>'
       b'<path fill="currentColor"/></svg>')
SMALL = b'<svg><path fill="#363636"/></svg>'
OUTLINE = (b'<svg><style>.ColorScheme-Text { color:#363636; }</style>'
           b'<path class="ColorScheme-Text" fill="currentColor"/></svg>')


class FolderIconsTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="myarch-folders-test-")
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name) / "icons"
        self.base = self.root / "Colloid"
        for size in folders.SIZES:
            (self.base / "places" / size).mkdir(parents=True)
        (self.base / "index.theme").write_text("[Icon Theme]\nName=Colloid\n")
        (self.base / "LICENSE").write_text("GNU GENERAL PUBLIC LICENSE\nVersion 3\n")
        (self.base / "places/scalable/folder.svg").write_bytes(SVG)
        (self.base / "places/scalable/user-home.svg").write_bytes(SVG)
        (self.base / "places/scalable/folder-home.svg").symlink_to("user-home.svg")
        (self.base / "places/scalable/user-identity.svg").write_bytes(SVG)
        (self.base / "places/16/folder.svg").write_bytes(SMALL)
        (self.base / "apps/scalable").mkdir(parents=True)
        (self.base / "apps/scalable/example.svg").write_bytes(SVG)

    def test_paired_accents_recolor_only_folder_artwork(self):
        themes = json.loads((ROOT / "appearance/themes.json").read_text())["themes"]
        names = []
        for theme in themes:
            accent = theme["colors"]["accent"].lower()
            name = folders.ensure(self.base, self.root, accent)
            names.append(name)
            result = self.root / name
            self.assertIn("Inherits=Colloid", (result / "index.theme").read_text())
            self.assertEqual((result / "places/scalable/folder.svg").read_bytes(),
                             SVG.replace(b"#60c0f0", accent.encode()))
            self.assertEqual((result / "places/scalable/folder-home.svg").read_bytes(),
                             (result / "places/scalable/user-home.svg").read_bytes())
            self.assertEqual((result / "places/16/folder.svg").read_bytes(), SMALL)
            self.assertFalse((result / "places/scalable/user-identity.svg").exists())
            self.assertFalse((result / "apps").exists())
            self.assertEqual((result / "LICENSE").read_bytes(), (self.base / "LICENSE").read_bytes())
            self.assertIn(accent, (result / "MYARCH-NOTICE.txt").read_text())
            self.assertEqual(folders.ensure(self.base, self.root, accent), name)
        self.assertEqual(len(set(names)), 6)
        self.assertEqual((self.base / "places/scalable/folder.svg").read_bytes(), SVG)
        self.assertEqual((self.base / "apps/scalable/example.svg").read_bytes(), SVG)

    def test_changed_or_colliding_files_are_preserved(self):
        name = folders.ensure(self.base, self.root, "#537b3f")
        variant = self.root / name
        altered = variant / "places/scalable/folder.svg"
        altered.write_text("user change")
        with self.assertRaises(ValueError):
            folders.ensure(self.base, self.root, "#537b3f")
        self.assertEqual(altered.read_text(), "user change")
        (self.base / "places/scalable/folder.svg").write_bytes(SVG + b"<!-- changed -->")
        replacement = folders.ensure(self.base, self.root, "#537b3f")
        self.assertNotEqual(name, replacement)
        self.assertEqual(altered.read_text(), "user change")

    def test_chooser_recolors_only_small_regular_folder_outlines(self):
        places = self.base / "places/16"
        (places / "folder.svg").write_bytes(OUTLINE)
        (places / "folder-documents.svg").symlink_to("folder.svg")
        (places / "folder-documents-symbolic.svg").write_bytes(OUTLINE)
        parent = folders.ensure(self.base, self.root, "#91b77d")
        name = folders.ensure_chooser(self.base, self.root, "#dce6d8", parent)
        variant = self.root / name
        self.assertIn(f"Inherits={parent}", (variant / "index.theme").read_text())
        self.assertEqual((variant / "places/16/folder.svg").read_bytes(),
                         OUTLINE.replace(b"#363636", b"#dce6d8"))
        self.assertEqual((variant / "places/16/folder-documents.svg").read_bytes(),
                         (variant / "places/16/folder.svg").read_bytes())
        self.assertFalse((variant / "places/16/folder-documents-symbolic.svg").exists())
        self.assertFalse((variant / "places/scalable/folder.svg").exists())
        self.assertEqual((self.root / parent / "places/16/folder.svg").read_bytes(), OUTLINE)
        self.assertEqual((places / "folder.svg").read_bytes(), OUTLINE)
        self.assertEqual(folders.ensure_chooser(self.base, self.root, "#dce6d8", parent), name)

    def test_concurrent_creation_and_invalid_sources(self):
        with ThreadPoolExecutor(max_workers=2) as pool:
            names = list(pool.map(lambda _: folders.ensure(self.base, self.root, "#537b3f"), range(2)))
        self.assertEqual(names[0], names[1])
        with self.assertRaises(ValueError):
            folders.ensure(self.base, self.root, "../../bad")
        (self.base / "LICENSE").unlink()
        with self.assertRaises(OSError):
            folders.ensure(self.base, self.root, "#537b3f")
        self.assertTrue((self.root / names[0]).is_dir())

    def test_external_folder_symlink_is_not_read(self):
        outside = Path(self.temporary.name) / "outside.svg"
        outside.write_bytes(SVG)
        (self.base / "places/scalable/folder-external.svg").symlink_to(outside)
        with self.assertRaises(ValueError):
            folders.ensure(self.base, self.root, "#537b3f")
        self.assertEqual(outside.read_bytes(), SVG)
        self.assertEqual(list(self.root.glob("MyArch-Colloid-Folders-*")), [])

    def test_external_svg_resource_is_rejected(self):
        icon = self.base / "places/scalable/folder.svg"
        icon.write_bytes(SVG.replace(b"</svg>", b'<image href="https://example.invalid/image"/></svg>'))
        with self.assertRaises(ValueError):
            folders.ensure(self.base, self.root, "#537b3f")
        self.assertEqual(list(self.root.glob("MyArch-Colloid-Folders-*")), [])

    def test_theme_switch_and_failed_application_restore_icon_setting(self):
        helper_spec = importlib.util.spec_from_file_location("myarch_folder_theme_helper", ROOT / "apply_theme.py")
        helper = importlib.util.module_from_spec(helper_spec)
        helper_spec.loader.exec_module(helper)
        (self.base / "places/16/folder.svg").write_bytes(OUTLINE)
        state = {"color-scheme": "default", "icon-theme": "Colloid"}

        def setting(action, key, value=None):
            if action == "get":
                return state[key]
            state[key] = value

        temp = Path(self.temporary.name)
        chooser_css = temp / "cache/myarchlinux/file-chooser/colors.css"
        env = {"HOME": str(temp), "XDG_DATA_HOME": str(temp), "XDG_DATA_DIRS": str(temp / "empty"),
               "XDG_CONFIG_HOME": str(temp / "config"), "XDG_CACHE_HOME": str(temp / "cache"),
               "DBUS_SESSION_BUS_ADDRESS": "unix:path=/private", "MYARCH_THEME_TEST_NO_RETINT": "1"}
        themes = json.loads((ROOT / "appearance/themes.json").read_text())["themes"]
        with mock.patch.dict(os.environ, env, clear=True), mock.patch.object(helper, "setting", side_effect=setting), \
                mock.patch.object(helper.subprocess, "run", return_value=subprocess.CompletedProcess([], 0, "ok", "")) as run:
            for entry in themes:
                result = helper.apply(entry["colors"])
                self.assertTrue(result["ok"], result)
                self.assertEqual(result["adapters"]["Folder icons"], "applied")
                self.assertIn(entry["colors"]["accent"][1:].lower(), state["icon-theme"])
                self.assertTrue((self.root / state["icon-theme"] / "index.theme").is_file())
                foreground = entry["colors"]["foreground"][1:].lower()
                self.assertIn(f'-gtk-icon-theme: "MyArch-Colloid-Chooser-{foreground}-', chooser_css.read_text())
            previous = dict(state)
            previous_chooser = chooser_css.read_bytes()
            run.return_value = subprocess.CompletedProcess([], 1, "", "injected compositor failure")
            result = helper.apply(themes[0]["colors"])
            self.assertFalse(result["ok"])
            self.assertEqual(result["stage"], "Hyprland")
            self.assertEqual(state, previous)
            self.assertEqual(chooser_css.read_bytes(), previous_chooser)


if __name__ == "__main__":
    unittest.main()
