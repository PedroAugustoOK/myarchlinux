"""Multimedia shortcuts use shell IPC and retain the original tool fallback."""
import importlib.util
import os
from pathlib import Path
import socket
import subprocess
import tempfile
from threading import Thread
import unittest
from unittest.mock import patch


PATH = Path(__file__).resolve().parents[1] / "experiments/visual/hyprland/level_control.py"
SPEC = importlib.util.spec_from_file_location("level_control", PATH)
CONTROL = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(CONTROL)


class LevelControlTest(unittest.TestCase):
    def test_all_actions_use_ipc_when_accepted(self):
        for action, (ipc, _) in CONTROL.ACTIONS.items():
            with self.subTest(action=action), patch.object(CONTROL, "socket_request", return_value=None), \
                    patch.object(subprocess, "run") as run:
                run.return_value = subprocess.CompletedProcess([], 0, stdout="true\n")
                self.assertEqual(CONTROL.perform(action), 0)
                self.assertEqual(run.call_count, 1)
                self.assertEqual(run.call_args.args[0][-len(ipc):], list(ipc))

    def test_fallback_on_unavailable_shell_or_rejected_action(self):
        for response in (FileNotFoundError(), subprocess.CompletedProcess([], 0, stdout="false\n"),
                         subprocess.CompletedProcess([], 1, stdout="")):
            for action, (_, fallback) in CONTROL.ACTIONS.items():
                with self.subTest(action=action, response=response), patch.object(CONTROL, "socket_request", return_value=None), \
                        patch.object(subprocess, "run") as run:
                    run.side_effect = [response, subprocess.CompletedProcess([], 0)]
                    self.assertEqual(CONTROL.perform(action), 0)
                    self.assertEqual(run.call_args.args[0], fallback)

    def test_timeout_never_repeats_an_uncertain_action(self):
        with patch.object(CONTROL, "socket_request", return_value=None), \
                patch.object(subprocess, "run", side_effect=subprocess.TimeoutExpired("ipc", 3)) as run:
            self.assertEqual(CONTROL.perform("volume-up"), 1)
            self.assertEqual(run.call_count, 1)

    def test_socket_acknowledgement_and_lost_reply(self):
        for reply, status in ((b"true\n", 0), (b"", 1)):
            with self.subTest(reply=reply), tempfile.TemporaryDirectory() as runtime, \
                    socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as listener:
                listener.bind(str(Path(runtime) / "myarch-level-wayland-test.sock"))
                listener.listen()
                listener.settimeout(2)
                requests = []

                def serve():
                    with listener.accept()[0] as connection, connection.makefile("rb") as data:
                        connection.settimeout(2)
                        requests.append(data.readline())
                        connection.sendall(reply)

                server = Thread(target=serve)
                server.start()
                try:
                    with patch.dict(os.environ, XDG_RUNTIME_DIR=runtime, WAYLAND_DISPLAY="wayland-test"), \
                            patch.object(subprocess, "run") as run:
                        self.assertEqual(CONTROL.perform("volume-up"), status)
                        run.assert_not_called()
                finally:
                    server.join(timeout=3)
                self.assertEqual(requests, [b"volume-up\n"])

    def test_socket_rejection_uses_the_tool_fallback_directly(self):
        with patch.object(CONTROL, "socket_request", return_value=False), patch.object(subprocess, "run") as run:
            run.return_value = subprocess.CompletedProcess([], 0)
            self.assertEqual(CONTROL.perform("brightness-up"), 0)
            run.assert_called_once_with(CONTROL.ACTIONS["brightness-up"][1], timeout=5)


if __name__ == "__main__":
    unittest.main()
