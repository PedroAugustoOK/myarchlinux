"""Clipboard history tests with synthetic data and an isolated XDG directory."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/clipboard_history.py"


class HistoryTest(unittest.TestCase):
    def test_store_sensitive_dedup_restore_and_delete(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            bin_dir = root / "bin"
            bin_dir.mkdir()
            copy = bin_dir / "wl-copy"
            copy.write_text('#!/bin/sh\ncat > "$XDG_STATE_HOME/copied"\n')
            copy.chmod(0o755)
            env = {**os.environ, "PATH": str(bin_dir) + ":/usr/bin", "XDG_STATE_HOME": temp}
            def call(*args, data=None, state="data"):
                result = subprocess.run(["/usr/bin/python3", str(SCRIPT), *args],
                                        input=data, env={**env, "CLIPBOARD_STATE": state},
                                        capture_output=True, timeout=10)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout
            self.assertEqual(json.loads(call("list")), [])
            call("store", data=b"SHOULD_NOT_BE_STORED", state="sensitive")
            self.assertEqual(json.loads(call("list")), [])
            call("store", data="Ação sintética".encode())
            call("store", data="Ação sintética".encode())
            entries = json.loads(call("list"))
            self.assertEqual(len(entries), 1)
            self.assertIn("Ação", entries[0]["title"])
            preview = json.loads(call("preview", entries[0]["id"]))
            self.assertEqual(preview["text"], "Ação sintética")
            call("copy", entries[0]["id"])
            self.assertEqual((root / "copied").read_bytes(), "Ação sintética".encode())
            call("delete", entries[0]["id"])
            self.assertEqual(json.loads(call("list")), [])
            call("store", data=b"temporary fixture")
            call("clear")
            self.assertEqual(json.loads(call("list")), [])
            self.assertEqual((root / "myarchlinux/clipboard").stat().st_mode & 0o777, 0o700)
            self.assertEqual((root / "myarchlinux/clipboard/history.db").stat().st_mode & 0o777, 0o600)
