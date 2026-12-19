#!/usr/bin/env python3
"""Install the reviewed layer timings with a guarded single-file backup."""
import hashlib
import os
from pathlib import Path
import stat
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "experiments/visual/hyprland/defaults/animations.lua"
TARGET = Path("/usr/local/share/myarchlinux/experiments/visual/hyprland/defaults/animations.lua")
BACKUPS = Path("/usr/local/share/myarchlinux/layer-motion-backups")
OLD_HASH = "ec5eb02957daeadb47b426ac709a382a43b988fe7f0bfe288440c2ba192997ad"
NEW_HASH = "a42b9e34d30f5de47fb11d4254e4f9f63ef5e71f7acbc54bb439892a4bb33ed9"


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
    fd, temporary = tempfile.mkstemp(prefix=".myarch-layer-motion-", dir=target.parent)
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
    backup = Path(tempfile.mkdtemp(prefix="layer-motion-", dir=backup_root))
    (backup / "animations.lua").write_bytes(original)
    os.chmod(backup / "animations.lua", 0o600)
    replace_checked(target, OLD_HASH, replacement)
    return backup


def restore(target, backup):
    original = read_checked(backup / "animations.lua", OLD_HASH)
    replace_checked(target, NEW_HASH, original)


def main():
    if os.geteuid() != 0:
        sys.exit("Run with sudo; no files were changed.")
    try:
        if len(sys.argv) == 1:
            backup = install(SOURCE, TARGET, BACKUPS)
            print(f"Previous animation module retained at {backup}")
        elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
            backup = Path(sys.argv[2])
            if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("layer-motion-"):
                sys.exit("Expected a direct layer-motion backup directory.")
            restore(TARGET, backup)
            print("Previous animation module restored; backup retained.")
        else:
            sys.exit("Usage: sudo python tools/deploy-layer-motion.py [--rollback BACKUP_DIRECTORY]")
    except (OSError, ValueError) as error:
        sys.exit(f"Layer motion deployment failed: {error}")
    print("Reload Hyprland and verify the active animation table and saved preference.")


if __name__ == "__main__":
    main()
