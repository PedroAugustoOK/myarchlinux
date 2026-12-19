#!/usr/bin/env python3
"""Install the reviewed tray layer rule with a guarded single-file backup."""
import hashlib
import os
from pathlib import Path
import stat
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "experiments/visual/hyprland/defaults/layers.lua"
TARGET = Path("/usr/local/share/myarchlinux/experiments/visual/hyprland/defaults/layers.lua")
BACKUPS = Path("/usr/local/share/myarchlinux/tray-layer-motion-backups")
OLD_HASH = "1431ed7c9e2b62881a1c20d0053150e0f3e8e64adae72634e7d43c2bcc490e6a"
NEW_HASH = "003ed4cea0fd28b40179584697ff05610da7e10489a81db385306efac1fdd6a6"


def digest(data):
    return hashlib.sha256(data).hexdigest()


def read_checked(path, expected):
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"Expected a regular file: {path}")
    data = path.read_bytes()
    if digest(data) != expected:
        raise ValueError(f"File differs from the reviewed version: {path}")
    return data


def replace_checked(target, expected, data):
    read_checked(target, expected)
    metadata = target.stat()
    fd, temporary = tempfile.mkstemp(prefix=".myarch-tray-layer-motion-", dir=target.parent)
    temporary = Path(temporary)
    try:
        with os.fdopen(fd, "wb") as stream:
            stream.write(data)
            stream.flush()
            os.fsync(stream.fileno())
        os.chmod(temporary, stat.S_IMODE(metadata.st_mode))
        if os.geteuid() == 0:
            os.chown(temporary, metadata.st_uid, metadata.st_gid)
        read_checked(target, expected)
        os.replace(temporary, target)
    finally:
        temporary.unlink(missing_ok=True)


def install(source, target, backup_root):
    replacement = read_checked(source, NEW_HASH)
    original = read_checked(target, OLD_HASH)
    backup_root.mkdir(parents=True, exist_ok=True)
    backup = Path(tempfile.mkdtemp(prefix="tray-layer-motion-", dir=backup_root))
    (backup / "layers.lua").write_bytes(original)
    os.chmod(backup / "layers.lua", 0o600)
    replace_checked(target, OLD_HASH, replacement)
    return backup


def restore(target, backup):
    original = read_checked(backup / "layers.lua", OLD_HASH)
    replace_checked(target, NEW_HASH, original)


def main():
    if os.geteuid() != 0:
        sys.exit("Run with sudo; no files were changed.")
    try:
        if len(sys.argv) == 1:
            backup = install(SOURCE, TARGET, BACKUPS)
            print(f"Previous layer module retained at {backup}")
        elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
            backup = Path(sys.argv[2])
            if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("tray-layer-motion-"):
                sys.exit("Expected a direct tray-layer-motion backup directory.")
            restore(TARGET, backup)
            print("Previous layer module restored; backup retained.")
        else:
            sys.exit("Usage: sudo python tools/deploy-tray-layer-motion.py [--rollback BACKUP_DIRECTORY]")
    except (OSError, ValueError) as error:
        sys.exit(f"Tray layer motion deployment failed: {error}")
    print("Reload Hyprland and verify the tray rule and saved preference.")


if __name__ == "__main__":
    main()
