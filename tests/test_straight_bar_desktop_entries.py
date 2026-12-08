"""Check the launcher catalog using a temporary, standalone XDG profile."""

import json
import os
from pathlib import Path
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
            {"id": "repeat.desktop", "name": "User override", "icon": "terminal"},
        ])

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
