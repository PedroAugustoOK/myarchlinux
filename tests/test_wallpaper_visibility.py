"""Fullscreen classification for independently rendered wallpaper outputs."""
import importlib.util
from pathlib import Path
import unittest

PATH = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/wallpaper_visibility.py"
spec = importlib.util.spec_from_file_location("wallpaper_visibility", PATH)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class WallpaperVisibilityTest(unittest.TestCase):
    def test_fullscreen_only_on_visible_workspace_and_matching_output(self):
        monitors = [{"id": 0, "name": "A", "activeWorkspace": {"id": 1}},
                    {"id": 1, "name": "B", "activeWorkspace": {"id": 2}}]
        clients = [{"monitor": 0, "workspace": {"id": 1}, "fullscreen": 1},
                   {"monitor": 0, "workspace": {"id": 3}, "fullscreen": 2},
                   {"monitor": 1, "workspace": {"id": 2}, "fullscreen": 2}]
        self.assertEqual(module.covered_outputs(monitors, clients), {"A": False, "B": True})
        clients[-1]["mapped"] = False
        self.assertEqual(module.covered_outputs(monitors, clients), {"A": False, "B": False})

    def test_special_workspace_and_invalid_input(self):
        monitors = [{"id": 2, "name": "A", "activeWorkspace": {"id": 1},
                     "specialWorkspace": {"id": -99}}]
        clients = [{"monitor": 2, "workspace": {"id": -99}, "fullscreen": 3}]
        self.assertEqual(module.covered_outputs(monitors, clients), {"A": True})
        with self.assertRaises(ValueError):
            module.covered_outputs({}, clients)


if __name__ == "__main__":
    unittest.main()
