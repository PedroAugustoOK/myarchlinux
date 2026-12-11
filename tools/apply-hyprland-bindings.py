#!/usr/bin/env python3
"""Apply the reviewed binding round to its matching installed snapshot."""

import hashlib
import os
from pathlib import Path
import shutil
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "experiments/visual/hyprland"
DESTINATION = Path("/usr/local/share/myarchlinux/experiments/visual/hyprland")
BACKUPS = Path("/var/backups/myarch-hyprland")
FILES = {
    "defaults/bindings.lua": (
        "27059405c8386bcbe6ce6ead9f6dbde4d280a4828e6923359e477b3f5dbebc94",
        "27059405c8386bcbe6ce6ead9f6dbde4d280a4828e6923359e477b3f5dbebc94",
    ),
    "myarch/bindings.lua": (
        "a2e780b87ed013e4fc40b069c444f5aab59bf722b9321b010c6f00707dbb164d",
        "9e2c205aa91260ba8c9ad91f58398ada34b2afdb98ecb99a41bd0da2fbb54a1a",
    ),
}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def replace_bytes(path, content):
    fd, name = tempfile.mkstemp(prefix=".bindings-", dir=path.parent)
    try:
        with os.fdopen(fd, "wb") as output:
            output.write(content)
            output.flush()
            os.fchmod(output.fileno(), 0o644)
            os.fsync(output.fileno())
        os.replace(name, path)
    finally:
        if os.path.exists(name):
            os.unlink(name)


def apply(source, destination, backups, expected=FILES):
    # Refuse divergence, including a changed source, before modifying anything.
    for name, (old_hash, new_hash) in expected.items():
        if digest(destination / name) != old_hash or digest(source / name) != new_hash:
            raise ValueError(f"Source or installed file differs from the reviewed version: {name}")
    backups.mkdir(parents=True, exist_ok=True, mode=0o700)
    backup = Path(tempfile.mkdtemp(prefix="bindings-", dir=backups))
    for name in expected:
        (backup / name).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(destination / name, backup / name)
    print(f"Backup: {backup}", flush=True)
    changed = []
    try:
        for name, (old_hash, new_hash) in expected.items():
            if old_hash == new_hash:
                continue
            if digest(destination / name) != old_hash:
                raise ValueError(f"Installed file changed during deployment: {name}")
            content = (source / name).read_bytes()
            if hashlib.sha256(content).hexdigest() != new_hash:
                raise ValueError(f"Source changed during deployment: {name}")
            replace_bytes(destination / name, content)
            changed.append(name)
        for name, (_, new_hash) in expected.items():
            if digest(destination / name) != new_hash:
                raise ValueError(f"Installed file verification failed: {name}")
    except Exception:
        for name in reversed(changed):
            replace_bytes(destination / name, (backup / name).read_bytes())
        raise
    return backup


def main():
    if os.geteuid() != 0:
        sys.exit("Run this reviewed helper with sudo; no files were changed.")
    try:
        apply(SOURCE, DESTINATION, BACKUPS)
    except (OSError, ValueError) as error:
        sys.exit(f"Deployment failed: {error}. Check the printed backup before retrying.")
    print("Binding file installed; the running compositor still needs verified reload.")


if __name__ == "__main__":
    main()
