"""Verify the live notification adapter against a private session bus."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest


LAB = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar"
PROBE = """\
import Quickshell
import Quickshell.Io
import "lab"
ShellRoot {
    LiveNotifications { id: notifications }
    IpcHandler {
        target: "probe"
        function state(): string {
            return JSON.stringify({ recent: notifications.recentEntries,
                history: notifications.historyEntries, banner: notifications.banner?.summary ?? "" })
        }
        function quiet(): void { notifications.quiet = true }
        function invoke(id: string): void { notifications.invoke(id, "open") }
        function archiveAll(): void { notifications.archiveAll() }
    }
}
"""
SERVICE = "org.freedesktop.Notifications"
OBJECT = "/org/freedesktop/Notifications"


def command(*args):
    return subprocess.check_output(args, text=True, stderr=subprocess.PIPE, timeout=5).strip()


def wait_for(check):
    deadline = time.monotonic() + 7
    while time.monotonic() < deadline:
        try:
            result = check()
            if result:
                return result
        except subprocess.CalledProcessError:
            pass
        time.sleep(0.05)
    raise AssertionError("Timed out waiting for the notification service")


def probe():
    assert os.environ["DBUS_SESSION_BUS_ADDRESS"] != os.environ.get("DBUS_SYSTEM_BUS_ADDRESS")
    with tempfile.TemporaryDirectory(prefix="myarch-notifications-") as directory:
        root = Path(directory)
        runtime = root / "runtime"
        runtime.mkdir(mode=0o700)
        (root / "lab").symlink_to(LAB, target_is_directory=True)
        (root / "shell.qml").write_text(PROBE)
        environment = {**os.environ, "HOME": directory, "XDG_RUNTIME_DIR": str(runtime),
                       "QT_QPA_PLATFORM": "offscreen", "QT_QUICK_BACKEND": "software"}
        os.environ["XDG_RUNTIME_DIR"] = str(runtime)
        shell = subprocess.Popen(["quickshell", "-p", str(root / "shell.qml")],
                                 env=environment, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        try:
            def ipc(method, *args):
                return command("quickshell", "ipc", "--pid", str(shell.pid), "call", "probe", method, *args)

            def state():
                return json.loads(ipc("state"))

            def dbus(method, signature="", *args):
                parameters = [signature, *args] if signature else []
                return command("busctl", "--user", "call", SERVICE, OBJECT, SERVICE, method, *parameters)

            def notify(title, body="", replaced="0", hints=(), actions=(), timeout="0"):
                result = dbus("Notify", "susssasa{sv}i", "Fixture", replaced, "", title, body,
                              str(len(actions)), *actions, str(len(hints) // 3), *hints, timeout)
                return result.split()[1]

            wait_for(lambda: dbus("GetServerInformation"))
            first = notify("Fixture original", actions=("open", "Open"))
            before = state()
            assert before["banner"] == "Fixture original", before
            assert before["recent"][0]["actions"][0]["key"] == "open", before
            assert notify("Fixture replaced", "<b>plain text</b>", replaced=first, actions=("open", "Open")) == first
            after = state()
            assert len(after["recent"]) == 1 and after["recent"][0]["title"] == "Fixture replaced", after
            assert after["recent"][0]["message"] == "<b>plain text</b>", after

            with (root / "signals").open("w") as signals:
                monitor = subprocess.Popen(["stdbuf", "-oL", "gdbus", "monitor", "--session",
                                            "--dest", SERVICE, "--object-path", OBJECT],
                                           stdout=signals, stderr=subprocess.STDOUT, text=True)
                try:
                    wait_for(lambda: "owned by" in (root / "signals").read_text())
                    ipc("invoke", first)
                    wait_for(lambda: "ActionInvoked" in (root / "signals").read_text())
                finally:
                    monitor.terminate()
                    monitor.wait(timeout=5)
            wait_for(lambda: not state()["recent"] and state()["history"][0]["id"] == first)

            short = notify("Fixture transient", hints=("transient", "b", "true"), timeout="120")
            assert all(entry["id"] != short for entry in state()["recent"])
            wait_for(lambda: not state()["banner"])
            assert all(entry["id"] != short for entry in state()["history"])

            ipc("quiet")
            quiet_id = notify("Fixture quiet")
            assert state()["recent"][0]["id"] == quiet_id and not state()["banner"]
            dbus("CloseNotification", "u", quiet_id)
            wait_for(lambda: not state()["recent"] and state()["history"][0]["id"] == quiet_id)

            notify("Fixture archive one")
            notify("Fixture archive two")
            ipc("archiveAll")
            final = state()
            assert not final["recent"] and len(final["history"]) == 4, final
        finally:
            shell.terminate()
            output, _ = shell.communicate(timeout=6)
            if sys.exc_info()[0] is not None:
                print(output, file=sys.stderr)


class StraightBarNotificationsTest(unittest.TestCase):
    def test_private_notification_lifecycle(self):
        if not all(shutil.which(program) for program in ("quickshell", "dbus-run-session", "busctl", "gdbus", "stdbuf")):
            self.skipTest("The private notification probe needs Quickshell and D-Bus tools")
        result = subprocess.run(["dbus-run-session", "--", sys.executable, __file__, "--probe"],
                                capture_output=True, text=True, timeout=25)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


if __name__ == "__main__" and sys.argv[1:] == ["--probe"]:
    probe()
