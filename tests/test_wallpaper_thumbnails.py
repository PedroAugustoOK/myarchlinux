"""Verify thumbnail reuse and invalidation without touching the user's cache."""

import json
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from urllib.parse import unquote, urlsplit

SHELL = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar"


class WallpaperThumbnailsTest(unittest.TestCase):
    def test_cached_thumbnail_is_sized_and_source_changes_invalidate_it(self):
        magick = shutil.which("magick")
        if not magick:
            self.skipTest("ImageMagick is unavailable")
        with tempfile.TemporaryDirectory(prefix="myarch-wallpaper-") as directory:
            root = Path(directory)
            image = root / "paper [test].png"
            env = dict(os.environ, XDG_CACHE_HOME=str(root / "cache"))
            args = [sys.executable, str(SHELL / "wallpaper_thumbnails.py"), image.as_uri()]

            def thumbnail():
                result = subprocess.check_output(args, env=env, text=True, timeout=10)
                return json.loads(result)["thumbnail"]

            subprocess.run([magick, "-size", "960x720", "gradient:red-blue", f"PNG:{image}"],
                           check=True, timeout=10)
            first = thumbnail()
            cached = Path(unquote(urlsplit(first).path))
            self.assertEqual(struct.unpack(">II", cached.read_bytes()[16:24]), (480, 360))
            inode = cached.stat().st_ino
            self.assertEqual(thumbnail(), first)
            self.assertEqual(cached.stat().st_ino, inode)

            subprocess.run([magick, "-size", "720x960", "gradient:green-yellow", f"PNG:{image}"],
                           check=True, timeout=10)
            second = thumbnail()
            self.assertNotEqual(second, first)
            self.assertTrue(Path(unquote(urlsplit(second).path)).is_file())
            image.write_bytes(b"Not an image")
            self.assertEqual(thumbnail(), "")

    def test_video_poster_reuses_the_bounded_cache(self):
        ffmpeg = shutil.which("ffmpeg")
        if not ffmpeg:
            self.skipTest("FFmpeg is unavailable")
        with tempfile.TemporaryDirectory(prefix="myarch-poster-") as directory:
            root = Path(directory)
            video = root / "Clip #1.MP4"
            env = dict(os.environ, XDG_CACHE_HOME=str(root / "cache"))
            args = [sys.executable, str(SHELL / "wallpaper_thumbnails.py"), video.as_uri()]
            subprocess.run([ffmpeg, "-v", "error", "-f", "lavfi", "-i", "color=c=blue:s=640x360:r=5",
                            "-t", "1", "-c:v", "mpeg4", str(video)], check=True, timeout=10)

            def poster():
                return json.loads(subprocess.check_output(args, env=env, text=True, timeout=8))["thumbnail"]

            first = poster()
            self.assertTrue(first)
            cached = Path(unquote(urlsplit(first).path))
            self.assertEqual(struct.unpack(">II", cached.read_bytes()[16:24]), (480, 270))
            inode = cached.stat().st_ino
            self.assertEqual(poster(), first)
            self.assertEqual(cached.stat().st_ino, inode)
            video.write_bytes(b"Not a video")
            self.assertEqual(poster(), "")
