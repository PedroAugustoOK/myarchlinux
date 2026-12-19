#!/usr/bin/env python3
"""Exchange the reviewed tray motion and retain a reversible shell snapshot."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("myarch_tray_rollback", ROOT / "tools/rollback-inline-tray.py")
rollback = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rollback)
FILES = {
    "InlineTray.qml": ("755a3a8eb14eb306bd1d830b37e76ebbc54c0299aa564ec9fd16db620f066717",
                       "f965ab861a8b40a645e1314fd7613f445db97b6b4d16d0549487447450ade8ef"),
}
rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/inline-tray-motion-backups")
COMPANIONS = {
    "TopBar.qml": "77c788d5ff75d8cd133c29b2391833538f861f5da46b6eab4b8acb69a283e526",
    "shell.qml": "891e16542c0bcb15e2209cc5576358f3cc13a5c78fe6b0ac35b729764825d4e6",
}


def unchanged_files(root, ignored=frozenset({"InlineTray.qml"})):
    """Describe non-target content so rollback cannot erase later edits."""
    entries = {}
    def visit(directory):
        for path in directory.iterdir():
            relative = path.relative_to(root)
            if str(relative) in ignored:
                continue
            if path.is_symlink():
                entries[str(relative)] = ("link", os.readlink(path))
            elif path.is_dir():
                entries[str(relative)] = ("directory", path.stat().st_mode & 0o7777)
                visit(path)
            elif path.is_file():
                entries[str(relative)] = ("file", path.stat().st_mode & 0o7777,
                                          rollback.module.deployer.digest(path.read_bytes()))
            else:
                raise ValueError(f"Unsupported file in shell snapshot: {relative}")
    visit(root)
    return entries


def main():
    if os.geteuid() != 0:
        sys.exit("Run with sudo; no files were changed.")
    if len(sys.argv) == 1:
        try:
            for name, expected in COMPANIONS.items():
                target = INSTALLED / name
                if target.is_symlink() or not target.is_file() or rollback.module.deployer.digest(target.read_bytes()) != expected:
                    raise ValueError(f"Installed companion differs from the reviewed version: {name}")
            backup = rollback.module.deployer.deploy(ROOT / "experiments/visual/straight-bar", INSTALLED, BACKUPS, FILES)
        except (OSError, ValueError) as error:
            sys.exit(f"Tray motion deployment failed: {error}")
        print(f"Previous shell retained at {backup / 'straight-bar'}")
    elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
        backup = Path(sys.argv[2])
        if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("shortcut-window-"):
            sys.exit("Expected a direct tray-motion backup directory.")
        try:
            if unchanged_files(INSTALLED) != unchanged_files(backup / "straight-bar"):
                sys.exit("Other shell files changed; review them before rollback.")
        except (OSError, ValueError) as error:
            sys.exit(f"Could not compare shell snapshots: {error}")
        rollback.rollback(INSTALLED, backup)
    else:
        sys.exit("Usage: sudo python tools/deploy-tray-motion.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
