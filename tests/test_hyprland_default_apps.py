"""Check default application selection with private XDG files and stub applications."""
import json
import os
import shutil
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

LAUNCHER = Path(__file__).resolve().parents[1] / "experiments/visual/hyprland/launch_default.py"
MENU = LAUNCHER.with_name("default_apps.py")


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
            "XDG_DATA_DIRS": str(self.root / "no-system-data"),
            "XDG_CONFIG_DIRS": str(self.root / "no-system-config"), "GSETTINGS_BACKEND": "memory",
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

    def menu(self, *args, stdin=None):
        return subprocess.run(["/usr/bin/python3", str(MENU), *args], env=self.env,
                              input=stdin, capture_output=True, text=True, timeout=10)

    def desktop_entry(self, desktop_id, lines):
        (self.data / "applications" / desktop_id).write_text(
            "[Desktop Entry]\nType=Application\n" + "\n".join(lines) + "\n")

    def test_browser_menu_updates_links_and_preserves_other_preferences(self):
        desktop_id = "test-browser.desktop"
        self.desktop_entry(desktop_id, ["Name=Test Browser", "Exec=/usr/bin/true %U", "Categories=WebBrowser;",
                                        "MimeType=text/html;x-scheme-handler/http;x-scheme-handler/https;"])
        self.env["XDG_CURRENT_DESKTOP"] = "Hyprland"
        scoped = self.config / "hyprland-mimeapps.list"
        scoped.write_text("[Default Applications]\nx-scheme-handler/http=browser.desktop;\ntext/plain=editor.desktop;\n")
        choices = self.config / "myarchlinux/default-apps.json"
        choices.parent.mkdir()
        choices.write_text('{"browser":"browser.desktop","files":"alternate.desktop","other":7}')
        result = self.menu("set", "browser", desktop_id)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout)["browser"]["selected"], desktop_id)
        self.assertEqual(json.loads(choices.read_text()), {"files": "alternate.desktop", "other": 7})
        for mime in ("x-scheme-handler/http", "x-scheme-handler/https", "text/html"):
            value = subprocess.check_output(["/usr/bin/python3", "-c",
                "from gi.repository import Gio; import sys; print(Gio.AppInfo.get_default_for_type(sys.argv[1],False).get_id())",
                mime], env=self.env, text=True)
            self.assertEqual(value.strip(), desktop_id)
        self.assertIn("text/plain=editor.desktop;", scoped.read_text())

    def test_package_registration_keeps_existing_handlers_and_explicit_future_choices(self):
        mimeapps = self.config / "mimeapps.list"
        mimeapps.write_text("[Default Applications]\ntext/html=new.desktop;\ntext/plain=editor.desktop;\n")
        types = ("x-scheme-handler/https", "x-scheme-handler/http", "text/html")
        app_fields = ["Name=Browser", "Exec=/usr/bin/true %U", "Categories=WebBrowser;",
                      "MimeType=" + ";".join(types) + ";"]
        self.desktop_entry("old.desktop", app_fields)
        cache = self.data / "applications" / "mimeinfo.cache"
        cache.write_text("[MIME Cache]\n" + "".join(f"{mime}=old.desktop;\n" for mime in types))
        before = self.menu("capture-defaults")
        self.assertEqual(before.returncode, 0, before.stderr)
        self.assertEqual(json.loads(before.stdout)["handlers"][types[0]], "old.desktop")
        self.desktop_entry("new.desktop", app_fields)
        cache.write_text("[MIME Cache]\n" + "".join(f"{mime}=new.desktop;old.desktop;\n" for mime in types))
        defaults = json.loads(self.menu("capture-defaults").stdout)["handlers"]
        self.assertEqual(defaults[types[0]], "new.desktop")
        preserve = self.menu("preserve-defaults", stdin=before.stdout)
        self.assertEqual(preserve.returncode, 0, preserve.stderr)
        defaults = json.loads(self.menu("capture-defaults").stdout)["handlers"]
        self.assertEqual([defaults[mime] for mime in types], ["old.desktop", "old.desktop", "new.desktop"])
        self.assertIn("text/plain=editor.desktop;", mimeapps.read_text())
        result = self.menu("set", "browser", "new.desktop")
        self.assertEqual(result.returncode, 0, result.stderr)
        explicit = mimeapps.read_bytes()
        preserve = self.menu("preserve-defaults", stdin=before.stdout)
        self.assertEqual(preserve.returncode, 0, preserve.stderr)
        self.assertEqual(mimeapps.read_bytes(), explicit)

    def test_music_shortcut_choice_and_automatic_reset(self):
        desktop_id = "streamer.desktop"
        self.desktop_entry(desktop_id, ["Name=Streamer", "Exec=/usr/bin/true %U", "Categories=Audio;Music;",
                                        "MimeType=x-scheme-handler/spotify;"])
        original = (self.config / "mimeapps.list").read_bytes()
        listed = self.menu("list")
        self.assertEqual(listed.returncode, 0, listed.stderr)
        self.assertIn(desktop_id, [option["id"] for option in json.loads(listed.stdout)["music"]["options"]])
        selected = self.menu("set", "music", desktop_id)
        self.assertEqual(selected.returncode, 0, selected.stderr)
        self.assertEqual(json.loads(selected.stdout)["music"]["selected"], desktop_id)
        self.assertNotEqual(self.menu("set", "music", "../../bad.desktop").returncode, 0)
        reset = self.menu("set", "music", "")
        self.assertEqual(reset.returncode, 0, reset.stderr)
        self.assertEqual(json.loads(reset.stdout)["music"]["selected"], "music.desktop")
        self.assertEqual((self.config / "mimeapps.list").read_bytes(), original)

    def test_editor_menu_updates_text_files_and_the_shortcut(self):
        desktop_id = "test-editor.desktop"
        self.desktop_entry(desktop_id, ["Name=Selected Editor", f"Exec={self.bin / 'alternate'} %F",
                                        "Categories=TextEditor;", "MimeType=text/plain;"])
        result = self.menu("set", "editor", desktop_id)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout)["editor"]["selected"], desktop_id)
        self.assertIn(f"text/plain={desktop_id};", (self.config / "mimeapps.list").read_text())
        launch = self.invoke("editor")
        self.assertEqual(launch.returncode, 0, launch.stderr)
        self.wait_for_call("alternate")

    def test_terminal_menu_uses_the_xdg_terminal_list(self):
        if not shutil.which("xdg-terminal-exec"):
            self.skipTest("xdg-terminal-exec unavailable")
        self.env["PATH"] = "/usr/bin:/bin"
        desktop_id = "test-terminal.desktop"
        self.desktop_entry(desktop_id, ["Name=Test Terminal", "Exec=/usr/bin/true", "Categories=System;TerminalEmulator;",
                                        "X-TerminalArgExec=-e"])
        path = self.config / "xdg-terminals.list"
        path.write_text("# Keep this choice for another machine\nother.desktop\n")
        result = self.menu("set", "terminal", desktop_id)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout)["terminal"]["selected"], desktop_id)
        self.assertEqual(path.read_text(), desktop_id + "\n# Keep this choice for another machine\nother.desktop\n")

    def test_terminal_choice_rolls_back_if_the_resolver_rejects_it(self):
        desktop_id = "test-terminal.desktop"
        self.desktop_entry(desktop_id, ["Name=Test Terminal", "Exec=/usr/bin/true", "Categories=TerminalEmulator;"])
        path = self.config / "xdg-terminals.list"
        original = b"# Existing terminal list\nother.desktop\n"
        path.write_bytes(original)
        (self.bin / "xdg-terminal-exec").write_text("#!/bin/sh\nexit 1\n")
        result = self.menu("set", "terminal", desktop_id)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(path.read_bytes(), original)
        self.assertFalse((self.config / "myarchlinux/default-apps.json").exists())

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
