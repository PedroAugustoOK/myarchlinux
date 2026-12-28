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
FFMPEG = "/usr/bin/ffmpeg"
FORMATS = {".jpg": "jpeg", ".jpeg": "jpeg", ".png": "png", ".webp": "webp", ".bmp": "bmp"}
VIDEO_FORMATS = {".mp4": "mov", ".m4v": "mov", ".mov": "mov", ".webm": "matroska", ".mkv": "matroska", ".avi": "avi"}
MAX_BYTES = 64 * 1024 * 1024
MAX_FILES = 256
MAX_BATCH = 12


def render_image(coder, stream, output):
    subprocess.run(
        [MAGICK, "-limit", "memory", "256MiB", "-limit", "map", "256MiB",
         "-limit", "disk", "0", "-limit", "thread", "1",
         "-define", "jpeg:size=1024x1024", f"{coder}:-[0]", "-auto-orient",
         "-thumbnail", "480x480>", "-strip", "-depth", "8",
         "-define", "png:compression-level=2", "png:-"],
        stdin=stream, stdout=output, stderr=subprocess.DEVNULL, check=True, timeout=5,
    )


def render_video(demuxer, stream, output):
    # A seekable descriptor also supports MOV/MP4 files with metadata at the end.
    fd = stream.fileno()
    subprocess.run(
        [FFMPEG, "-nostdin", "-v", "error", "-protocol_whitelist", "fd", "-fd", str(fd),
         "-threads", "1", "-max_pixels", "16777216", "-f", demuxer, "-i", "fd:",
         "-map", "0:V:0", "-an", "-sn", "-dn", "-frames:v", "1", "-filter_threads", "1",
         "-vf", "scale='min(iw,480)':'min(ih,480)':force_original_aspect_ratio=decrease",
         "-threads", "1", "-c:v", "png", "-f", "image2pipe", "pipe:1"],
        pass_fds=(fd,), stdout=output, stderr=subprocess.DEVNULL, check=True, timeout=5,
    )


def preview(source, directory):
    url = urlsplit(source)
    if url.scheme != "file" or url.netloc or not url.path.startswith("/") or url.query or url.fragment:
        return ""
    original = Path(unquote(url.path))
    suffix = original.suffix.lower()
    coder, demuxer = FORMATS.get(suffix), VIDEO_FORMATS.get(suffix)
    if not coder and not demuxer:
        return ""
    flags = os.O_RDONLY | os.O_NONBLOCK
    with os.fdopen(os.open(original, flags), "rb") as stream:
        info = os.fstat(stream.fileno())
        if not stat.S_ISREG(info.st_mode):
            return ""
        fingerprint = (source, info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns, info.st_ctime_ns)
        key = hashlib.sha256(repr(fingerprint).encode()).hexdigest()
        target = directory / f"{key}.png"
        if target.is_file() and not target.is_symlink():
            os.utime(target, None)
            return target.as_uri()
        fd, temporary = tempfile.mkstemp(prefix="preview-", dir=directory)
        try:
            with os.fdopen(fd, "wb") as output:
                if coder:
                    render_image(coder, stream, output)
                else:
                    render_video(demuxer, stream, output)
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
            info = path.lstat()
            if stat.S_ISREG(info.st_mode) and len(path.stem) == 64 and all(c in "0123456789abcdef" for c in path.stem):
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
