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
    property string generation: "v1"
    LiveNotifications { id: notifications }
    IpcHandler {
        target: "probe"
        function state(): string {
            return JSON.stringify({ generation: generation, recent: notifications.recentEntries,
                history: notifications.historyEntries, banner: notifications.banner?.summary ?? "",
                quiet: notifications.quiet, storeReady: notifications.storeReady,
                entries: notifications.bannerEntries, group: Math.max(0, notifications.bannerEntries.length - 1) })
        }
        function quiet(): void { notifications.quiet = true }
        function hide(): void { notifications.hideBanner() }
        function unquiet(): void { notifications.quiet = false }
        function fullscreen(value: bool): void { notifications.fullscreen = value }
        function clear(): void { notifications.clearHistory() }
        function act(): bool { return notifications.actLatest() }
        function copy(id: string): bool { return notifications.copyCode(id) }
        function link(value: string): string { return notifications.safeLink(value) }
        function dismissOne(): void { notifications.dismissLatest() }
        function dismissAll(): void { notifications.dismissAll() }
        function invoke(id: string): void { notifications.invoke(id, "open") }
        function activate(id: string): void { notifications.activateBanner(id) }
        function dismissBanner(): void { notifications.dismissBanner() }
        function dismissBannerEntry(id: string): void { notifications.dismissBannerEntry(id) }
        function hover(value: bool): void { notifications.setBannerHovered(value) }
        function expireNow(): void {
            const deadlines = {}
            for (const notification of notifications.activeNotifications)
                deadlines[String(notification.id)] = Date.now() - 1
            notifications.expiresAt = deadlines
            notifications.expireDue()
        }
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
        except (subprocess.CalledProcessError, json.JSONDecodeError):
            pass
        time.sleep(0.05)
    raise AssertionError("Timed out waiting for the notification service")


def probe():
    assert os.environ["DBUS_SESSION_BUS_ADDRESS"] != os.environ.get("DBUS_SYSTEM_BUS_ADDRESS")
    with tempfile.TemporaryDirectory(prefix="myarch-notifications-") as directory:
        root = Path(directory)
        runtime = root / "runtime"
        runtime.mkdir(mode=0o700)
        lab = root / "lab"
        lab.mkdir()
        for name in ("LiveNotifications.qml", "notification_store.py"):
            shutil.copy(LAB / name, lab / name)
        (lab / "notification_copy_code.py").write_text(
            "import pathlib, sys\n"
            "pathlib.Path.home().joinpath('copied').write_text(sys.stdin.read())\n"
            "assert len(sys.argv) == 1\n")
        (root / "shell.qml").write_text(PROBE)
        environment = {**os.environ, "HOME": directory, "XDG_RUNTIME_DIR": str(runtime),
                       "XDG_STATE_HOME": str(root / "state"), "XDG_DATA_HOME": str(root / "data"),
                       "XDG_DATA_DIRS": str(root / "no-data"), "QS_NO_RELOAD_POPUP": "1",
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

            def notify(title, body="", replaced="0", hints=(), actions=(), timeout="0", app="Fixture"):
                result = dbus("Notify", "susssasa{sv}i", app, replaced, "", title, body,
                              str(len(actions)), *actions, str(len(hints) // 3), *hints, timeout)
                return result.split()[1]

            wait_for(lambda: dbus("GetServerInformation"))
            capabilities = dbus("GetCapabilities")
            assert '"body"' in capabilities and '"x-kde-origin-name"' in capabilities, capabilities
            wait_for(lambda: state()["storeReady"])
            first = notify("Fixture original", actions=("open", "Open"))
            before = state()
            assert before["banner"] == "Fixture original", before
            assert before["recent"][0]["actions"][0]["key"] == "open", before
            assert notify("Fixture replaced", "<b>plain text</b>", replaced=first, actions=("open", "Open")) == first
            after = state()
            assert len(after["recent"]) == 1 and after["recent"][0]["title"] == "Fixture replaced", after
            assert after["recent"][0]["message"] == "plain text", after
            state_file = root / "state/myarchlinux/notifications/state.json"
            wait_for(lambda: state_file.exists() and len(json.loads(state_file.read_text()).get("live", [])) == 1)
            with (root / "shell.qml").open("r+b") as config:
                config.write(PROBE.replace('generation: "v1"', 'generation: "v2"').encode())
                config.flush()
            wait_for(lambda: state()["generation"] == "v2" and state()["storeReady"])
            retained = state()
            assert len(retained["recent"]) == 1 and retained["recent"][0]["id"] == first, retained
            assert retained["recent"][0]["actions"][0]["key"] == "open", retained

            with (root / "signals").open("w") as signals:
                monitor = subprocess.Popen(["stdbuf", "-oL", "gdbus", "monitor", "--session",
                                            "--dest", SERVICE, "--object-path", OBJECT],
                                           stdout=signals, stderr=subprocess.STDOUT, text=True)
                try:
                    wait_for(lambda: "owned by" in (root / "signals").read_text())
                    ipc("activate", first)
                    wait_for(lambda: "ActionInvoked" in (root / "signals").read_text())
                finally:
                    monitor.terminate()
                    monitor.wait(timeout=5)
            wait_for(lambda: not state()["recent"] and state()["history"][0]["id"] == first)

            short = notify("Fixture transient", hints=("transient", "b", "true"), timeout="120")
            assert all(entry["id"] != short for entry in state()["recent"])
            ipc("hide")
            wait_for(lambda: not state()["banner"])
            assert all(entry["id"] != short for entry in state()["history"])

            ipc("quiet")
            quiet_id = notify("Fixture quiet")
            wait_for(lambda: not state()["recent"] and state()["history"][0]["id"] == quiet_id)
            assert not state()["banner"]
            sensitive = notify("Verification code", "Your code is 593748")
            wait_for(lambda: state()["history"][0]["id"] == sensitive)
            state_file = root / "state/myarchlinux/notifications/state.json"
            wait_for(lambda: state_file.exists() and "593748" not in state_file.read_text() and
                     "Notificação sensível" in state_file.read_text())

            notify("Fixture archive one")
            notify("Fixture archive two")
            ipc("archiveAll")
            final = state()
            assert not final["recent"] and len(final["history"]) == 5, final
            assert final["quiet"]
            wait_for(lambda: state_file.exists() and json.loads(state_file.read_text())["quiet"])
            assert (state_file.stat().st_mode & 0o777) == 0o600
            assert (state_file.parent.stat().st_mode & 0o777) == 0o700

            critical = notify("Fixture critical", hints=("urgency", "y", "2"))
            wait_for(lambda: state()["banner"] == "Fixture critical")
            assert state()["recent"][0]["id"] == critical
            ipc("archiveAll")
            wait_for(lambda: len(json.loads(state_file.read_text())["history"]) == 6)
            shell.terminate()
            shell.communicate(timeout=6)
            shell = subprocess.Popen(["quickshell", "-p", str(root / "shell.qml")],
                                     env=environment, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            wait_for(lambda: state()["storeReady"])
            restored = state()
            assert restored["quiet"] and len(restored["history"]) == 6, restored
            assert next(entry for entry in restored["history"] if entry["id"] == critical)["critical"]
            assert all("593748" not in entry["message"] for entry in restored["history"])
            assert all(not entry["actions"] for entry in restored["history"])
            ipc("clear")
            wait_for(lambda: not state()["history"] and not json.loads(state_file.read_text())["history"])
            ipc("unquiet")
            ipc("fullscreen", "true")
            fullscreen_id = notify("Fullscreen normal", "Private")
            wait_for(lambda: not state()["recent"] and state()["history"][0]["id"] == fullscreen_id)
            assert not state()["banner"]
            critical_id = notify("Fullscreen critical", hints=("urgency", "y", "2"))
            wait_for(lambda: state()["banner"] == "Fullscreen critical")
            ipc("archiveAll")
            wait_for(lambda: not state()["recent"])
            ipc("fullscreen", "false")
            ipc("clear")
            expiring = notify("Expires", "Private", timeout="100")
            ipc("hover", "true")
            ipc("expireNow")
            assert state()["recent"][0]["id"] == expiring
            ipc("hover", "false")
            ipc("expireNow")
            wait_for(lambda: not state()["recent"] and state()["history"][0]["id"] == expiring)
            ipc("clear")
            notify("Ana", "Mensagem de teste", app="Telegram")
            person = state()["recent"][0]
            assert person["initials"] == "AN" and person["origin"] == "Telegram", person
            ipc("archiveAll")
            wait_for(lambda: not state()["recent"])
            ipc("clear")
            notify("First site", "https://example.org/first", app="Firefox")
            notify("Second site", "example.org\n\nMail subject\nMessage preview", app="Firefox")
            grouped = state()
            assert grouped["group"] == 1 and grouped["recent"][0]["origin"] == "example.org", grouped
            assert grouped["recent"][0]["message"] == "Mail subject\nMessage preview", grouped
            notify("Different site", "Real mail body", app="Chromium",
                   hints=("x-kde-origin-name", "s", "example.net"))
            assert state()["group"] == 0
            assert state()["recent"][0]["message"] == "Real mail body"
            assert ipc("act") == "true"
            wait_for(lambda: len(state()["recent"]) == 2)
            multi = notify("Multiple actions", actions=("one", "One", "two", "Two"))
            assert ipc("act") == "false"
            ipc("dismissOne")
            wait_for(lambda: all(entry["id"] != multi for entry in state()["recent"]))
            ipc("dismissAll")
            wait_for(lambda: not state()["recent"])
            ipc("clear")
            notify("First mail", "Body", app="Fixture mail")
            stamp = time.monotonic()
            notify("Second mail", "Body", app="Fixture mail")
            assert state()["group"] == 1
            ipc("dismissBanner")
            wait_for(lambda: not state()["banner"] and not state()["recent"])
            assert len(state()["history"]) == 2
            assert time.monotonic() - stamp < 2.5
            ipc("clear")
            older = notify("First hovering mail", "Earlier message", app="Fixture mail", timeout="100")
            newer = notify("Second hovering mail", "New message", app="Fixture mail", timeout="100")
            ipc("hover", "true")
            incoming = notify("Mail during hover", "Newest message", app="Fixture mail", timeout="100")
            foreign = notify("Other app", "Other message", app="Unrelated", timeout="100")
            ipc("expireNow")
            assert [entry["id"] for entry in state()["entries"]] == [newer, incoming, older]
            ipc("dismissBannerEntry", foreign)
            assert any(entry["id"] == foreign for entry in state()["recent"])
            ipc("dismissBannerEntry", older)
            assert [entry["id"] for entry in state()["entries"]] == [newer, incoming]
            ipc("dismissBannerEntry", newer)
            assert [entry["id"] for entry in state()["entries"]] == [incoming]
            ipc("dismissBannerEntry", incoming)
            wait_for(lambda: state()["banner"] == "Other app")
            assert {entry["id"] for entry in state()["history"]} == {older, newer, incoming}
            ipc("dismissAll")
            ipc("clear")
            first = notify("Hover keeps content")
            ipc("hover", "true")
            notify("Waiting while hovered")
            time.sleep(5.1)
            assert state()["banner"] == "Hover keeps content"
            ipc("hover", "false")
            wait_for(lambda: state()["banner"] == "Waiting while hovered")
            start = time.monotonic()
            wait_for(lambda: not state()["banner"])
            assert 4.6 < time.monotonic() - start < 5.6
            assert any(entry["id"] == first for entry in state()["recent"])
            ipc("dismissAll")
            ipc("clear")
            code_id = notify("Verification code", "Your code is 123456", actions=("open", "Open"))
            assert ipc("copy", code_id) == "true"
            wait_for(lambda: (root / "copied").exists() and (root / "copied").read_text() == "123456")
            assert ipc("link", "https://example.org/a") == "https://example.org/a"
            assert not ipc("link", "https://user@example.org/")
            assert not ipc("link", "javascript:alert(1)")
            wait_for(lambda: state_file.exists() and len(json.loads(state_file.read_text()).get("live", [])) == 1)
            persisted = json.loads(state_file.read_text())
            assert "123456" not in json.dumps(persisted) and persisted["live"][0]["title"] == "Notificação sensível"
            shell.terminate()
            shell.communicate(timeout=6)
            shell = subprocess.Popen(["quickshell", "-p", str(root / "shell.qml")],
                                     env=environment, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            wait_for(lambda: state()["storeReady"] and len(state()["recent"]) == 1)
            recovered = state()["recent"][0]
            assert recovered["id"].startswith("restored:") and not recovered["actions"], recovered
            assert "123456" not in recovered["message"]
            ipc("archiveAll")
            wait_for(lambda: not state()["recent"] and len(state()["history"]) == 1)
        finally:
            shell.terminate()
            output, _ = shell.communicate(timeout=6)
            if sys.exc_info()[0] is not None:
                print(output, file=sys.stderr)


def slow_start_probe():
    with tempfile.TemporaryDirectory(prefix="myarch-notifications-slow-") as directory:
        root = Path(directory)
        runtime = root / "runtime"
        runtime.mkdir(mode=0o700)
        lab = root / "lab"
        lab.mkdir()
        shutil.copy2(LAB / "LiveNotifications.qml", lab / "LiveNotifications.qml")
        store = (LAB / "notification_store.py").read_text()
        (lab / "notification_store.py").write_text(store.replace("data = load(path)", "time.sleep(1.5)\n        data = load(path)"))
        (root / "shell.qml").write_text(PROBE)
        state_dir = root / "state/myarchlinux/notifications"
        state_dir.mkdir(parents=True, mode=0o700)
        (state_dir / "state.json").write_text(json.dumps({"quiet": True, "history": [], "live": []}))
        env = {**os.environ, "HOME": directory, "XDG_RUNTIME_DIR": str(runtime),
               "XDG_STATE_HOME": str(root / "state"), "QT_QPA_PLATFORM": "offscreen",
               "QT_QUICK_BACKEND": "software", "QS_NO_RELOAD_POPUP": "1"}
        os.environ["XDG_RUNTIME_DIR"] = str(runtime)
        shell = subprocess.Popen(["quickshell", "-p", str(root / "shell.qml")], env=env,
                                 stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        try:
            def state():
                raw = command("quickshell", "ipc", "--pid", str(shell.pid), "call", "probe", "state")
                return json.loads(raw)
            def server_ready():
                return command("busctl", "--user", "call", SERVICE, OBJECT, SERVICE, "GetServerInformation")
            wait_for(server_ready)
            assert not state()["storeReady"]
            command("busctl", "--user", "call", SERVICE, OBJECT, SERVICE, "Notify",
                    "susssasa{sv}i", "Fixture", "0", "", "Delayed state", "Private", "0", "0", "0")
            during = state()
            assert not during["banner"], during
            wait_for(lambda: state()["storeReady"] and len(state()["history"]) == 1)
            after = state()
            assert after["quiet"] and not after["recent"] and not after["banner"], after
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
                                capture_output=True, text=True, timeout=35)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def test_quiet_applies_to_notifications_received_during_storage_load(self):
        if not all(shutil.which(program) for program in ("quickshell", "dbus-run-session", "busctl")):
            self.skipTest("The private notification probe needs Quickshell and D-Bus tools")
        result = subprocess.run(["dbus-run-session", "--", sys.executable, __file__, "--probe-slow"],
                                capture_output=True, text=True, timeout=15)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


if __name__ == "__main__" and sys.argv[1:] == ["--probe"]:
    probe()
elif __name__ == "__main__" and sys.argv[1:] == ["--probe-slow"]:
    slow_start_probe()
