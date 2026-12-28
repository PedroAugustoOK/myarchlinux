"""Exercise theme application and Foot launch without a real compositor."""
import json
import importlib.util
import pty
import select
import signal
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest import mock


ROOT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar"
PALETTE = {"foreground": "#e9e1f1", "frame": "#1d1b25", "accent": "#cbb8f4", "border": "#51485f"}


class ThemeTest(unittest.TestCase):
    def test_btop_reload_targets_only_the_active_profile_with_a_handler(self):
        spec = importlib.util.spec_from_file_location("btop_theme_test", ROOT / "btop_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            config = root / "config/myarchlinux"
            matches = os.fsencode("\0".join(module.themed_command(config)) + "\0")
            other = os.fsencode("\0".join(module.themed_command(root / "other")) + "\0")
            caught = f"SigCgt:\t{1 << (signal.SIGUSR2 - 1):x}\n"
            for pid, command, handlers in (("123", matches, caught), ("124", other, caught),
                                           ("125", matches, "SigCgt:\t0\n")):
                process = root / pid
                process.mkdir()
                (process / "comm").write_bytes(b"btop\n")
                (process / "cmdline").write_bytes(command)
                (process / "status").write_text(handlers)
            with mock.patch.object(module.os, "pidfd_open", side_effect=lambda pid: pid), \
                    mock.patch.object(module.os, "close") as close, \
                    mock.patch.object(module.signal, "pidfd_send_signal") as send:
                module.reload_running(config, proc_root=root)
            send.assert_called_once_with(123, signal.SIGUSR2)
            self.assertCountEqual(close.call_args_list, [mock.call(pid) for pid in (123, 124, 125)])

    def test_shadow_follows_mode_and_persists_in_published_palette(self):
        spec = importlib.util.spec_from_file_location("shadow_theme_helper", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as directory:
            env = {"HOME": directory, "MYARCH_THEME_TEST_NO_RETINT": "1"}
            with mock.patch.dict(os.environ, env, clear=True), \
                    mock.patch.object(module.subprocess, "run",
                                      return_value=subprocess.CompletedProcess([], 0, "ok\n", "")) as run:
                for mode, expected in (("light", "false"), ("dark", "true")):
                    self.assertTrue(module.apply({**PALETTE, "mode": mode})["ok"])
                    self.assertIn("enabled = " + expected, run.call_args.args[0][2])
                    saved = json.loads((Path(directory) / ".config/myarchlinux/theme-colors.json").read_text())
                    self.assertEqual(saved["mode"], mode)

    def test_shadow_reload_uses_published_mode_and_accepts_old_palettes(self):
        script = ROOT.parent / "hyprland/defaults/theme.lua"
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / "myarchlinux"
            config.mkdir()
            probe = ('hl = {config = function(x) if x.decoration then '
                     'print(tostring(x.decoration.shadow.enabled)) end end}; dofile(arg[1])')
            env = {**os.environ, "XDG_CONFIG_HOME": directory}
            for payload, expected in (({"version": 1, "mode": "light", "colors": {}}, "false"),
                                      ({"version": 1, "mode": "dark", "colors": {}}, "true"),
                                      ({"version": 1, "colors": {}}, "")):
                (config / "theme-colors.json").write_text(json.dumps(payload))
                result = subprocess.run(["lua", "-e", probe, str(script)], env=env,
                                        capture_output=True, text=True, check=True)
                self.assertEqual(result.stdout.strip(), expected)

    def test_catalog_validates_and_generated_data_is_current(self):
        module_path = ROOT / "appearance/generate_theme_catalog.py"
        spec = importlib.util.spec_from_file_location("theme_catalog", module_path)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        source = (ROOT / "appearance/themes.json").read_text(encoding="utf-8")
        self.assertEqual(module.render(source), (ROOT / "appearance/ThemeCatalog.js").read_text())
        data = json.loads(source)
        self.assertEqual({entry["id"] for entry in data["themes"]},
                         {"lula-light", "lula-dark", "oraculo-light", "oraculo-dark", "veredas-light", "veredas-dark"})
        data["themes"][0]["colors"]["ansi"][3] = "not a color"
        with self.assertRaises(ValueError):
            module.render(json.dumps(data))

    def test_bundled_text_pairs_have_readable_contrast(self):
        def luminance(color):
            values = [int(color[index:index + 2], 16) / 255 for index in (1, 3, 5)]
            linear = [value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4
                      for value in values]
            return sum(value * weight for value, weight in zip(linear, (0.2126, 0.7152, 0.0722)))

        data = json.loads((ROOT / "appearance/themes.json").read_text())
        pairs = (("foreground", "frame"), ("muted", "frame"), ("foreground", "selected"),
                 ("foreground", "tile"), ("barText", "bar"), ("accent", "frame"),
                 ("error", "frame"), ("warning", "frame"))
        for theme in data["themes"]:
            for foreground, background in pairs:
                with self.subTest(theme=theme["id"], foreground=foreground, background=background):
                    values = sorted((luminance(theme["colors"][foreground]),
                                     luminance(theme["colors"][background])), reverse=True)
                    self.assertGreaterEqual((values[0] + 0.05) / (values[1] + 0.05), 4.5)

    def test_existing_foot_receives_terminal_colors(self):
        spec = importlib.util.spec_from_file_location("theme_helper", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        master, slave = pty.openpty()
        try:
            with tempfile.TemporaryDirectory() as directory:
                process = Path(directory) / "123"
                (process / "fdinfo").mkdir(parents=True)
                (process / "comm").write_text("foot\n")
                number = Path(os.ttyname(slave)).name
                (process / "fdinfo/4").write_text(f"tty-index:\t{number}\n")
                palette = {**PALETTE, "ansi": ["#123456"] * 16}
                module.retint_foot(palette, proc_root=Path(directory))
                self.assertTrue(select.select([master], [], [], 1)[0])
                sequence = os.read(master, 4096)
                self.assertIn(b"\x1b]10;#e9e1f1\x07", sequence)
                self.assertIn(b"\x1b]11;#1d1b25\x07", sequence)
                self.assertIn(b"\x1b]12;#cbb8f4\x07", sequence)
                self.assertIn(b"\x1b]17;#cbb8f4\x07", sequence)
                self.assertIn(b"\x1b]19;#1d1b25\x07", sequence)
                self.assertIn(b"\x1b]4;15;#123456\x07", sequence)
        finally:
            os.close(master)
            os.close(slave)

    def test_theme_and_terminal_use_selected_colors(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            fake = root / "bin"
            fake.mkdir()
            for program in ("hyprctl", "foot"):
                path = fake / program
                path.write_text("#!/bin/sh\nprintf '%s\\n' \"$@\" > \"$THEME_TEST_OUTPUT\"\n"
                                + ("echo ok\n" if program == "hyprctl" else ""))
                path.chmod(0o755)
            env = {**os.environ, "HOME": str(root), "XDG_CONFIG_HOME": str(root / "config"),
                   "XDG_CACHE_HOME": str(root / "cache"), "XDG_DATA_HOME": str(root / "data"),
                   "XDG_DATA_DIRS": str(root / "empty"),
                   "PATH": f"{fake}:/usr/bin:/bin", "THEME_TEST_OUTPUT": str(root / "output"),
                   "MYARCH_THEME_TEST_NO_RETINT": "1", "GSETTINGS_BACKEND": "memory"}
            env.pop("DBUS_SESSION_BUS_ADDRESS", None)
            result = subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(PALETTE)],
                                    env=env, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            saved = json.loads((root / "config/myarchlinux/terminal-colors.json").read_text())
            self.assertEqual(saved, PALETTE)
            foot_config = root / "config/foot/foot.ini"
            self.assertIn("include=", foot_config.read_text())
            self.assertIn("background=1d1b25", (root / "config/myarchlinux/foot-colors.ini").read_text())
            self.assertIn("[colors-light]", (root / "config/myarchlinux/foot-colors.ini").read_text())
            btop = root / "config/myarchlinux/btop"
            profile = btop / "btop.conf"
            self.assertIn('color_theme = "MyArch.theme"', profile.read_text())
            theme = btop / "themes/MyArch.theme"
            self.assertIn('theme[main_bg]="#1d1b25"', theme.read_text())
            self.assertIn('theme[hi_fg]="#cbb8f4"', theme.read_text())
            css = root / "cache/myarchlinux/nautilus/colors.css"
            self.assertIn("--window-bg-color: #1d1b25;", css.read_text())
            self.assertIn("--accent-bg-color: #cbb8f4;", css.read_text())
            chooser = root / "cache/myarchlinux/file-chooser/colors.css"
            self.assertIn("/* MyArch file chooser: dark */", chooser.read_text())
            self.assertIn(".myarch-file-chooser button.suggested-action", chooser.read_text())
            self.assertIn("background-color: #cbb8f4;", chooser.read_text())
            full = json.loads((root / "config/myarchlinux/theme-colors.json").read_text())
            self.assertEqual(full["version"], 1)
            self.assertEqual(full["colors"]["frame"], PALETTE["frame"])
            self.assertIn("rgb(cbb8f4)", (root / "output").read_text())
            subprocess.run([str(ROOT / "myarch-foot.py")], env=env, check=True)
            output = (root / "output").read_text()
            self.assertIn("colors-dark.background=1d1b25", output)
            self.assertIn("colors-dark.foreground=e9e1f1", output)
            self.assertIn("colors-light.background=1d1b25", output)
            foot_config.write_text("[main]\nfont=monospace\n")
            preferences = profile.read_text() + "update_ms = 1500\n"
            profile.write_text(preferences)
            subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(PALETTE)], env=env, check=True)
            self.assertEqual(foot_config.read_text(), "[main]\nfont=monospace\n")
            self.assertEqual(profile.read_text(), preferences)
            invalid = {**PALETTE, "accent": 'bad"); dangerous'}
            self.assertNotEqual(subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(invalid)],
                                                env=env, capture_output=True).returncode, 0)
            self.assertEqual(json.loads((root / "config/myarchlinux/terminal-colors.json").read_text()), PALETTE)
            self.assertIn("--accent-bg-color: #cbb8f4;", css.read_text())
            invalid_tile = {**PALETTE, "tile": "red; invalid-css"}
            self.assertNotEqual(subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(invalid_tile)],
                                                env=env, capture_output=True).returncode, 0)
            self.assertIn("--accent-bg-color: #cbb8f4;", css.read_text())

    def test_foot_generates_and_accepts_ansi_palette(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            fake = root / "bin"
            fake.mkdir()
            (fake / "hyprctl").write_text("#!/bin/sh\necho ok\n")
            (fake / "hyprctl").chmod(0o755)
            env = {"PATH": f"{fake}:/usr/bin:/bin", "HOME": str(root),
                   "XDG_CONFIG_HOME": str(root / "config"), "XDG_CACHE_HOME": str(root / "cache"),
                   "XDG_DATA_HOME": str(root / "data"), "XDG_DATA_DIRS": str(root / "empty"),
                   "MYARCH_THEME_TEST_NO_RETINT": "1"}
            palette = {**PALETTE, "ansi": ["#123456"] * 16}
            subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(palette)], env=env, check=True,
                           capture_output=True, text=True)
            colors = (root / "config/myarchlinux/foot-colors.ini").read_text()
            self.assertIn("regular0=123456", colors)
            self.assertIn("bright7=123456", colors)
            self.assertIn("selection-foreground=1d1b25", colors)
            override = {**palette, "footOverrides": {"background": "#abcdef", "regular1": "#123abc"}}
            subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(override)], env=env, check=True,
                           capture_output=True, text=True)
            colors = (root / "config/myarchlinux/foot-colors.ini").read_text()
            self.assertIn("background=abcdef", colors)
            self.assertIn("regular1=123abc", colors)
            saved = json.loads((root / "config/myarchlinux/terminal-colors.json").read_text())
            self.assertEqual(saved["footBackground"], "#abcdef")
            self.assertEqual(saved["frame"], PALETTE["frame"])
            (fake / "foot").write_text('#!/bin/sh\nprintf "%s\\n" "$@" > "$HOME/foot-args"\n')
            (fake / "foot").chmod(0o755)
            subprocess.run([str(ROOT / "myarch-foot.py")], env=env, check=True)
            args = (root / "foot-args").read_text()
            self.assertIn("colors-dark.background=abcdef", args)
            self.assertIn("colors-light.regular1=123abc", args)
            if Path("/usr/bin/foot").exists():
                result = subprocess.run(["/usr/bin/foot", "--check-config", "--config", str(root / "config/foot/foot.ini")],
                                        env=env, capture_output=True, text=True, timeout=5)
                self.assertEqual(result.returncode, 0, result.stderr)

    def test_icon_theme_selection_and_missing_fallback(self):
        spec = importlib.util.spec_from_file_location("theme_icons", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            old_env = dict(os.environ)
            try:
                os.environ["XDG_DATA_HOME"] = str(root)
                os.environ["XDG_DATA_DIRS"] = str(root / "empty")
                base = root / "icons/Colloid"
                (base / "places/scalable").mkdir(parents=True)
                (base / "index.theme").touch()
                (base / "places/scalable/folder.svg").touch()
                palette = {**PALETTE, "iconTheme": "MyArch-Colloid-Purple-Catppuccin"}
                self.assertEqual(module.available_icon_theme(palette), "Colloid")
                variant = root / "icons/MyArch-Colloid-Purple-Catppuccin"
                (variant / "places/scalable").mkdir(parents=True)
                (variant / "index.theme").touch()
                (variant / "places/scalable/folder.svg").touch()
                self.assertEqual(module.available_icon_theme(palette), "Colloid")
                with self.assertRaises(ValueError):
                    module.available_icon_theme({**palette, "iconTheme": "../../untrusted"})
                with mock.patch.dict(os.environ, {"DBUS_SESSION_BUS_ADDRESS": ""}):
                    with self.assertRaises(ValueError):
                        module.apply({**PALETTE, "iconTheme": "../../untrusted"})
                (base / "index.theme").unlink()
                self.assertIsNone(module.available_icon_theme(palette))
                (variant / "index.theme").unlink()
                self.assertIsNone(module.available_icon_theme(palette))
            finally:
                os.environ.clear()
                os.environ.update(old_env)

    def test_failed_application_restores_previous_outputs(self):
        spec = importlib.util.spec_from_file_location("theme_recovery", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        for failing in ("Nautilus", "File chooser", "Palette", "Neovim", "Foot", "btop", "Hyprland"):
            with self.subTest(failing=failing), tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                config = root / "config"
                cache = root / "cache"
                paths = {
                    "Nautilus": cache / "myarchlinux/nautilus/colors.css",
                    "File chooser": cache / "myarchlinux/file-chooser/colors.css",
                    "Palette": config / "myarchlinux/theme-colors.json",
                    "Neovim": config / "myarchlinux/terminal-colors.json",
                    "Foot": config / "myarchlinux/foot-colors.ini",
                    "btop": config / "myarchlinux/btop/themes/MyArch.theme",
                }
                for name, path in paths.items():
                    path.parent.mkdir(parents=True, exist_ok=True)
                    path.write_text("previous " + name)
                foot_config = config / "foot/foot.ini"
                foot_config.parent.mkdir(parents=True)
                foot_config.write_text("personal configuration")
                env = {"HOME": str(root), "XDG_CONFIG_HOME": str(config), "XDG_CACHE_HOME": str(cache),
                       "XDG_DATA_HOME": str(root / "data"), "XDG_DATA_DIRS": str(root / "empty"),
                       "MYARCH_THEME_TEST_NO_RETINT": "1"}
                real_write = module.atomic_write
                failed = False

                def write(path, content, mode=None):
                    nonlocal failed
                    if failing in paths and path == paths[failing] and not failed:
                        failed = True
                        raise OSError("injected write failure")
                    return real_write(path, content, mode)

                hypr = subprocess.CompletedProcess([], 1 if failing == "Hyprland" else 0,
                                                   "" if failing == "Hyprland" else "ok\n", "rejected")
                with mock.patch.dict(os.environ, env, clear=True), mock.patch.object(module, "atomic_write", write), \
                        mock.patch.object(module.subprocess, "run", return_value=hypr):
                    result = module.apply(PALETTE)
                self.assertFalse(result["ok"])
                self.assertEqual(result["stage"], failing)
                self.assertEqual(result["rollback_errors"], [])
                for name, path in paths.items():
                    self.assertEqual(path.read_text(), "previous " + name)
                self.assertEqual(foot_config.read_text(), "personal configuration")
                self.assertFalse((config / "myarchlinux/btop/btop.conf").exists())

    def test_failed_hyprland_removes_only_generated_new_files(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            fake = root / "bin"
            fake.mkdir()
            hyprctl = fake / "hyprctl"
            hyprctl.write_text("#!/bin/sh\nexit 1\n")
            hyprctl.chmod(0o755)
            env = {"PATH": f"{fake}:/usr/bin:/bin", "HOME": str(root),
                   "XDG_CONFIG_HOME": str(root / "config"), "XDG_CACHE_HOME": str(root / "cache"),
                   "XDG_DATA_HOME": str(root / "data"), "XDG_DATA_DIRS": str(root / "empty"),
                   "MYARCH_THEME_TEST_NO_RETINT": "1"}
            result = subprocess.run([str(ROOT / "apply_theme.py"), json.dumps(PALETTE)],
                                    env=env, capture_output=True, text=True, timeout=10)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(json.loads(result.stdout)["stage"], "Hyprland")
            for path in ("config/myarchlinux/theme-colors.json", "config/myarchlinux/terminal-colors.json", "config/myarchlinux/foot-colors.ini",
                         "config/foot/foot.ini", "cache/myarchlinux/nautilus/colors.css"):
                self.assertFalse((root / path).exists(), path)

    def test_failed_desktop_setting_restores_previous_setting(self):
        spec = importlib.util.spec_from_file_location("theme_desktop_recovery", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        state = {"color-scheme": "default", "icon-theme": "OldIcons"}
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            env = {"HOME": str(root), "XDG_CONFIG_HOME": str(root / "config"),
                   "XDG_CACHE_HOME": str(root / "cache"), "DBUS_SESSION_BUS_ADDRESS": "unix:path=/private",
                   "MYARCH_THEME_TEST_NO_RETINT": "1"}

            def fake_setting(command, key, value=None):
                if command == "get":
                    return state[key]
                if key == "icon-theme" and value == "Colloid":
                    raise RuntimeError("injected icon setting failure")
                state[key] = value

            with mock.patch.dict(os.environ, env, clear=True), \
                    mock.patch.object(module, "available_icon_theme", return_value="Colloid"), \
                    mock.patch.object(module, "setting", side_effect=fake_setting):
                result = module.apply(PALETTE)
            self.assertFalse(result["ok"])
            self.assertEqual(result["stage"], "Desktop")
            self.assertEqual(result["rollback_errors"], [])
            self.assertEqual(state, {"color-scheme": "default", "icon-theme": "OldIcons"})

    def test_light_theme_sets_desktop_preference(self):
        spec = importlib.util.spec_from_file_location("theme_light", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as directory:
            env = {"HOME": directory, "XDG_CONFIG_HOME": directory + "/config",
                   "XDG_CACHE_HOME": directory + "/cache", "DBUS_SESSION_BUS_ADDRESS": "private",
                   "MYARCH_THEME_TEST_NO_RETINT": "1"}
            state = {"color-scheme": "default"}
            def fake_setting(command, key, value=None):
                if command == "get": return state[key]
                state[key] = value
            with mock.patch.dict(os.environ, env, clear=True), \
                    mock.patch.object(module, "available_icon_theme", return_value=None), \
                    mock.patch.object(module, "setting", side_effect=fake_setting), \
                    mock.patch.object(module.subprocess, "run", return_value=subprocess.CompletedProcess([], 0, "ok", "")):
                result = module.apply({**PALETTE, "mode": "light"})
            self.assertTrue(result["ok"])
            self.assertEqual(state["color-scheme"], "prefer-light")
            self.assertIn("[colors-light]", (Path(directory) / "config/myarchlinux/foot-colors.ini").read_text())

    def test_symbolic_link_output_is_preserved(self):
        spec = importlib.util.spec_from_file_location("theme_link_recovery", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            target = root / "personal"
            target.write_text("personal data")
            linked = root / "config/myarchlinux/theme-colors.json"
            linked.parent.mkdir(parents=True)
            linked.symlink_to(target)
            env = {"HOME": str(root), "XDG_CONFIG_HOME": str(root / "config"),
                   "XDG_CACHE_HOME": str(root / "cache"), "XDG_DATA_HOME": str(root / "data"),
                   "XDG_DATA_DIRS": str(root / "empty"), "MYARCH_THEME_TEST_NO_RETINT": "1"}
            with mock.patch.dict(os.environ, env, clear=True):
                result = module.apply(PALETTE)
            self.assertFalse(result["ok"])
            self.assertEqual(result["stage"], "Palette")
            self.assertTrue(linked.is_symlink())
            self.assertEqual(target.read_text(), "personal data")

    def test_opted_in_greeter_palette_is_minimal_and_rolled_back(self):
        spec = importlib.util.spec_from_file_location("theme_greeter", ROOT / "apply_theme.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            config = root / "config/myarchlinux"
            config.mkdir(parents=True)
            (config / "theme-integrations.json").write_text('{"greeter": true}')
            shared = root / "shared"
            shared.mkdir()
            target = shared / "theme.json"
            env = {"HOME": str(root), "XDG_CONFIG_HOME": str(root / "config"),
                   "XDG_CACHE_HOME": str(root / "cache"), "XDG_DATA_HOME": str(root / "data"),
                   "XDG_DATA_DIRS": str(root / "empty"), "MYARCH_THEME_TEST_NO_RETINT": "1"}
            accepted = subprocess.CompletedProcess([], 0, "ok\n", "")
            rejected = subprocess.CompletedProcess([], 1, "", "rejected")
            with mock.patch.dict(os.environ, env, clear=True), mock.patch.object(module, "GREETER_PALETTE", target), \
                    mock.patch.object(module.subprocess, "run", return_value=accepted):
                result = module.apply(PALETTE)
            self.assertTrue(result["ok"])
            public = json.loads(target.read_text())
            self.assertEqual(public, {"version": 1, "colors": {k: PALETTE[k] for k in ("frame", "foreground", "accent")}})
            self.assertEqual(target.stat().st_mode & 0o777, 0o640)
            before = target.read_bytes()
            with mock.patch.dict(os.environ, env, clear=True), mock.patch.object(module, "GREETER_PALETTE", target), \
                    mock.patch.object(module.subprocess, "run", return_value=rejected):
                result = module.apply({**PALETTE, "accent": "#123456"})
            self.assertFalse(result["ok"])
            self.assertEqual(target.read_bytes(), before)

    def test_separate_theme_processes_are_serialized(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            fake = root / "bin"
            fake.mkdir()
            hyprctl = fake / "hyprctl"
            hyprctl.write_text('#!/bin/sh\nprintf "start\\n" >> "$THEME_LOCK_LOG"\n'
                               'sleep 0.15\nprintf "end\\n" >> "$THEME_LOCK_LOG"\necho ok\n')
            hyprctl.chmod(0o755)
            env = {"PATH": f"{fake}:/usr/bin:/bin", "HOME": str(root),
                   "XDG_CONFIG_HOME": str(root / "config"), "XDG_CACHE_HOME": str(root / "cache"),
                   "XDG_DATA_HOME": str(root / "data"), "XDG_DATA_DIRS": str(root / "empty"),
                   "THEME_LOCK_LOG": str(root / "calls"), "MYARCH_THEME_TEST_NO_RETINT": "1"}
            variants = [PALETTE, {**PALETTE, "accent": "#89d7b5"}]
            processes = [subprocess.Popen([str(ROOT / "apply_theme.py"), json.dumps(palette)], env=env,
                                          stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
                         for palette in variants]
            for process in processes:
                _, error = process.communicate(timeout=10)
                self.assertEqual(process.returncode, 0, error)
            self.assertEqual((root / "calls").read_text().splitlines(), ["start", "end", "start", "end"])
            saved = json.loads((root / "config/myarchlinux/terminal-colors.json").read_text())
            self.assertIn(saved, variants)
            css = (root / "cache/myarchlinux/nautilus/colors.css").read_text()
            self.assertIn("--accent-bg-color: " + saved["accent"], css)


if __name__ == "__main__":
    unittest.main()
