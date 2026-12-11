#!/usr/bin/env python3
"""Deploy the reviewed shortcut surface while preserving the installed snapshot."""
import ctypes
import hashlib
import os
from pathlib import Path
import shutil
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "experiments/visual/straight-bar"
VISUAL = Path("/usr/local/share/myarchlinux/experiments/visual")
BACKUPS = Path("/usr/local/share/myarchlinux/resource-backups")
FILES = {
    "shell.qml": ("ea59b20bcac12d789682b95949c376c7ff0d36ad5e3faab81a12899c5d4e8f71",
                  "2ad84bb5952d572eed6ad229d8f02ae4ca0a7f443e63538a3cbc0421282d37b6"),
    "ArchMenu.qml": ("ed383d853886a49ed874a455986a9a1a0bcbf1026e3be9a6849eb15fa67a0bbc",
                     "af9637bf72534c1bcb0a75b8030ac9a40dac15cd26fac5f67e5bb19208081803"),
    "ShortcutPanel.qml": (None, "198332557677e7a4ce11f706833ff6995b1e29e8a5fc9a14277a36d4c155a4f0"),
    "shortcut_inventory.py": (None, "47949c83da68a5f8b634a3deefe8ed79fd640028ee627e106691e0d20b4b4f1d"),
}


def digest(content):
    return hashlib.sha256(content).hexdigest()


def exchange(first, second):
    rename = ctypes.CDLL(None, use_errno=True).renameat2
    rename.argtypes = [ctypes.c_int, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p, ctypes.c_uint]
    rename.restype = ctypes.c_int
    if rename(-100, os.fsencode(first), -100, os.fsencode(second), 2):
        raise OSError(ctypes.get_errno(), "snapshot exchange failed")


def deploy(source, installed, backups, expected=FILES):
    contents = {}
    for name, (old_hash, new_hash) in expected.items():
        new = (source / name).read_bytes()
        if digest(new) != new_hash:
            raise ValueError(f"Source differs from the reviewed revision: {name}")
        target = installed / name
        if old_hash is None:
            if target.exists() or target.is_symlink():
                raise ValueError(f"New target already exists: {name}")
        elif not target.is_file() or target.is_symlink() or digest(target.read_bytes()) != old_hash:
            raise ValueError(f"Installed file differs from the expected baseline: {name}")
        contents[name] = new
    backups.mkdir(parents=True, exist_ok=True)
    backup = Path(tempfile.mkdtemp(prefix="shortcut-window-", dir=backups))
    snapshot = backup / "straight-bar"
    shutil.copytree(installed, snapshot, symlinks=True)
    for name, content in contents.items():
        (snapshot / name).write_bytes(content)
        os.chmod(snapshot / name, 0o644)
    # Recheck immediately before exchange to avoid overwriting changed targets.
    for name, (old_hash, _) in expected.items():
        target = installed / name
        if old_hash is None:
            if target.exists() or target.is_symlink():
                raise ValueError(f"New target appeared during staging: {name}")
        elif digest(target.read_bytes()) != old_hash:
            raise ValueError(f"Installed file changed during staging: {name}")
    exchange(installed, snapshot)
    try:
        # The existing watcher follows the old inode into the backup.
        os.utime(snapshot / "shell.qml", None)
    except Exception:
        exchange(installed, snapshot)
        raise
    print(f"Shell backup: {backup}", flush=True)
    return backup


def main():
    if os.geteuid() != 0:
        sys.exit("Run with sudo; no files were changed.")
    try:
        deploy(SOURCE, VISUAL / "straight-bar", BACKUPS)
    except (OSError, ValueError) as error:
        sys.exit(f"Shell deployment failed: {error}")
    print("Shell files exchanged; verify the running Quickshell and shortcuts panel.")


if __name__ == "__main__":
    main()
