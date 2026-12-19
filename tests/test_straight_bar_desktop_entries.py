"""Check the launcher catalog using a temporary, standalone XDG profile."""

import json
import os
from pathlib import Path
import selectors
import subprocess
import sys
import tempfile
import time
import unittest


HELPER = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/desktop_entries.py"


class StraightBarDesktopEntries(unittest.TestCase):
    def setUp(self):
        gi = subprocess.run(
            [sys.executable, "-c", "import gi; gi.require_version('GioUnix', '2.0')"],
            capture_output=True,
        )
        if gi.returncode:
            self.skipTest("PyGObject with the GioUnix namespace is unavailable")

        profile = self.enterContext(tempfile.TemporaryDirectory())
        self.profile = Path(profile)
        for source in ("user", "system"):
            (self.profile / source / "applications").mkdir(parents=True)
        self.env = {
            **os.environ, "XDG_CURRENT_DESKTOP": "MyArchTest", "LC_ALL": "C.UTF-8",
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={self.profile}/no-session-bus",
        }

    def desktop(self, source, desktop_id, name, **keys):
        entry = {"Type": "Application", "Name": name, "Exec": "/usr/bin/true"}
        entry.update(keys)
        path = self.profile / source / "applications" / desktop_id
        path.write_text("[Desktop Entry]\n" + "".join(f"{key}={value}\n" for key, value in entry.items()))

    def helper_command(self, *args):
        return [sys.executable, str(HELPER), "--profile", str(self.profile), *args]

    def helper(self, *args):
        return subprocess.run(self.helper_command(*args), env=self.env,
                              capture_output=True, text=True, timeout=5)

    def test_discovery_respects_profile_precedence_and_visibility(self):
        self.desktop("system", "repeat.desktop", "System duplicate")
        self.desktop("user", "repeat.desktop", "User override", Icon="terminal")
        self.desktop("system", "masked.desktop", "System masked app")
        self.desktop("user", "masked.desktop", "Hidden override", Hidden="true")
        self.desktop("user", "nodisplay.desktop", "No display", NoDisplay="true")
        self.desktop("user", "other.desktop", "Other desktop", OnlyShowIn="Other;")
        self.desktop("user", "available.desktop", "Available app", OnlyShowIn="MyArchTest;")
        self.desktop("user", "unavailable.desktop", "Unavailable app", TryExec="/no-such-myarch-app")
        self.desktop("user", "terminal.desktop", "Terminal app", Terminal="true")
        self.desktop("user", "dbus.desktop", "D-Bus app", DBusActivatable="true")
        run = self.helper("list")
        self.assertEqual(run.returncode, 0, run.stderr)
        self.assertEqual(json.loads(run.stdout), [
            {"id": "available.desktop", "name": "Available app"},
            {"id": "dbus.desktop", "name": "D-Bus app"},
            {"id": "terminal.desktop", "name": "Terminal app"},
            {"id": "repeat.desktop", "name": "User override", "icon": "terminal"},
        ])

    def test_watch_updates_on_create_modify_and_remove(self):
        self.desktop("user", "first.desktop", "First")
        with subprocess.Popen(self.helper_command("watch"), env=self.env,
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, bufsize=1) as watcher:
            selector = selectors.DefaultSelector()
            selector.register(watcher.stdout, selectors.EVENT_READ)
            def snapshot():
                self.assertTrue(selector.select(timeout=8), "catalog update timed out")
                return json.loads(watcher.stdout.readline())
            self.assertEqual([a["name"] for a in snapshot()], ["First"])
            self.desktop("user", "second.desktop", "Second", GenericName="Editor", Keywords="write;notes;")
            data = snapshot()
            self.assertEqual([a["name"] for a in data], ["First", "Second"])
            self.assertEqual(data[1]["genericname"], "Editor")
            self.assertEqual(data[1]["keywords"].strip(), "write notes")
            (self.profile / "user/applications/first.desktop").unlink()
            self.assertEqual([a["name"] for a in snapshot()], ["Second"])
            watcher.terminate()
            watcher.wait(timeout=5)
            selector.close()

    def test_watch_resolves_icons_from_newly_installed_entries(self):
        gtk = subprocess.run(
            [sys.executable, "-c", "import gi; gi.require_version('Gtk', '4.0')"],
            capture_output=True,
        )
        if gtk.returncode:
            self.skipTest("GTK 4 icon lookup unavailable")

        theme = self.profile / "system/icons/hicolor"
        theme.mkdir(parents=True)
        (theme / "index.theme").write_text(
            "[Icon Theme]\nName=Hicolor\nDirectories=scalable/apps\n\n"
            "[scalable/apps]\nSize=48\nType=Scalable\nMinSize=16\nMaxSize=128\nContext=Applications\n"
        )
        self.desktop("user", "first.desktop", "First", Icon="myarch-fixture-absent")
        with subprocess.Popen(self.helper_command("watch"), env=self.env,
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True) as watcher, \
                selectors.DefaultSelector() as selector:
            try:
                selector.register(watcher.stdout, selectors.EVENT_READ)
                self.assertTrue(selector.select(timeout=5), "initial catalog timed out")
                self.assertEqual(json.loads(watcher.stdout.readline())[0]["icon"], "myarch-fixture-absent")

                icon = self.profile / "user/icons/hicolor/scalable/apps/myarch-fixture-app.svg"
                icon.parent.mkdir(parents=True)
                icon.write_text('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24">'
                                '<rect width="24" height="24" fill="green"/></svg>')
                self.desktop("user", "second.desktop", "Second", Icon=icon.stem)
                self.assertTrue(selector.select(timeout=5), "installation catalog update timed out")
                installed = json.loads(watcher.stdout.readline())[1]
                self.assertEqual(installed["id"], "second.desktop")
                self.assertEqual(installed["icon"], icon.as_uri())
            finally:
                watcher.terminate()
                watcher.wait(timeout=5)

    def test_terminal_entry_uses_terminal_launcher(self):
        wrapper = self.profile / "xdg-terminal-exec"
        output = self.profile / "terminal-args"
        wrapper.write_text("#!/usr/bin/python3\nimport sys\nfrom pathlib import Path\n" +
                           f"Path({str(output)!r}).write_text('\\n'.join(sys.argv[1:]))\n")
        wrapper.chmod(0o755)
        self.env["PATH"] = str(self.profile) + ":/usr/bin:/bin"
        self.desktop("user", "terminal.desktop", "Terminal app", Terminal="true", Exec="/usr/bin/true --example")
        result = self.helper("launch", "terminal.desktop")
        self.assertEqual(result.returncode, 0, result.stderr)
        deadline = time.monotonic() + 3
        while not output.exists() and time.monotonic() < deadline:
            time.sleep(0.01)
        self.assertIn("--example", output.read_text())

    def test_dbus_activatable_application_receives_activation(self):
        import shutil
        if not shutil.which("dbus-run-session"):
            self.skipTest("dbus-run-session unavailable")
        destination = self.profile / "activated"
        service = self.profile / "service.py"
        service.write_text("""import dbus, dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib
from pathlib import Path
DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
name = dbus.service.BusName('org.example.CatalogTest', bus)
class Application(dbus.service.Object):
    @dbus.service.method('org.freedesktop.Application', in_signature='a{sv}', out_signature='')
    def Activate(self, platform):
        Path(DESTINATION).touch()
        GLib.timeout_add(50, loop.quit)
app = Application(bus, '/org/example/CatalogTest')
loop = GLib.MainLoop()
Path(READY).touch()
loop.run()
""".replace("DESTINATION", repr(str(destination))).replace("READY", repr(str(self.profile / "ready"))))
        self.desktop("user", "org.example.CatalogTest.desktop", "D-Bus app", DBusActivatable="true")
        orchestrator = self.profile / "orchestrate.py"
        orchestrator.write_text("""import os, subprocess, sys, time
service = subprocess.Popen([sys.executable, SERVICE])
try:
    for _ in range(300):
        if os.path.exists(READY): break
        time.sleep(.01)
    else: sys.exit(2)
    result = subprocess.run(HELPER, timeout=5)
    if result.returncode: sys.exit(result.returncode)
    service.wait(timeout=5)
finally:
    service.kill() if service.poll() is None else None
""".replace("SERVICE", repr(str(service))).replace("READY", repr(str(self.profile / "ready")))
        .replace("HELPER", repr(self.helper_command("launch", "org.example.CatalogTest.desktop"))))
        result = subprocess.run(["dbus-run-session", "--", sys.executable, str(orchestrator)],
                                env=self.env, capture_output=True, text=True, timeout=12)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(destination.exists())

    def test_session_catalog_uses_inherited_xdg_paths(self):
        icon = self.profile / "App icon #1.png"
        self.desktop("user", "session.desktop", "Session catalog application", Icon=str(icon))
        run = subprocess.run(
            [sys.executable, str(HELPER), "--session", "list"],
            env={
                **self.env, "XDG_DATA_HOME": str(self.profile / "user"),
                "XDG_DATA_DIRS": str(self.profile / "system"),
            },
            capture_output=True, text=True, timeout=5,
        )
        self.assertEqual(run.returncode, 0, run.stderr)
        self.assertEqual(json.loads(run.stdout), [
            {"id": "session.desktop", "name": "Session catalog application", "icon": icon.as_uri()},
        ])

    def test_launch_reports_unavailable_entry_and_spawn_failure(self):
        self.desktop("user", "bad-directory.desktop", "Broken working directory",
                     Path=str(self.profile / "missing"))
        for desktop_id in ("bad-directory.desktop", "absent.desktop"):
            with self.subTest(desktop_id=desktop_id):
                run = self.helper("launch", desktop_id)
                self.assertNotEqual(run.returncode, 0)
                self.assertIn("Desktop entries:", run.stderr)

    def test_launched_process_survives_helper_pipes_closing(self):
        gate = self.profile / "helper-exited"
        finished = self.profile / "child-finished"
        probe = self.profile / "test app.py"
        probe.write_text(
            "from pathlib import Path\n"
            "import sys, time\n"
            f"gate = Path({str(gate)!r})\n"
            "deadline = time.monotonic() + 3\n"
            "while not gate.exists() and time.monotonic() < deadline:\n"
            "    time.sleep(0.01)\n"
            "print('stdout', flush=True)\n"
            "print('stderr', file=sys.stderr, flush=True)\n"
            f"Path({str(finished)!r}).touch()\n"
        )
        self.desktop("user", "probe.desktop", "Child process probe", Exec=f'{sys.executable} "{probe}"')
        with subprocess.Popen(self.helper_command("launch", "probe.desktop"), env=self.env,
                              stdout=subprocess.PIPE, stderr=subprocess.PIPE) as launch:
            self.assertEqual(launch.wait(timeout=5), 0)
        gate.touch()
        deadline = time.monotonic() + 3
        while not finished.exists() and time.monotonic() < deadline:
            time.sleep(0.01)
        self.assertTrue(finished.exists())
