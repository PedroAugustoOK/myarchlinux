#!/usr/bin/env python3
"""Restore a matching inline tray snapshot without discarding the newer shell."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("myarch_inline_deploy", ROOT / "tools/deploy-inline-tray.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


def rollback(installed, backup):
    snapshot = backup / "straight-bar"
    if installed.is_symlink() or snapshot.is_symlink() or not installed.is_dir() or not snapshot.is_dir():
        sys.exit("Installed shell or snapshot is missing or is a symlink.")
    for name, (old_hash, new_hash) in module.FILES.items():
        current = installed / name
        prior = snapshot / name
        if current.is_symlink() or not current.is_file() or module.deployer.digest(current.read_bytes()) != new_hash:
            sys.exit(f"Installed file changed; review before rollback: {name}")
        if old_hash is None:
            if prior.exists() or prior.is_symlink():
                sys.exit(f"Unexpected original file in snapshot: {name}")
        elif prior.is_symlink() or not prior.is_file() or module.deployer.digest(prior.read_bytes()) != old_hash:
            sys.exit(f"Snapshot changed; review before rollback: {name}")
    module.deployer.exchange(installed, snapshot)
    try:
        os.utime(snapshot / "shell.qml", None)
    except OSError:
        module.deployer.exchange(installed, snapshot)
        raise
    print(f"Restored previous shell; the replaced shell is preserved at {snapshot}")


def main():
    if os.geteuid() != 0 or len(sys.argv) != 2:
        sys.exit("Usage: sudo python tools/rollback-inline-tray.py BACKUP_DIRECTORY")
    base = Path("/usr/local/share/myarchlinux/inline-tray-backups")
    backup = Path(sys.argv[1])
    if backup.is_symlink() or backup.parent != base or not backup.name.startswith("shortcut-window-"):
        sys.exit("Expected a direct inline-tray backup directory.")
    rollback(Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar"), backup)


if __name__ == "__main__":
    main()
