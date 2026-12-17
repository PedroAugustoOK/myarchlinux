"""Clipboard history tests with synthetic data and an isolated XDG directory."""
import json
import os
import selectors
import time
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
                                        capture_output=True, timeout=10, umask=0o022)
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

    def test_watcher_tracks_history_and_idles(self):
        with tempfile.TemporaryDirectory() as temp:
            env = {**os.environ, "PATH": "/usr/bin:/bin", "XDG_STATE_HOME": temp}
            with subprocess.Popen(["/usr/bin/python3", str(SCRIPT), "watch"], env=env,
                                  stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                  bufsize=0) as process:
                selector = selectors.DefaultSelector()
                selector.register(process.stdout, selectors.EVENT_READ)
                def read_snapshot():
                    self.assertTrue(selector.select(timeout=8), "history update timed out")
                    return json.loads(process.stdout.readline())
                def call(action, data=None, identifier=None):
                    subprocess.run(["/usr/bin/python3", str(SCRIPT), action] + ([identifier] if identifier else []),
                                   input=data, env=env, capture_output=True, check=True, timeout=10)
                self.assertEqual(read_snapshot(), [])
                self.assertFalse(selector.select(timeout=.5), "watcher should stay idle")
                call("store", b"fixture only")
                entries = read_snapshot()
                self.assertEqual(entries[0]["title"], "fixture only")
                time.sleep(.4)
                while selector.select(timeout=.05):
                    entries = read_snapshot()
                call("delete", identifier=entries[0]["id"])
                self.assertEqual(read_snapshot(), [])
                process.stdin.write(b"refresh\n")
                self.assertEqual(read_snapshot(), [])
                process.stdin.close()
                process.wait(timeout=5)
                selector.close()
                self.assertEqual(process.returncode, 0)
