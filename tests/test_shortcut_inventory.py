"""Safe, bounded conversion of disposable Hyprland binding snapshots."""
import importlib.util
import io
import json
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import patch

PATH = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/shortcut_inventory.py"
spec = importlib.util.spec_from_file_location("shortcut_inventory", PATH)
inventory = importlib.util.module_from_spec(spec)
spec.loader.exec_module(inventory)


class ShortcutInventoryTest(unittest.TestCase):
    def test_description_keycodes_submaps_and_secrets(self):
        entries = inventory.convert([
            {"modmask": 65, "key": "left", "description": "Trocar <b>janela</b>\n", "has_description": True,
             "arg": "private command --token=SECRET", "submap": "edit\x1b"},
            {"modmask": 64, "key": "", "keycode": 42, "description": "ignored", "has_description": False},
            {"modmask": 0, "key": "XF86AudioMute", "has_description": False},
        ])
        self.assertEqual(entries[0], {"keys": "SUPER + SHIFT + ←", "description": "Trocar <b>janela</b>", "submap": "edit"})
        self.assertEqual(entries[1]["keys"], "SUPER + CÓDIGO 42")
        self.assertEqual(entries[1]["description"], "Atalho sem descrição")
        self.assertEqual(entries[2]["keys"], "MUDO")
        self.assertNotIn("SECRET", json.dumps(entries))
        self.assertNotIn("command", json.dumps(entries))

    def test_invalid_or_excessive_inventory_fails_closed(self):
        for data in ({}, [None], [{"modmask": -1}], [{"modmask": True}], [{}] * (inventory.MAX_ENTRIES + 1)):
            with self.subTest(data_type=type(data).__name__):
                with self.assertRaises(ValueError):
                    inventory.convert(data)

    def test_unavailable_compositor_reports_error_without_command(self):
        output = io.StringIO()
        with patch.object(inventory, "read_hyprctl", side_effect=OSError("private detail")), \
                patch("sys.stdout", output):
            inventory.main()
        self.assertEqual(json.loads(output.getvalue()), {"error": "Atalhos indisponíveis"})
        self.assertNotIn("private detail", output.getvalue())

    def test_process_reads_and_limits_output(self):
        original = subprocess.Popen

        def fake_command(code):
            return lambda *args, **kwargs: original([sys.executable, "-c", code], **kwargs)

        payload = '[{"modmask":64,"key":"F","has_description":true,"description":"Arquivos"}]'
        with patch.object(inventory.subprocess, "Popen", side_effect=fake_command(f"print({payload!r})")):
            self.assertEqual(inventory.read_hyprctl()[0]["description"], "Arquivos")
        with patch.object(inventory.subprocess, "Popen", side_effect=fake_command("print('x' * 1024)")), \
                patch.object(inventory, "MAX_BYTES", 100):
            with self.assertRaises(ValueError):
                inventory.read_hyprctl()
        with patch.object(inventory.subprocess, "Popen", side_effect=fake_command("import time; time.sleep(1)")), \
                patch.object(inventory, "TIMEOUT", 0.05):
            with self.assertRaises(TimeoutError):
                inventory.read_hyprctl()


if __name__ == "__main__":
    unittest.main()
