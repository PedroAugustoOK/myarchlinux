"""Verify reviewed snapshot exchange and category documentation."""
import importlib.util
from pathlib import Path
import re
import subprocess
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("migration", ROOT / "tools/deploy-hyprland-modules.py")
migration = importlib.util.module_from_spec(spec)
spec.loader.exec_module(migration)


class HyprlandModulesTest(unittest.TestCase):
    def test_manifest_and_guides(self):
        root = migration.SOURCE / "hyprland"
        entry = (root / "hyprland.lua").read_text()
        categories = re.findall(r'"(\w+)"', entry.split("local categories = {")[1].split("}")[0])
        self.assertCountEqual(categories, [p.stem for p in (root / "defaults").glob("*.lua")])
        for name in categories:
            guide = ROOT / "docs/project/hyprland" / (name + ".md")
            self.assertIn(f"{name}.lua", guide.read_text())
        bindings = (root / "defaults/bindings.lua").read_text()
        self.assertCountEqual(re.findall(r'application \.\. " (\w+)"', bindings),
                              ["browser", "editor", "music", "files", "terminal"])

    def test_window_controls_initialize_only_the_unset_stock_layout(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "test.gschema.xml").write_text(
                '<schemalist><schema id="org.gnome.desktop.wm.preferences" path="/test/wm/">'
                '<key name="button-layout" type="s"><default>\'appmenu:close\'</default></key>'
                '</schema></schemalist>')
            subprocess.run(["glib-compile-schemas", "--strict", directory], check=True, timeout=5)
            script = '''import runpy
import sys
from gi.repository import Gio

settings = Gio.Settings.new('org.gnome.desktop.wm.preferences')
key = 'button-layout'
assert settings.get_user_value(key) is None
runpy.run_path(sys.argv[1], run_name='__main__')
assert settings.get_string(key) == ':'
for choice in ('appmenu:close', ':minimize,maximize,close', ':'):
    assert settings.set_string(key, choice)
    runpy.run_path(sys.argv[1], run_name='__main__')
    assert settings.get_string(key) == choice
'''
            subprocess.run(["/usr/bin/python3", "-B", "-c", script,
                            migration.SOURCE / "hyprland/window_controls.py"], check=True, timeout=5,
                           env={"HOME": directory, "GSETTINGS_BACKEND": "memory",
                                "GSETTINGS_SCHEMA_DIR": directory, "XDG_DATA_DIRS": directory})

    def test_exchange_rollback_and_refusal(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            installed, source, backups = (root / name for name in ("live", "source", "backups"))
            for path, version in ((source, "new"), (installed, "old")):
                (path / "hyprland").mkdir(parents=True)
                (path / "hyprland").chmod(0o755)
                (path / "hyprland/hyprland.lua").write_text(version)
                (path / "hyprland/hyprland.lua").chmod(0o644)
                (path / "hyprland/launch_default.py").write_text(version)
                (path / "hyprland/launch_default.py").chmod(0o755)
                adapter = path / migration.THEME
                adapter.parent.mkdir()
                adapter.write_text(version)
                adapter.chmod(0o755)
            before, after = map(migration.fingerprint, (installed, source))
            (source / "hyprland").chmod(0o700)
            (source / "hyprland/hyprland.lua").chmod(0o600)
            (source / "hyprland/launch_default.py").chmod(0o600)
            args = (source, installed, backups, before, after)
            exchange = migration.exchange

            def fault(left, right):
                if right.name == "hyprland":
                    raise OSError("simulated interruption")
                exchange(left, right)

            with patch.object(migration, "exchange", side_effect=fault), self.assertRaises(OSError):
                migration.deploy(*args)
            self.assertEqual(migration.fingerprint(installed), before)
            extra = source / "hyprland/unexpected.lua"
            extra.write_text("unexpected")
            with self.assertRaises(ValueError):
                migration.deploy(*args)
            extra.unlink()
            self.assertEqual(migration.fingerprint(installed), before)
            backup = migration.deploy(*args)
            self.assertEqual(migration.fingerprint(backup), before)
            self.assertEqual(migration.fingerprint(installed), after)
            with self.assertRaises(ValueError):
                migration.deploy(*args)
            for item in ("hyprland", migration.THEME):
                exchange(backup / item, installed / item)
            self.assertEqual(migration.fingerprint(installed), before)
