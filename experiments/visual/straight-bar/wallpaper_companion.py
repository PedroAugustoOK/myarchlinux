"""Resolve an image's sibling loop without altering the selected wallpaper."""
import json
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit

VIDEO_EXTENSIONS = (".mp4", ".m4v", ".mov", ".webm", ".mkv", ".avi")
IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".bmp"}


def find_companion(source, kind):
    try:
        if kind not in ("loops", "intros"):
            return ""
        url = urlsplit(source)
        if url.scheme != "file" or url.netloc not in ("", "localhost") or url.query or url.fragment:
            return ""
        image = Path(unquote(url.path))
        if not image.is_absolute() or image.suffix.lower() not in IMAGE_EXTENSIONS or not image.is_file():
            return ""
        folder = image.parent / kind
        if folder.is_symlink() or not folder.is_dir():
            return ""
        for extension in VIDEO_EXTENSIONS:
            candidate = folder / (image.stem + extension)
            if not candidate.is_symlink() and candidate.is_file():
                return candidate.as_uri()
        for candidate in sorted(folder.iterdir()):
            if (candidate.stem == image.stem and candidate.suffix.lower() in VIDEO_EXTENSIONS
                    and not candidate.is_symlink() and candidate.is_file()):
                return candidate.as_uri()
    except (OSError, ValueError):
        pass
    return ""


def find_loop(source):
    return find_companion(source, "loops")


def main():
    if len(sys.argv) != 2:
        return 1
    print(json.dumps({"source": sys.argv[1], "loop": find_loop(sys.argv[1]),
                      "intro": find_companion(sys.argv[1], "intros")}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
