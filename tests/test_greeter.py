"""Exercise the Quickshell greeter through a disposable greetd socket."""

import json
import os
from pathlib import Path
import shutil
import socket
import struct
import subprocess
import tempfile
import time
import tomllib
import unittest

SOURCE = Path(__file__).resolve().parents[1] / "experiments/visual/greeter"
LENGTH = struct.Struct("=I")
PROBE = """    IpcHandler {
        target: "greeterTest"
        function status(): string {
            return JSON.stringify({ accepting: login.acceptingInput, secret: login.secret,
                retry: root.retry, accent: String(login.accent), background: String(login.backgroundColor),
                transitioning: login.transitioning, feedback: root.feedback })
        }
        function submit(response: string): void {
            if (login.acceptingInput)
                root.submit(response)
        }
        function power(action: string): void {
            login.powerRequested(action)
        }
    }

"""


class GreeterTest(unittest.TestCase):
    def test_denial_retry_multiple_prompts_and_session_launch(self):
        self.exercise_login(preset=True)

    def test_manual_account_on_fresh_install(self):
        command = tomllib.loads((SOURCE / "greetd.toml.example").read_text())["default_session"]["command"]
        self.assertNotIn("MYARCH_GREETER_USER=", command)
        self.assertNotIn("XKB_DEFAULT_", command)
        self.exercise_login(preset=False)

    def exercise_login(self, preset):
        cage = os.environ.get("MYARCH_TEST_CAGE")
        quickshell = shutil.which("quickshell")
        if not quickshell:
            self.skipTest("Quickshell unavailable")

        with tempfile.TemporaryDirectory(prefix="myarch-greeter-") as directory:
            private = Path(directory)
            greeter_dir = private / "visual/greeter"
            greeter_dir.mkdir(parents=True)
            shell = greeter_dir / "shell.qml"
            source = (SOURCE / shell.name).read_text()
            power_log = private / "power.log"
            power_stub = private / "power-stub"
            power_stub.write_text('#!/bin/sh\nprintf "%s %s\\n" "$1" "$2" >> "$MYARCH_TEST_POWER_LOG"\nexit 1\n')
            power_stub.chmod(0o700)
            self.assertIn('"/usr/bin/systemctl"', source)
            shell.write_text(source.replace('"/usr/bin/systemctl"', json.dumps(str(power_stub)))
                             .replace("    property string userName:", PROBE + "    property string userName:", 1))
            shutil.copyfile(SOURCE / "LoginView.qml", greeter_dir / "LoginView.qml")
            palette = private / "greeter-theme.json"
            palette.write_text(json.dumps({"version": 1, "colors": {
                "frame": "#1d1b25", "foreground": "#e9e1f1", "accent": "#cbb8f4"}}))
            env = {
                **os.environ,
                "HOME": str(private),
                "XDG_RUNTIME_DIR": str(private),
                "XDG_CONFIG_HOME": str(private / "config"),
                "XDG_CACHE_HOME": str(private / "cache"),
                "XDG_DATA_HOME": str(private / "data"),
                "XDG_STATE_HOME": str(private / "state"),
                "QT_QPA_PLATFORM": "offscreen",
                "QT_QUICK_BACKEND": "software",
                "GREETD_SOCK": str(private / "greetd.sock"),
                "MYARCH_GREETER_USER": "myarch-test",
                "MYARCH_GREETER_THEME_PATH": str(palette),
                "MYARCH_TEST_POWER_LOG": str(power_log),
                "DBUS_SESSION_BUS_ADDRESS": f"unix:path={private / 'no-session-bus'}",
            }
            if not preset:
                env.pop("MYARCH_GREETER_USER")
            command = [quickshell, "-p", str(shell)]
            if cage:
                env.update(QT_QPA_PLATFORM="wayland", WLR_BACKENDS="headless",
                           WLR_HEADLESS_OUTPUTS="1", WLR_RENDERER="pixman")
                for key in ("DISPLAY", "WAYLAND_DISPLAY", "HYPRLAND_INSTANCE_SIGNATURE"):
                    env.pop(key, None)
                command = [cage, "-s", "--", *command]
            with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as listener:
                listener.bind(env["GREETD_SOCK"])
                listener.listen()
                listener.settimeout(5)
                with (private / "log").open("w+") as log:
                    process = subprocess.Popen(command, env=env,
                                               stdout=log, stderr=subprocess.STDOUT)
                    try:
                        connection, _ = listener.accept()
                        with connection, connection.makefile("rb") as reader:
                            connection.settimeout(5)

                            def receive():
                                size = LENGTH.unpack(reader.read(LENGTH.size))[0]
                                return json.loads(reader.read(size))

                            def send(**message):
                                payload = json.dumps(message).encode()
                                connection.sendall(LENGTH.pack(len(payload)) + payload)

                            def call(method, *args):
                                run = subprocess.run([quickshell, "ipc", "--any-display", "-p", str(shell), "call",
                                                      "greeterTest", method, *args],
                                                     env=env, capture_output=True, text=True, timeout=2)
                                return run.stdout if run.returncode == 0 else ""

                            def wait_status(**expected):
                                status = {}
                                for _ in range(60):
                                    status = json.loads(call("status") or "{}")
                                    if all(status.get(key) == value for key, value in expected.items()):
                                        return
                                    time.sleep(0.05)
                                self.fail(f"Expected {expected}, received {status}")

                            create = {"type": "create_session", "username": "myarch-test"}
                            if not preset:
                                wait_status(accepting=True, secret=False)
                                call("submit", "myarch-test")
                            self.assertEqual(receive(), create)
                            wait_status(accent="#cbb8f4", transitioning=False)
                            replacement = palette.with_suffix(".tmp")
                            replacement.write_text(json.dumps({"version": 1, "colors": {
                                "frame": "#1a2f28", "foreground": "#e1f1e9", "accent": "#89d7b5"}}))
                            replacement.replace(palette)
                            wait_status(accent="#89d7b5", background="#1a2f28")
                            replacement.write_text('{"version":1,"colors":{"accent":"invalid"}}')
                            replacement.replace(palette)
                            time.sleep(0.1)
                            wait_status(accent="#89d7b5", background="#1a2f28")
                            call("power", "invalid")
                            self.assertFalse(power_log.exists())
                            call("power", "reboot")
                            wait_status(feedback="Ação de energia indisponível.")
                            self.assertEqual(power_log.read_text().splitlines(), ["--no-ask-password reboot"])
                            call("power", "poweroff")
                            for _ in range(60):
                                if "--no-ask-password poweroff" in power_log.read_text():
                                    break
                                time.sleep(0.05)
                            self.assertEqual(power_log.read_text().splitlines(),
                                             ["--no-ask-password reboot", "--no-ask-password poweroff"])
                            send(type="auth_message", auth_message_type="secret", auth_message="Password:")
                            wait_status(accepting=True, secret=True)
                            call("submit", "wrong-fixture-response")
                            self.assertEqual(receive(), {
                                "type": "post_auth_message_response", "response": "wrong-fixture-response",
                            })
                            send(type="error", error_type="auth_error", description="Fixture denial")
                            self.assertEqual(receive(), {"type": "cancel_session"})
                            send(type="success")
                            wait_status(accepting=True, retry=True)
                            self.assertIsNone(process.poll())
                            call("submit", "")
                            self.assertEqual(receive(), create)
                            send(type="auth_message", auth_message_type="info", auth_message="Fixture notice")
                            self.assertEqual(receive(), {"type": "post_auth_message_response"})
                            send(type="auth_message", auth_message_type="visible", auth_message="Fixture prompt")
                            wait_status(accepting=True, secret=False, retry=False)
                            call("submit", "visible-fixture-response")
                            self.assertEqual(receive(), {
                                "type": "post_auth_message_response", "response": "visible-fixture-response",
                            })
                            send(type="auth_message", auth_message_type="secret", auth_message="Password:")
                            wait_status(accepting=True, secret=True)
                            call("submit", "valid-fixture-response")
                            self.assertEqual(receive(), {
                                "type": "post_auth_message_response", "response": "valid-fixture-response",
                            })
                            started = time.monotonic()
                            send(type="success")
                            wait_status(transitioning=True)
                            launch = receive()
                            self.assertGreaterEqual(time.monotonic() - started, 0.48)
                            self.assertEqual(launch["type"], "start_session")
                            self.assertEqual(launch["cmd"][:3], ["/usr/bin/start-hyprland", "--", "-c"])
                            self.assertTrue(launch["cmd"][3].endswith("/../hyprland/hyprland.lua"))
                            self.assertEqual(launch["env"], ["XDG_SESSION_TYPE=wayland"])
                            send(type="success")
                            self.assertEqual(process.wait(timeout=5), 0)
                    except (OSError, ValueError, struct.error, subprocess.SubprocessError) as error:
                        log.seek(0)
                        self.fail(f"{error}\n{log.read()}")
                    finally:
                        if process.poll() is None:
                            process.kill()
                            process.wait()
