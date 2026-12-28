"""Match image loops without rewriting user files or following loop symlinks."""
import importlib.util
import tempfile
import unittest
from pathlib import Path

PATH = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/wallpaper_companion.py"
spec = importlib.util.spec_from_file_location("wallpaper_companion", PATH)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class WallpaperCompanionTest(unittest.TestCase):
    def test_matching_and_isolation(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            image = root / "name with space.webp"
            image.touch()
            loops = root / "loops"
            loops.mkdir()
            (loops / "another.mp4").touch()
            self.assertEqual(module.find_loop(image.as_uri()), "")
            video = loops / "name with space.mp4"
            video.touch()
            self.assertEqual(module.find_loop(image.as_uri()), video.as_uri())
            self.assertEqual(module.find_loop("https://example.org/image.webp"), "")
            self.assertEqual(module.find_loop(image.as_uri() + "?query=1"), "")
            video.unlink()
            video.symlink_to(loops / "another.mp4")
            self.assertEqual(module.find_loop(image.as_uri()), "")
            intros = root / "intros"
            intros.mkdir()
            intro = intros / "name with space.WEBM"
            intro.touch()
            self.assertEqual(module.find_companion(image.as_uri(), "intros"), intro.as_uri())
            self.assertEqual(module.find_companion(image.as_uri(), "../intros"), "")
            image.unlink()
            self.assertEqual(module.find_companion(image.as_uri(), "intros"), "")


if __name__ == "__main__":
    unittest.main()
