#!/usr/bin/python3 -I
"""Set or remove only the MyArch Chromium theme policy."""
import os
from pathlib import Path
import re
import stat
import sys
import tempfile

POLICIES = {name: Path(directory) / "policies/managed/myarch-theme.json"
            for name, directory in (("chromium", "/etc/chromium"), ("chrome", "/etc/opt/chrome"),
                                    ("brave", "/etc/brave"))}
COLOR = re.compile(r"[0-9a-f]{6}")
PAYLOAD = b'{"BrowserThemeColor":"#%s"}\n'


def update_policy(policy, value):
    if value != "off" and not COLOR.fullmatch(value):
        raise ValueError("Expected six lowercase hex digits or off")

    # Unprivileged callers must not be able to replace an ancestor or file.
    for directory in reversed(policy.parents):
        if value != "off":
            directory.mkdir(mode=0o755, exist_ok=True)
        elif not directory.exists() and not directory.is_symlink():
            return
        info = directory.lstat()
        if not stat.S_ISDIR(info.st_mode) or info.st_uid != 0 or info.st_mode & 0o022:
            raise ValueError("Untrusted browser policy directory")

    if policy.exists() or policy.is_symlink():
        info = policy.lstat()
        if (not stat.S_ISREG(info.st_mode) or info.st_uid != 0
                or stat.S_IMODE(info.st_mode) != 0o644
                or info.st_size != len(PAYLOAD % b"000000")):
            raise ValueError("Unexpected MyArch policy file")
        previous = policy.read_bytes()
        if not re.fullmatch(rb'\{"BrowserThemeColor":"#[0-9a-f]{6}"\}\n', previous):
            raise ValueError("Refusing to replace an unrelated browser policy")
    else:
        previous = None

    if value == "off":
        if previous is not None:
            policy.unlink()
        return

    payload = PAYLOAD % value.encode("ascii")
    if previous == payload:
        return
    with tempfile.NamedTemporaryFile(dir=policy.parent, prefix=".myarch-theme-", delete=False) as stream:
        staged = Path(stream.name)
        try:
            os.fchmod(stream.fileno(), 0o644)
            stream.write(payload)
            stream.flush()
            os.fsync(stream.fileno())
            staged.replace(policy)
        finally:
            staged.unlink(missing_ok=True)


if __name__ == "__main__":
    try:
        if os.geteuid() != 0 or len(sys.argv) not in (2, 3):
            raise ValueError("Run as root with a color or off and an optional browser target")
        target = sys.argv[2] if len(sys.argv) == 3 else "chromium"
        if target not in POLICIES:
            raise ValueError("Unknown browser target")
        update_policy(POLICIES[target], sys.argv[1])
    except (OSError, ValueError) as error:
        sys.exit(f"MyArch browser theme: {error}")
