"""Check default application selection with private XDG files and stub applications."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest


LAUNCHER = Path(__file__).resolve().parents[1] / "experiments/visual/hyprland/launch_default.py"


class DefaultApplicationsTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="myarch-apps-")
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        self.config = self.root / "config"
        self.data = self.root / "data"
        self.bin = self.root / "bin"
        for directory in (self.config, self.data / "applications", self.bin, self.root / "runtime"):
            directory.mkdir(parents=True, mode=0o700)
        self.log = self.root / "calls"
        self.env = {
            "PATH": f"{self.bin}:/usr/bin:/bin", "LANG": "C.UTF-8", "HOME": str(self.root),
            "XDG_CONFIG_HOME": str(self.config), "XDG_DATA_HOME": str(self.data),
            "XDG_CACHE_HOME": str(self.root / "cache"), "XDG_RUNTIME_DIR": str(self.root / "runtime"),
            "XDG_DATA_DIRS": str(self.root / "no-system-data"), "GSETTINGS_BACKEND": "memory",
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={self.root}/no-session-bus",
            "DBUS_SYSTEM_BUS_ADDRESS": f"unix:path={self.root}/no-system-bus", "CALL_LOG": str(self.log),
        }
        terminal = self.bin / "xdg-terminal-exec"
        terminal.write_text('#!/bin/sh\nprintf "terminal\\n" >> "$CALL_LOG"\n')
        terminal.chmod(0o755)
        notifier = self.bin / "notify-send"
        notifier.write_text("#!/bin/sh\nexit 0\n")
        notifier.chmod(0o755)
        for role in ("browser", "files", "music", "editor", "alternate"):
            app = self.bin / role
            app.write_text(f'#!/bin/sh\nprintf "{role}\\n" >> "$CALL_LOG"\n')
            app.chmod(0o755)
            (self.data / "applications" / f"{role}.desktop").write_text(
                f"[Desktop Entry]\nType=Application\nName=Test {role}\nExec={app}\n"
            )
        (self.config / "mimeapps.list").write_text(
            "[Default Applications]\n"
            "x-scheme-handler/https=browser.desktop;\n"
            "inode/directory=files.desktop;\n"
            "audio/mpeg=music.desktop;\n"
            "text/plain=editor.desktop;\n"
        )

    def invoke(self, role):
        return subprocess.run([str(LAUNCHER), role], env=self.env, capture_output=True, text=True, timeout=5)

    def wait_for_call(self, value):
        deadline = time.monotonic() + 3
        while time.monotonic() < deadline:
            if self.log.exists() and self.log.read_text().splitlines()[-1:] == [value]:
                return
            time.sleep(0.02)
        self.fail(f"Expected application did not launch: {value}")

    def test_automatic_roles_follow_xdg_defaults(self):
        for role in ("terminal", "browser", "files", "music", "editor"):
            with self.subTest(role=role):
                result = self.invoke(role)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.wait_for_call(role)

    def test_user_override_and_invalid_selection(self):
        path = self.config / "myarchlinux/default-apps.json"
        path.parent.mkdir()
        for role in ("terminal", "browser", "files", "music", "editor"):
            with self.subTest(role=role):
                if self.log.exists():
                    self.log.unlink()
                path.write_text(json.dumps({role: "alternate.desktop"}))
                result = self.invoke(role)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.wait_for_call("alternate")
        path.write_text(json.dumps({"browser": "../../bad.desktop"}))
        self.assertNotEqual(self.invoke("browser").returncode, 0)
        path.write_text(json.dumps({"browser": "missing.desktop"}))
        self.assertNotEqual(self.invoke("browser").returncode, 0)
        path.write_text("not json")
        self.assertNotEqual(self.invoke("browser").returncode, 0)
        self.assertEqual(self.log.read_text().splitlines(), ["alternate"])

    def test_missing_default_is_reported_without_launching(self):
        (self.config / "mimeapps.list").write_text("[Default Applications]\n")
        result = self.invoke("music")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Nenhum aplicativo padrão", result.stderr)
        self.assertFalse(self.log.exists())

    def test_file_manager_new_window_action_is_repeated(self):
        app = self.bin / "files-new-window"
        app.write_text('#!/bin/sh\nprintf "new-window\\n" >> "$CALL_LOG"\n')
        app.chmod(0o755)
        (self.data / "applications/files.desktop").write_text(
            "[Desktop Entry]\nType=Application\nName=Test Files\n"
            f"Exec={self.bin / 'files'}\nActions=new-window;\n"
            f"[Desktop Action new-window]\nName=New Window\nExec={app}\n"
        )
        for _ in range(2):
            result = self.invoke("files")
            self.assertEqual(result.returncode, 0, result.stderr)
            self.wait_for_call("new-window")
        deadline = time.monotonic() + 3
        while time.monotonic() < deadline and self.log.read_text().splitlines().count("new-window") < 2:
            time.sleep(0.02)
        self.assertEqual(self.log.read_text().splitlines(), ["new-window", "new-window"])

    def test_neovim_entry_uses_the_configured_terminal(self):
        desktop = Path(__file__).resolve().parents[1] / "config/applications/myarch-neovim.desktop"
        shutil.copyfile(desktop, self.data / "applications/myarch-neovim.desktop")
        terminal = self.bin / "xdg-terminal-exec"
        terminal.write_text('#!/bin/sh\nprintf "%s\\n" "$*" >> "$CALL_LOG"\n')
        path = self.config / "myarchlinux/default-apps.json"
        path.parent.mkdir()
        path.write_text(json.dumps({"editor": "myarch-neovim.desktop"}))
        result = self.invoke("editor")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.wait_for_call("nvim")


if __name__ == "__main__":
    unittest.main()
