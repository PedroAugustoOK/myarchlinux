"""Cache bounded gallery previews of local wallpaper images."""

import hashlib
import json
import os
import stat
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.parse import unquote, urlsplit

MAGICK = "/usr/bin/magick"
FORMATS = {".jpg": "jpeg", ".jpeg": "jpeg", ".png": "png", ".webp": "webp", ".bmp": "bmp"}
MAX_BYTES = 64 * 1024 * 1024
MAX_FILES = 256
MAX_BATCH = 12


def preview(source, directory):
    url = urlsplit(source)
    if url.scheme != "file" or url.netloc or not url.path.startswith("/"):
        return ""
    original = Path(unquote(url.path))
    coder = FORMATS.get(original.suffix.lower())
    if coder is None:
        return ""
    flags = os.O_RDONLY | os.O_NONBLOCK
    with os.fdopen(os.open(original, flags), "rb") as stream:
        info = os.fstat(stream.fileno())
        if not stat.S_ISREG(info.st_mode):
            return ""
        fingerprint = (source, info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns, info.st_ctime_ns)
        key = hashlib.sha256(repr(fingerprint).encode()).hexdigest()
        target = directory / f"{key}.png"
        if target.is_file():
            os.utime(target, None)
            return target.as_uri()
        fd, temporary = tempfile.mkstemp(prefix="preview-", dir=directory)
        try:
            with os.fdopen(fd, "wb") as output:
                subprocess.run(
                    [MAGICK, "-limit", "memory", "256MiB", "-limit", "map", "256MiB",
                     "-limit", "disk", "0", "-limit", "thread", "1",
                     "-define", "jpeg:size=1024x1024", f"{coder}:-[0]", "-auto-orient",
                     "-thumbnail", "480x480>", "-strip", "-depth", "8",
                     "-define", "png:compression-level=2", "png:-"],
                    stdin=stream, stdout=output, stderr=subprocess.DEVNULL, check=True, timeout=5)
                if not output.tell():
                    return ""
            os.replace(temporary, target)
        finally:
            Path(temporary).unlink(missing_ok=True)
    return target.as_uri()


def trim(directory):
    candidates = []
    for path in directory.glob("*.png"):
        try:
            if not path.is_symlink():
                info = path.stat()
                candidates.append((info.st_mtime_ns, info.st_size, path))
        except FileNotFoundError:
            continue
    total = 0
    for index, (_, size, path) in enumerate(sorted(candidates, reverse=True)):
        total += size
        if index >= MAX_FILES or total > MAX_BYTES:
            path.unlink(missing_ok=True)


def main(sources):
    root = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache")
    directory = root / "myarchlinux" / "wallpaper-thumbnails" / "v1"
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    for source in sources[:MAX_BATCH]:
        try:
            thumbnail = preview(source, directory)
        except (OSError, ValueError, subprocess.SubprocessError):
            thumbnail = ""
        print(json.dumps({"source": source, "thumbnail": thumbnail}), flush=True)
    trim(directory)


if __name__ == "__main__":
    main(sys.argv[1:])
