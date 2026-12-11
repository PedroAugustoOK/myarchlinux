"""Multimedia shortcuts use shell IPC and retain the original tool fallback."""
import importlib.util
from pathlib import Path
import subprocess
import unittest
from unittest.mock import patch


PATH = Path(__file__).resolve().parents[1] / "experiments/visual/hyprland/level_control.py"
SPEC = importlib.util.spec_from_file_location("level_control", PATH)
CONTROL = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(CONTROL)


class LevelControlTest(unittest.TestCase):
    def test_all_actions_use_ipc_when_accepted(self):
        for action, (ipc, _) in CONTROL.ACTIONS.items():
            with self.subTest(action=action), patch.object(CONTROL.subprocess, "run") as run:
                run.return_value = subprocess.CompletedProcess([], 0, stdout="true\n")
                self.assertEqual(CONTROL.perform(action), 0)
                self.assertEqual(run.call_count, 1)
                self.assertEqual(run.call_args.args[0][-len(ipc):], list(ipc))

    def test_fallback_on_unavailable_shell_or_rejected_action(self):
        for response in (FileNotFoundError(), subprocess.CompletedProcess([], 0, stdout="false\n"),
                         subprocess.CompletedProcess([], 1, stdout="")):
            for action, (_, fallback) in CONTROL.ACTIONS.items():
                with self.subTest(action=action, response=response), patch.object(CONTROL.subprocess, "run") as run:
                    run.side_effect = [response, subprocess.CompletedProcess([], 0)]
                    self.assertEqual(CONTROL.perform(action), 0)
                    self.assertEqual(run.call_args.args[0], fallback)

    def test_timeout_never_repeats_an_uncertain_action(self):
        with patch.object(CONTROL.subprocess, "run", side_effect=subprocess.TimeoutExpired("ipc", 3)) as run:
            self.assertEqual(CONTROL.perform("volume-up"), 1)
            self.assertEqual(run.call_count, 1)


if __name__ == "__main__":
    unittest.main()
