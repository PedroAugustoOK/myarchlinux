"""Persist the display scale and Bluetooth settings owned by MyArch."""

from contextlib import contextmanager
import fcntl
import os
from pathlib import Path
import re
import sys
import tempfile


SCALES = ("1", "1.25", "1.5", "2")
CONNECTOR = re.compile(r"[A-Za-z0-9_.-]+")


def state_path(name):
    root = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
    return root / "myarchlinux" / name


@contextmanager
def locked(path):
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    fd = os.open(path.with_suffix(path.suffix + ".lock"),
                 os.O_CREAT | os.O_RDWR | os.O_NOFOLLOW, 0o600)
    with os.fdopen(fd, "r+") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if path.is_symlink():
            raise OSError("Preference file is a symbolic link")
        yield


def write(path, content):
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as stream:
            temporary = Path(stream.name)
            stream.write(content)
            stream.flush()
            os.fsync(stream.fileno())
        temporary.replace(path)
    finally:
        if temporary is not None:
            temporary.unlink(missing_ok=True)


def save_monitor_scale(connector, scale):
    if not CONNECTOR.fullmatch(connector) or scale not in SCALES:
        raise ValueError("Invalid monitor scale")
    path = state_path("monitor-scales")
    with locked(path):
        try:
            lines = path.read_text(encoding="utf-8").splitlines()
        except FileNotFoundError:
            lines = []
        scales = {}
        for line in lines:
            fields = line.split("\t")
            if len(fields) == 2 and CONNECTOR.fullmatch(fields[0]) and fields[1] in SCALES:
                scales[fields[0]] = fields[1]
        if scales.get(connector) != scale:
            scales[connector] = scale
            write(path, "".join(f"{name}\t{value}\n" for name, value in sorted(scales.items())))


if __name__ == "__main__":
    try:
        save_monitor_scale(*sys.argv[1:])
    except (OSError, ValueError, TypeError) as error:
        sys.exit(f"Monitor scale: {error}")
