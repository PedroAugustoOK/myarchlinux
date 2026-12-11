"""Exercise binding deployment and recovery using disposable files."""
import hashlib
import importlib.util
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

PATH = Path(__file__).resolve().parents[1] / "tools/apply-hyprland-bindings.py"
spec = importlib.util.spec_from_file_location("binding_deploy", PATH)
deploy = importlib.util.module_from_spec(spec)
spec.loader.exec_module(deploy)


class BindingDeploymentTest(unittest.TestCase):
    def test_unchanged_module_is_not_replaced(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source, destination, backups = (root / name for name in ("source", "destination", "backups"))
            files = {}
            for name, old, new in (("defaults/bindings.lua", b"same", b"same"),
                                   ("myarch/bindings.lua", b"old", b"new")):
                for parent, data in ((source, new), (destination, old)):
                    path = parent / name
                    path.parent.mkdir(parents=True, exist_ok=True)
                    path.write_bytes(data)
                files[name] = tuple(hashlib.sha256(data).hexdigest() for data in (old, new))
            original = (destination / "defaults/bindings.lua").stat().st_ino
            backup = deploy.apply(source, destination, backups, files)
            self.assertEqual((destination / "defaults/bindings.lua").stat().st_ino, original)
            self.assertEqual((backup / "myarch/bindings.lua").read_bytes(), b"old")
            self.assertEqual((destination / "myarch/bindings.lua").read_bytes(), b"new")

    def test_apply_divergence_and_rollback(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source, destination, backups = (root / name for name in ("source", "destination", "backups"))
            files = {}
            for name in ("defaults/bindings.lua", "myarch/bindings.lua"):
                for parent, data in ((source, b"new"), (destination, b"old")):
                    path = parent / name
                    path.parent.mkdir(parents=True, exist_ok=True)
                    path.write_bytes(data)
                files[name] = tuple(hashlib.sha256(data).hexdigest() for data in (b"old", b"new"))
            original_replace = deploy.replace_bytes
            calls = []

            def fail_second(path, content):
                calls.append(path)
                if len(calls) == 2:
                    raise OSError("injected failure")
                original_replace(path, content)

            with patch.object(deploy, "replace_bytes", side_effect=fail_second):
                with self.assertRaises(OSError):
                    deploy.apply(source, destination, backups, files)
            for name in files:
                self.assertEqual((destination / name).read_bytes(), b"old")
            backup = deploy.apply(source, destination, backups, files)
            for name in files:
                self.assertEqual((destination / name).read_bytes(), b"new")
                self.assertEqual((backup / name).read_bytes(), b"old")
            with self.assertRaises(ValueError):
                deploy.apply(source, destination, backups, files)
            for name in files:
                self.assertEqual((destination / name).read_bytes(), b"new")


if __name__ == "__main__":
    unittest.main()
