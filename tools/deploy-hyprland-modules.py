#!/usr/bin/env python3
"""Exchange the reviewed system configuration and theme adapter on Arch Linux."""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

SOURCE = Path(__file__).resolve().parents[1] / "experiments/visual"
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual")
BACKUPS = Path("/var/backups/myarch-hyprland")
THEME = "straight-bar/apply_theme.py"


def fingerprint(root):
    """Cover every relative path, mode and byte in the two deployment targets."""
    digest = hashlib.sha256()
    config = root / "hyprland"
    for path in [root / THEME, config, *sorted(config.rglob("*"))]:
        if path.is_symlink() or not (path.is_dir() or path.is_file()):
            raise ValueError(f"Unexpected file type: {path}")
        digest.update(os.fsencode(path.relative_to(root)) + b"\0")
        digest.update(str(path.stat().st_mode).encode() + b"\0")
        if path.is_file():
            digest.update(hashlib.sha256(path.read_bytes()).digest())
    return digest.hexdigest()


def exchange(first, second):
    subprocess.run(["/usr/bin/mv", "--exchange", "--no-copy", "-T", first, second], check=True)


def deploy(source, installed, backups, before, after):
    if fingerprint(installed) != before:
        raise ValueError("Installed configuration differs from the reviewed baseline")
    backups.mkdir(mode=0o700, parents=True, exist_ok=True)
    backup = Path(tempfile.mkdtemp(prefix="modules-", dir=backups))
    print(f"Rollback directory: {backup}", flush=True)
    shutil.copytree(source / "hyprland", backup / "hyprland", symlinks=True,
                    ignore=shutil.ignore_patterns("__pycache__"))
    (backup / THEME).parent.mkdir()
    shutil.copyfile(source / THEME, backup / THEME, follow_symlinks=False)
    if (backup / THEME).is_symlink():
        raise ValueError("Unexpected theme adapter symlink")
    (backup / THEME).chmod(0o755)
    # Check file types first. A restrictive checkout umask must never leave
    # system Lua files readable only by the deploying account.
    fingerprint(backup)
    config = backup / "hyprland"
    for path in [config, *config.rglob("*")]:
        executable = path == config / "launch_default.py"
        path.chmod(0o755 if path.is_dir() or executable else 0o644)
    if fingerprint(backup) != after or fingerprint(installed) != before:
        raise ValueError("Staged version or installation changed before exchange")
    # Either adapter works with the earlier loader. Exchange the loader last.
    changed = []
    try:
        for item in (THEME, "hyprland"):
            exchange(backup / item, installed / item)
            changed.append(item)
        if fingerprint(installed) != after or fingerprint(backup) != before:
            raise ValueError("Verification after exchange failed")
    except Exception:
        for item in reversed(changed):
            exchange(backup / item, installed / item)
        raise
    return backup


if __name__ == "__main__":
    if os.geteuid() != 0:
        raise SystemExit("This system migration requires root.")
    deploy(SOURCE, INSTALLED, BACKUPS,
           "0fc5f8e66426eb682e855fd8668cdca36f2127b16d16ba45e48bdb0fe4f23752",
           "9542e1168c84ca9d2a8e0b9b0c6e72dafc1c69f2ceaf3577e5f1d0c875692871")
    print("Reload Hyprland and check configuration errors, shortcuts and scale.")
