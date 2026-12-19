"""Check compositor animation state handling without touching the live session."""
import importlib.util
import json
from pathlib import Path
import subprocess
import unittest
from unittest.mock import patch

PATH = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/motion_control.py"
spec = importlib.util.spec_from_file_location("motion_control", PATH)
motion = importlib.util.module_from_spec(spec)
spec.loader.exec_module(motion)


def reply(text):
    return subprocess.CompletedProcess([], 0, stdout=text, stderr="")


class MotionControlTest(unittest.TestCase):
    def test_change_and_verify_without_rewriting_other_options(self):
        with patch.object(motion.subprocess, "run", side_effect=[reply('{"bool":true}'), reply('ok\n'), reply('{"bool":false}')]) as run:
            self.assertFalse(motion.apply(False))
        self.assertEqual(run.call_args_list[1].args[0], [motion.HYPRCTL, "eval", "hl.config({ animations = { enabled = false } })"])
        self.assertEqual(run.call_count, 3)

    def test_already_applied_avoids_write(self):
        with patch.object(motion.subprocess, "run", side_effect=[reply('{"bool":true}'), reply('{"bool":true}')]) as run:
            self.assertTrue(motion.apply(True))
        self.assertEqual(run.call_count, 2)

    def test_malformed_or_unapplied_state_fails(self):
        with patch.object(motion.subprocess, "run", return_value=reply('{"bool":1}')):
            with self.assertRaises(ValueError):
                motion.query()
        with patch.object(motion.subprocess, "run", side_effect=[reply('{"bool":true}'), reply('ok'), reply('{"bool":true}')]):
            with self.assertRaises(ValueError):
                motion.apply(False)

    def test_failed_compositor_is_reported(self):
        with patch.object(motion.subprocess, "run", side_effect=subprocess.TimeoutExpired("hyprctl", 3)):
            with self.assertRaises(subprocess.TimeoutExpired):
                motion.query()
