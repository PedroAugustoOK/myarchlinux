"""Verify backlight selection, clamping and failure without hardware writes."""

import importlib.util
import io
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/backlight.py"
SPEC = importlib.util.spec_from_file_location("myarch_backlight", SCRIPT)
BACKLIGHT = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(BACKLIGHT)


class StraightBarBacklightTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory(prefix="myarch-backlight-")
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)

    def device(self, name, kind, current, maximum):
        device = self.root / name
        device.mkdir()
        for attribute, value in {"type": kind, "brightness": current, "max_brightness": maximum}.items():
            (device / attribute).write_text(str(value))
        return device

    def test_selects_display_and_reads_without_a_write(self):
        self.device("a-firmware", "firmware", 65, 100)
        self.device("b-invalid", "raw", 0, 0)
        self.device("c-native", "raw", 30, 200)
        with patch.object(BACKLIGHT.subprocess, "run") as run:
            self.assertEqual(BACKLIGHT.update(self.root, 0), {"percent": 15})
        run.assert_not_called()

    def test_clamps_to_device_bounds_and_reports_applied_value(self):
        device = self.device("display", "raw", 2, 20)

        def write(argv, **_kwargs):
            (device / "brightness").write_text(argv[-1])

        with patch.object(BACKLIGHT.subprocess, "run", side_effect=write) as run:
            self.assertEqual(BACKLIGHT.update(self.root, -15), {"percent": 5})
            self.assertEqual(run.call_args.args[0][1:], ["--class", "backlight", "--device", "display", "set", "1"])
            self.assertEqual(BACKLIGHT.update(self.root, 10), {"percent": 15})
            self.assertEqual(BACKLIGHT.update(self.root, 100), {"percent": 100})
            self.assertEqual(run.call_args.args[0][-1], "20")
            BACKLIGHT.update(self.root, 100)
            self.assertEqual(run.call_count, 3)

    def test_preserves_reading_when_a_write_fails(self):
        device = self.device("display", "raw", 25, 100)
        with patch.object(BACKLIGHT.subprocess, "run", side_effect=subprocess.CalledProcessError(1, "brightnessctl")):
            self.assertEqual(BACKLIGHT.update(self.root, 10), {"error": "write-failed"})
        self.assertEqual((device / "brightness").read_text(), "25")
        self.assertEqual(BACKLIGHT.update(self.root, 0), {"percent": 25})

    def test_absolute_level_is_clamped_and_does_not_repeat_a_write(self):
        device = self.device("display", "raw", 20, 200)

        def write(argv, **_kwargs):
            (device / "brightness").write_text(argv[-1])

        with patch.object(BACKLIGHT.subprocess, "run", side_effect=write) as run:
            self.assertEqual(BACKLIGHT.update(self.root, 0, 70), {"percent": 70})
            self.assertEqual(run.call_args.args[0][-1], "140")
            self.assertEqual(BACKLIGHT.update(self.root, 0, 70), {"percent": 70})
            self.assertEqual(run.call_count, 1)
            self.assertEqual(BACKLIGHT.update(self.root, 0, 0), {"percent": 0})
            self.assertEqual(run.call_args.args[0][-1], "1")

    def test_unavailable_device(self):
        self.assertEqual(BACKLIGHT.update(self.root, 5), {"error": "unavailable"})

    def test_stream_confirms_each_adjustment_and_survives_invalid_input(self):
        device = self.device("display", "raw", 95, 100)

        def write(argv, **_kwargs):
            (device / "brightness").write_text(argv[-1])

        requests = io.StringIO("step 5\nstep 5\ninvalid\nstep -5\nabsolute 40\nstep 0\n")
        replies = io.StringIO()
        with patch.object(BACKLIGHT.subprocess, "run", side_effect=write) as run:
            BACKLIGHT.serve(self.root, requests, replies)
        self.assertEqual([json.loads(line) for line in replies.getvalue().splitlines()], [
            {"percent": 100}, {"percent": 100}, {"error": "unavailable"},
            {"percent": 95}, {"percent": 40}, {"percent": 40},
        ])
        self.assertEqual(run.call_count, 3)
