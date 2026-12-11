"""Exercise the shell snapshot exchange with disposable files."""
import hashlib
import importlib.util
from pathlib import Path
import tempfile
import unittest

PATH = Path(__file__).resolve().parents[1] / "tools/deploy-shortcut-window.py"
spec = importlib.util.spec_from_file_location("shortcut_deploy", PATH)
deploy = importlib.util.module_from_spec(spec)
spec.loader.exec_module(deploy)


class ShortcutWindowDeploymentTest(unittest.TestCase):
    def test_exchange_preserves_unrelated_files_and_refuses_divergence(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source, installed, backups = (root / item for item in ("source", "installed", "backups"))
            source.mkdir()
            installed.mkdir()
            (installed / "shell.qml").write_bytes(b"old")
            (installed / "unrelated").write_bytes(b"keep")
            (source / "shell.qml").write_bytes(b"new")
            (source / "new.qml").write_bytes(b"panel")
            sha = lambda data: hashlib.sha256(data).hexdigest()
            expected = {"shell.qml": (sha(b"old"), sha(b"new")), "new.qml": (None, sha(b"panel"))}
            backup = deploy.deploy(source, installed, backups, expected)
            self.assertEqual((installed / "shell.qml").read_bytes(), b"new")
            self.assertEqual((installed / "unrelated").read_bytes(), b"keep")
            self.assertEqual((backup / "straight-bar/shell.qml").read_bytes(), b"old")
            self.assertFalse((backup / "straight-bar/new.qml").exists())
            with self.assertRaises(ValueError):
                deploy.deploy(source, installed, backups, expected)
            self.assertEqual((installed / "shell.qml").read_bytes(), b"new")


if __name__ == "__main__":
    unittest.main()
