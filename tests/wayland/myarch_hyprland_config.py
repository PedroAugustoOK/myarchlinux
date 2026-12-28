"""Validate the layered MyArch configuration in a private nested compositor."""
import argparse
import ctypes
import configparser
from contextlib import ExitStack
import io
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tarfile
import tempfile
import time

import gi

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf

from hyprland_layers_probe import stop, wait_for


SOURCE = Path(__file__).resolve().parents[2] / "experiments/visual/hyprland"
VISUAL_SOURCE = SOURCE.parent
MEDIA_LEVEL_KEYS = {"XF86AUDIORAISEVOLUME", "XF86AUDIOLOWERVOLUME", "XF86AUDIOMUTE",
                     "XF86MONBRIGHTNESSUP", "XF86MONBRIGHTNESSDOWN"}


def run(labwc_root, render_node):
    labwc = labwc_root / "usr/bin/labwc"
    if not labwc.is_file() or not render_node.is_char_device():
        raise ValueError("Provide an extracted Labwc tree and a DRM render node")
    with tempfile.TemporaryDirectory(prefix="hc-", dir="/tmp") as temporary, ExitStack() as cleanup:
        base = Path(temporary)
        for name in ("runtime", "home", "config", "cache", "state"):
            (base / name).mkdir(mode=0o700)
        (base / "bin").mkdir()
        hyprctl = base / "bin/hyprctl"
        hyprctl.write_text('#!/bin/sh\n'
                           'if [ "$1" = eval ] && [ -f "$HOME/fail-theme" ]; then\n'
                           '  echo "injected theme failure" >&2; exit 1\n'
                           'fi\n'
                           'if [ "$1" = eval ] && [ -f "$HOME/slow-theme" ]; then sleep 0.2; fi\n'
                           'exec /usr/bin/hyprctl "$@"\n')
        hyprctl.chmod(0o755)
        visual = base / "visual"
        shutil.copytree(SOURCE, visual / "hyprland")
        shutil.copytree(VISUAL_SOURCE / "straight-bar", visual / "straight-bar")
        shutil.copytree(VISUAL_SOURCE / "preview/wallpapers", visual / "preview/wallpapers")
        test_bar = visual / "straight-bar/TopBar.qml"
        test_bar.write_text(test_bar.read_text().replace(
            '    id: bar\n', '    id: bar\n    readonly property alias testWorkspaces: workspaces\n', 1))
        # Test-only IPC exposes synthetic panel state; it never enters the deployed shell.
        test_shell = visual / "straight-bar/shell.qml"
        qml = test_shell.read_text()
        qml = qml.replace('            id: barWindow\n',
                          '            id: barWindow\n            property int testShortcutSamples: 0\n'
                          '            readonly property alias testShortcutProcess: shortcutProcess\n            readonly property alias testBar: bar\n', 1)
        qml = qml.replace('''                onExited: (code, status) => {
                    if (!shortcuts.visible)''', '''                onExited: (code, status) => {
                    barWindow.testShortcutSamples++
                    if (!shortcuts.visible)''', 1)
        qml = qml.replace('''    Variants {
        id: outputs''', '''    IpcHandler {
        target: "shortcutTest"
        function pickerState(name: string): string {
            const surface = shell.currentBar.panels[name]
            const picker = surface.panel
            return JSON.stringify({visible: surface.visible, opened: picker.opened,
                count: picker.choices.length, index: picker.choices.findIndex(entry => entry.key === picker.choice?.key),
                width: picker.width, height: picker.height, widthBudget: surface.widthBudget})
        }
        function clipboardState(): string {
            const panel = shell.currentBar.panels.clipboard.panel
            return JSON.stringify({visible: shell.currentBar.panels.clipboard.visible,
                                   selected: panel.selectedEntry?.id ?? "", count: panel.entries.length, feedback: panel.feedback})
        }
        function clipboardPaste(): void { shell.currentBar.panels.clipboard.panel.copySelection(true) }
        function design(): string { return JSON.stringify({radius: DesktopTheme.windowRadius, border: DesktopTheme.windowBorder,
                barRadius: shell.currentBar.testBar.radius, barBorder: shell.currentBar.testBar.strokeWidth,
                panelRadius: shell.currentBar.panels.shortcuts.panel.background.radius,
                panelBorder: shell.currentBar.panels.shortcuts.panel.background.border.width}) }
        function barColors(): string {
            const bar = shell.currentBar.testBar
            return JSON.stringify({background: String(bar.color), foreground: String(bar.foreground),
                active: String(bar.activeColor), muted: String(bar.emptyColor),
                indicator: String(bar.indicatorColor), selected: DesktopTheme.colors.selected})
        }
        function workspaceState(): string {
            const bar = shell.currentBar.testBar
            const list = bar.testWorkspaces
            const marker = list.selectionMarker
            const activeLine = marker?.children.find(item => item.objectName === "workspaceActiveLine")
            const cells = Array.from(bar.visibleWorkspaces).map((id, index) => {
                const cell = list.itemAtIndex(index)
                const line = cell?.children.find(item => item.objectName === "workspaceOccupiedLine")
                return {id, x: cell?.x, visible: line?.visible ?? false,
                    height: line?.height, width: line?.width}
            })
            return JSON.stringify({active: bar.activeWorkspace, occupied: Array.from(bar.occupiedWorkspaces),
                markerX: marker?.x, activeLine: {visible: activeLine?.visible ?? false,
                    height: activeLine?.height, width: activeLine?.width}, cells})
        }
        function state(): string {
            const bar = shell.currentBar
            const surface = bar.panels.shortcuts
            return JSON.stringify({visible: surface.visible, entries: surface.panel.entries,
                error: surface.panel.liveError, running: bar.testShortcutProcess.running,
                samples: bar.testShortcutSamples})
        }
    }

    Variants {
        id: outputs''', 1)
        test_shell.write_text(qml)
        stub = visual / "straight-bar/run_live.py"
        stub.write_text('#!/bin/sh\nprintf "start\\n" >> "$HOME/starts"\n')
        stub.chmod(0o755)
        theme_dir = base / "config/myarchlinux"
        theme_dir.mkdir()
        theme_file = theme_dir / "terminal-colors.json"
        theme_file.write_text(json.dumps({"accent": "#cbb8f4", "border": "#51485f"}))
        lavender_wallpaper = (visual / "preview/wallpapers/synthetic-1.png").as_uri()
        aurora_wallpaper = (visual / "preview/wallpapers/synthetic-2.png").as_uri()
        desktop_settings = theme_dir / "desktop.ini"
        desktop_settings.write_text(f"[General]\ntheme=aurora\nwallpaper={lavender_wallpaper}\n"
                                    f"[wallpapers]\noraculo-light={aurora_wallpaper}\n")
        catalog = json.loads((visual / "straight-bar/appearance/themes.json").read_text())
        custom = json.loads(json.dumps(catalog["themes"][0]))
        custom.update(id="private-test", name="Private test")
        custom["colors"]["accent"] = "#b0d0e0"
        (theme_dir / "themes.json").write_text(json.dumps({"version": 1, "themes": [custom]}))
        directory_theme = theme_dir / "themes/omarchy_test"
        directory_theme.mkdir(parents=True)
        (directory_theme / "colors.toml").write_text(
            'background = "#182030"\nforeground = "#e1e2e3"\naccent = "#a1b2c3"\n'
            'hyprland_active_border = "rgba(112233ff) rgba(445566ff) 45deg"\n')
        (directory_theme / "foot.ini").write_text('[colors-dark]\nforeground=112233\nbackground=abcdef\nregular1=334455\n')
        (directory_theme / "shell.bar.toml").write_text('background="#112244"\n')
        (directory_theme / "backgrounds").mkdir()
        directory_wallpaper = directory_theme / "backgrounds/one.png"
        shutil.copy2(visual / "preview/wallpapers/synthetic-1.png", directory_wallpaper)
        env = {
            "PATH": f"{base / 'bin'}:/usr/bin:/bin", "LANG": "C.UTF-8", "HOME": str(base / "home"),
            "XDG_RUNTIME_DIR": str(base / "runtime"), "XDG_CONFIG_HOME": str(base / "config"),
            "XDG_CACHE_HOME": str(base / "cache"), "XDG_STATE_HOME": str(base / "state"),
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={base}/no-session-bus",
            "DBUS_SYSTEM_BUS_ADDRESS": f"unix:path={base}/no-system-bus",
            "HYPRLAND_NO_SD_VARS": "1", "HYPRLAND_NO_RT": "1", "GSETTINGS_BACKEND": "memory",
            "MYARCH_POWER": "disabled", "MYARCH_LAUNCHER": "session", "MYARCH_MONITORS": "hyprland",
            "MYARCH_NOTIFICATIONS": "disabled", "MYARCH_THEME_TEST_NO_RETINT": "1",
            "QT_QUICK_BACKEND": "software",
        }

        def start(args, name, process_env):
            with (base / f"{name}.log").open("wb") as output:
                process = subprocess.Popen(args, env=process_env, stdout=output, stderr=subprocess.STDOUT)
            cleanup.callback(stop, process)
            return process

        start([str(labwc)], "labwc", {**env, "LD_LIBRARY_PATH": str(labwc_root / "usr/lib"),
              "WLR_BACKENDS": "headless", "WLR_HEADLESS_OUTPUTS": "1", "WLR_RENDERER": "gles2",
              "WLR_RENDER_DRM_DEVICE": str(render_node)})
        parent = wait_for("private parent socket", lambda: next(
            (p for p in (base / "runtime").glob("wayland-*") if p.is_socket()), None))
        config = visual / "hyprland/hyprland.lua"
        start(["Hyprland", "-c", str(config)], "hyprland", {**env, "WAYLAND_DISPLAY": parent.name})
        child = wait_for("private nested socket", lambda: next(
            (p for p in (base / "runtime").glob("wayland-*") if p != parent and p.is_socket()), None))
        signature = wait_for("private Hyprland IPC", lambda: next(
            (p.parent.name for p in (base / "runtime").glob("hypr/*/.socket.sock") if p.is_socket()), None))
        env.update(WAYLAND_DISPLAY=child.name, HYPRLAND_INSTANCE_SIGNATURE=signature)

        def command(*args):
            return subprocess.check_output(args, env=env, text=True, timeout=5).strip()

        def option(name):
            return json.loads(command("hyprctl", "-j", "getoption", name))

        def matching(key, modifiers):
            return [entry for entry in json.loads(command("hyprctl", "-j", "binds"))
                    if entry.get("key", "").upper() == key and entry.get("modmask") == modifiers]

        starts = base / "home/starts"
        try:
            wait_for("MyArch startup", lambda: starts.exists() and starts.read_text().splitlines() == ["start"])
            shell = visual / "straight-bar/shell.qml"
            shell_process = start(["quickshell", "-n", "-p", str(shell)], "shell", env)

            def layer_entries():
                outputs = json.loads(command("hyprctl", "-j", "layers"))
                return [entry for output in outputs.values()
                        for layer in output["levels"].values() for entry in layer]

            def namespaces():
                return {entry.get("namespace") for entry in layer_entries()}

            def backdrop_addresses():
                return {entry["address"] for entry in layer_entries()
                        if entry["namespace"] == "myarch-panel-dismiss"}

            wait_for("Quickshell bar", lambda: "myarch-straight-bar" in namespaces())
            animations, _ = json.loads(command("hyprctl", "-j", "animations"))
            by_name = {entry["name"]: entry for entry in animations}
            for name in ("workspaces", "workspacesIn", "workspacesOut"):
                assert by_name[name]["style"] == "slidefade 6%", by_name[name]
            for name in ("layersIn", "layersOut"):
                assert by_name[name]["style"] == "fade", by_name[name]
            for name, speed in {"layers": 0.9, "layersIn": 0.9, "layersOut": 0.8,
                                "fadeLayersIn": 0.9, "fadeLayersOut": 0.8}.items():
                assert abs(by_name[name]["speed"] - speed) < 0.001, by_name[name]
            assert abs(by_name["windowsIn"]["speed"] - 1.8) < 0.001
            assert abs(by_name["workspacesIn"]["speed"] - 1.8) < 0.001

            def cancel_capture(mode, child_name):
                process = subprocess.Popen(["/usr/bin/python3", str(visual / "straight-bar/capture_action.py"), mode],
                                           env=env, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL,
                                           stderr=subprocess.DEVNULL)
                cleanup.callback(stop, process)
                def child_pid():
                    children = Path(f"/proc/{process.pid}/task/{process.pid}/children")
                    if not children.exists():
                        return None
                    for pid in children.read_text().split():
                        comm = Path(f"/proc/{pid}/comm")
                        if comm.exists() and comm.read_text().strip() == child_name:
                            return int(pid)
                    return None
                pid = wait_for("private capture selector", child_pid)
                def selector_layer():
                    data = json.loads(command("hyprctl", "-j", "layers"))
                    return any(item.get("pid") == pid for output in data.values()
                               for level in output["levels"].values() for item in level)
                wait_for("selector mapped with open parent stdin", selector_layer)
                os.kill(pid, signal.SIGTERM)
                process.wait(timeout=5)
                assert process.returncode == 0
            cancel_capture("text", "slurp")
            cancel_capture("text", "slurp")
            print("Private text selector maps with an open parent stdin, cancels twice and releases the lock")
            wait_for("initial theme", lambda: "5fa8d3" in
                     command("hyprctl", "getoption", "general:col:active_border"))
            ipc = ("quickshell", "ipc", "-p", str(shell), "call")
            wait_for("Quickshell IPC", lambda: command("quickshell", "ipc", "-p", str(shell), "show"))
            def workspace_state():
                return json.loads(command(*ipc, "shortcutTest", "workspaceState"))

            assert command("hyprctl", "dispatch", 'hl.dsp.focus({ workspace = "1" })') == "ok"
            foot_workspace = start(["foot", "-a", "myarch-workspace-probe", "/usr/bin/sleep", "60"],
                                   "workspace-probe", env)
            wait_for("private workspace window", lambda: any(
                item.get("class") == "myarch-workspace-probe" and item.get("workspace", {}).get("id") == 1
                for item in json.loads(command("hyprctl", "-j", "clients"))))
            wait_for("occupied selected workspace", lambda: (s := workspace_state())["active"] == 1
                     and 1 in s["occupied"] and s["activeLine"]["visible"] and s["activeLine"]["height"] == 3)
            assert command("hyprctl", "dispatch", 'hl.dsp.focus({ workspace = "2" })') == "ok"
            def empty_selected_with_occupied_neighbor():
                state = workspace_state()
                cells = {cell["id"]: cell for cell in state["cells"]}
                if (state["active"] == 2 and 1 in state["occupied"] and 2 not in state["occupied"]
                        and state["activeLine"]["visible"] and state["activeLine"]["height"] == 3
                        and cells.get(1, {}).get("visible") and cells[1]["height"] == 2
                        and state.get("markerX") is not None and cells.get(2, {}).get("x") is not None
                        and abs(state["markerX"] - cells[2]["x"]) < 0.5):
                    return state
                return None
            wait_for("empty selected workspace and occupied neighbor", empty_selected_with_occupied_neighbor)
            capture_dir = os.environ.get("MYARCH_WORKSPACE_CAPTURE_DIR")
            if capture_dir:
                output = next(entry for entry in layer_entries() if entry.get("namespace") == "myarch-straight-bar")
                region = f'{output["x"]},{output["y"]} {output["w"]}x{output["h"]}'
                subprocess.run(["grim", "-g", region, str(Path(capture_dir) / "workspace-bar.png")],
                               env=env, check=True, timeout=5)
            stop(foot_workspace)
            wait_for("workspace probe closed", lambda: not any(
                item.get("class") == "myarch-workspace-probe" for item in json.loads(command("hyprctl", "-j", "clients"))))
            assert command("hyprctl", "dispatch", 'hl.dsp.focus({ workspace = "1" })') == "ok"
            print("Selected empty workspace and occupied neighbor underlines passed in private Hyprland")
            def shortcut_state():
                return json.loads(command(*ipc, "shortcutTest", "state"))

            expected_bind_count = len(json.loads(command("hyprctl", "-j", "binds")))
            assert command(*ipc, "panel", "toggle", "shortcuts") == "true"
            initial = wait_for("live shortcut snapshot", lambda: state if
                               (state := shortcut_state())["visible"] and len(state["entries"]) == expected_bind_count else None)
            assert not initial["error"]
            assert any(entry["description"] == "Abrir terminal" for entry in initial["entries"])
            assert any(entry["keys"] == "SUPER + ESC" and entry["description"] == "Abrir menu do sistema"
                       for entry in initial["entries"])
            user = base / "config/hypr/bindings.lua"
            user.parent.mkdir(exist_ok=True)
            user.write_text('hl.unbind("SUPER + W")\n'
                            'hl.bind("SUPER + W", hl.dsp.exec_cmd("true"), { description = "Alterado" })\n'
                            'hl.bind("SUPER + U", hl.dsp.exec_cmd("echo SECRET_FAKE_COMMAND"))\n')
            assert command("hyprctl", "reload") == "ok"
            wait_for("live shortcut update", lambda: any(entry["description"] == "Alterado"
                     for entry in shortcut_state()["entries"]))
            changed = shortcut_state()["entries"]
            assert any(entry["keys"] == "SUPER + U" and entry["description"] == "Atalho sem descrição"
                       for entry in changed)
            assert "SECRET_FAKE_COMMAND" not in json.dumps(changed)
            assert command(*ipc, "panel", "toggle", "shortcuts") == "true"
            closed = wait_for("shortcut panel closed", lambda: state if
                              not (state := shortcut_state())["visible"] and not state["running"] else None)
            time.sleep(3.4)
            assert shortcut_state()["samples"] == closed["samples"]
            assert command(*ipc, "panel", "toggle", "shortcuts") == "true"
            wait_for("shortcut panel reopened", lambda: state if
                     (state := shortcut_state())["visible"] and len(state["entries"]) == expected_bind_count + 1 else None)
            assert command(*ipc, "panel", "toggle", "shortcuts") == "true"
            user.unlink()
            assert command("hyprctl", "reload") == "ok"
            wait_for("user shortcut removed", lambda: len(matching("W", 64)) == 1
                     and matching("W", 64)[0].get("description") != "Alterado")
            print("Shortcuts update while visible and stop after closing")
            def theme_status():
                return json.loads(command(*ipc, "theme", "status"))

            def saved_desktop():
                parser = configparser.ConfigParser(interpolation=None)
                parser.read(desktop_settings)
                return parser

            wait_for("initial theme application", lambda: theme_status()["applying"] == ""
                     and theme_status()["adapters"].get("Hyprland") == "applied")
            wait_for("legacy theme migrated", lambda: saved_desktop()["General"].get("theme") == "oraculo-dark")
            assert command(*ipc, "theme", "apply", "omarchy_test") == "false"
            assert command(*ipc, "theme", "apply", "private-test") == "false"
            assert command(*ipc, "theme", "apply", "oraculo-light") == "true"
            wait_for("light theme switch", lambda: theme_status()["current"] == "oraculo-light"
                     and theme_status()["applying"] == "")
            wait_for("per-variant wallpaper", lambda: saved_desktop()["General"].get("wallpaper") == aurora_wallpaper)
            before = theme_file.read_bytes()
            (base / "home/fail-theme").touch()
            assert command(*ipc, "theme", "apply", "lula-dark") == "true"
            wait_for("theme failure", lambda: theme_status()["applying"] == "" and theme_status()["error"])
            assert theme_status()["current"] == "oraculo-light"
            assert theme_status()["adapters"].get("Hyprland") == "failed"
            assert theme_file.read_bytes() == before
            assert saved_desktop()["General"]["theme"] == "oraculo-light"
            assert saved_desktop()["General"]["wallpaper"] == aurora_wallpaper
            (base / "home/fail-theme").unlink()
            assert command(*ipc, "theme", "apply", "lula-dark") == "true"
            wait_for("theme retry", lambda: theme_status()["current"] == "lula-dark"
                     and theme_status()["applying"] == "" and not theme_status()["error"])
            assert command(*ipc, "theme", "apply", "oraculo-light") == "true"
            wait_for("light theme restored", lambda: theme_status()["current"] == "oraculo-light"
                     and theme_status()["applying"] == "")
            wait_for("light wallpaper restored", lambda: saved_desktop()["General"].get("wallpaper") == aurora_wallpaper)
            stop(shell_process)
            shell_process = start(["quickshell", "-n", "-p", str(shell)], "shell-restarted-pair", env)
            wait_for("light theme restored after restart", lambda: theme_status()["current"] == "oraculo-light"
                     and theme_status()["applying"] == "" and theme_status()["adapters"].get("Hyprland") == "applied")
            (base / "home/slow-theme").touch()
            for name in ("veredas-light", "lula-light", "oraculo-dark"):
                assert command(*ipc, "theme", "apply", name) == "true"
            wait_for("coalesced theme requests", lambda: theme_status()["current"] == "oraculo-dark"
                     and theme_status()["applying"] == "" and not theme_status()["error"])
            (base / "home/slow-theme").unlink()
            for entry in catalog["themes"]:
                assert command(*ipc, "theme", "apply", entry["id"]) == "true"
                wait_for("render theme " + entry["id"], lambda: theme_status()["current"] == entry["id"]
                         and theme_status()["applying"] == "")
                time.sleep(0.15)
                bar_colors = json.loads(command(*ipc, "shortcutTest", "barColors"))
                assert bar_colors["background"].lower() == entry["colors"]["bar"].lower(), entry["id"]
                def luminance(color):
                    values = [int(color[index:index + 2], 16) / 255 for index in (1, 3, 5)]
                    linear = [v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in values]
                    return sum(v * w for v, w in zip(linear, (.2126, .7152, .0722)))
                def contrast(first, second):
                    high, low = sorted((luminance(first), luminance(second)), reverse=True)
                    return (high + .05) / (low + .05)
                for role in ("foreground", "active", "muted", "indicator"):
                    assert contrast(bar_colors[role], bar_colors["background"]) >= 4.49, (entry["id"], role, bar_colors)
                assert contrast(bar_colors["active"], bar_colors["selected"]) >= 4.49, (entry["id"], bar_colors)
                screenshot = base / "theme-check.png"
                subprocess.run(["grim", str(screenshot)], env=env, check=True, timeout=5,
                               stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
                pixbuf = GdkPixbuf.Pixbuf.new_from_file(str(screenshot))
                pixels, stride, channels = pixbuf.get_pixels(), pixbuf.get_rowstride(), pixbuf.get_n_channels()
                target = bytes.fromhex(entry["colors"]["bar"][1:])
                matches = sum(pixels[y * stride + x * channels:y * stride + x * channels + 3] == target
                              for y in range(min(44, pixbuf.get_height())) for x in range(pixbuf.get_width()))
                assert matches > 500, (entry["id"], matches)
            assert command(*ipc, "theme", "apply", "oraculo-dark") == "true"
            wait_for("default theme restored after screenshots", lambda: theme_status()["current"] == "oraculo-dark"
                     and theme_status()["applying"] == "")
            print("Six paired themes, migration, per-variant wallpaper, rollback and restart passed")

            assert command(*ipc, "theme", "apply", "lula-light") == "true"
            wait_for("picker theme", lambda: theme_status()["current"] == "lula-light"
                     and theme_status()["applying"] == "")

            def picker_state(name):
                return json.loads(command(*ipc, "shortcutTest", "pickerState", name))

            # Keep a virtual keyboard present before a layer surface takes focus.
            seat_keyboard = start(["wtype", "-s", "60000", "-k", "F24", "-k", "F24"], "seat-keyboard", env)
            time.sleep(0.3)
            assert command(*ipc, "panel", "toggle", "themes") == "true"
            wait_for("theme picker", lambda: picker_state("themes")["opened"] and picker_state("themes")["count"] == 3)
            theme_size = picker_state("themes")
            assert theme_size["index"] == 0, theme_size
            time.sleep(0.5)  # Let the compositor hand keyboard focus to the layer surface.
            command("wtype", "-k", "Right")
            wait_for("theme right arrow", lambda: picker_state("themes")["index"] == 1)
            command("wtype", "-k", "Down")
            wait_for("theme second down arrow", lambda: picker_state("themes")["index"] == 2)
            command("wtype", "-k", "Up")
            wait_for("theme up arrow", lambda: picker_state("themes")["index"] == 1)
            command("wtype", "-k", "Up")
            wait_for("theme second up arrow", lambda: picker_state("themes")["index"] == 0)
            command("wtype", "-k", "Right")
            wait_for("theme right arrow again", lambda: picker_state("themes")["index"] == 1)
            command("wtype", "-k", "Left")
            wait_for("theme left arrow", lambda: picker_state("themes")["index"] == 0)
            backdrop = wait_for("theme dismissal backdrop", backdrop_addresses)
            assert command(*ipc, "panel", "toggle", "wallpapers") == "true"
            wait_for("wallpaper picker", lambda: picker_state("wallpapers")["opened"] and picker_state("wallpapers")["count"] >= 3)
            assert not picker_state("themes")["visible"]
            assert backdrop_addresses() == backdrop
            wall_size = picker_state("wallpapers")
            assert (wall_size["width"] == theme_size["width"]
                    == min(680, wall_size["widthBudget"])), (theme_size, wall_size)
            assert abs(wall_size["height"] - theme_size["height"]) <= 2, (theme_size, wall_size)
            before_index = wall_size["index"]
            key = "Up" if before_index > 0 else "Down"
            time.sleep(0.5)
            command("wtype", "-k", key)
            expected = before_index - 1 if before_index > 0 else before_index + 1
            wait_for("wallpaper arrow", lambda: picker_state("wallpapers")["index"] == expected)
            command(*ipc, "launcher", "toggle")
            wait_for("launcher replaces wallpaper picker", lambda: "myarch-launcher" in namespaces()
                     and not picker_state("wallpapers")["visible"])
            assert backdrop_addresses() == backdrop

            assert command(*ipc, "panel", "toggle", "themes") == "true"
            assert command(*ipc, "panel", "toggle", "wallpapers") == "true"
            wait_for("wallpaper picker after rapid handoff", lambda: picker_state("wallpapers")["opened"]
                     and "myarch-launcher" not in namespaces() and not picker_state("themes")["visible"])
            assert backdrop_addresses() == backdrop
            time.sleep(0.3)
            command("wtype", "-k", "Escape")
            wait_for("Escape releases the new panel and backdrop", lambda: not picker_state("wallpapers")["visible"]
                     and not backdrop_addresses())
            stop(seat_keyboard)
            assert command(*ipc, "theme", "apply", "oraculo-dark") == "true"
            wait_for("theme restored after picker test", lambda: theme_status()["current"] == "oraculo-dark"
                     and theme_status()["applying"] == "")
            print("Picker dimensions, arrow keys, rapid handoffs, shared backdrop and Escape passed")

            # Reproduce the atomic directory exchange used by deployment and
            # verify that the running shell notices the replacement.
            stage = visual / "straight-bar-stage"
            shutil.copytree(visual / "straight-bar", stage)
            staged_shell = stage / "shell.qml"
            source = staged_shell.read_text()
            assert 'target: "theme"' in source
            staged_shell.write_text(source.replace('target: "theme"', 'target: "themeReloadProof"', 1))
            libc = ctypes.CDLL(None, use_errno=True)
            exchange = libc.renameat2
            exchange.argtypes = [ctypes.c_int, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p, ctypes.c_uint]
            exchange.restype = ctypes.c_int

            def swap():
                if exchange(-100, bytes(str(visual / "straight-bar"), "utf-8"),
                            -100, bytes(str(stage), "utf-8"), 2) != 0:
                    raise OSError(ctypes.get_errno(), "renameat2 exchange failed")

            swap()
            try:
                # The watcher follows the old inode through the exchange.
                os.utime(stage / "shell.qml", None)
                wait_for("Quickshell reload after atomic exchange", lambda:
                         "target themeReloadProof" in command("quickshell", "ipc", "-p", str(shell), "show"))
            finally:
                swap()
                os.utime(stage / "shell.qml", None)
            wait_for("Quickshell reload after exchange rollback", lambda:
                     "target theme\n" in command("quickshell", "ipc", "-p", str(shell), "show"))
            print("Atomic directory deployment and rollback reloaded the shell")
            assert command(*ipc, "panel", "toggle", "capture") == "true"
            wait_for("capture menu", lambda: "myarch-capture" in namespaces())
            assert command(*ipc, "panel", "toggle", "capture") == "true"
            wait_for("capture menu closed", lambda: "myarch-capture" not in namespaces())
            assert command(*ipc, "panel", "toggle", "monitor") == "true"
            wait_for("monitor panel", lambda: "myarch-monitor" in namespaces())
            assert command(*ipc, "panel", "toggle", "monitor") == "true"
            wait_for("monitor panel close", lambda: "myarch-monitor" not in namespaces())
            # Compare the previous complete system configuration with this one.
            old = base / "previous"
            archive = subprocess.check_output(
                ["git", "archive", "f01da0f:experiments/visual/hyprland"], cwd=SOURCE.parents[2])
            with tarfile.open(fileobj=io.BytesIO(archive)) as tree:
                tree.extractall(old, filter="data")

            def binding_shapes():
                entries = json.loads(command("hyprctl", "-j", "binds"))
                return sorted((entry.get("key", "").upper(), entry.get("keycode", 0),
                               entry.get("modmask", 0), entry.get("dispatcher", ""),
                               bool(entry.get("locked")), bool(entry.get("repeat")),
                               bool(entry.get("mouse")), entry.get("submap", "")) for entry in entries)

            def replace_tree():
                subprocess.run(["mv", "--exchange", "--no-copy", "-T", str(old),
                                str(visual / "hyprland")], check=True, env=env)
                assert command("hyprctl", "reload") == "ok"
                assert command("hyprctl", "configerrors") == ""

            replace_tree()
            old_shapes = binding_shapes()
            replace_tree()
            updated_shapes = binding_shapes()
            new_shapes = [shape for shape in updated_shapes if (shape[0], shape[2]) in {("XF86KBDBRIGHTNESSUP", 0), ("XF86KBDBRIGHTNESSDOWN", 0), ("XF86KBDLIGHTONOFF", 0), ("P", 68), ("L", 68), ("I", 68), ("K", 68), ("C", 68), ("V", 68), ("C", 64), ("V", 64), ("X", 64), ("A", 64), ("O", 64), ("T", 65), ("PAGE_UP", 64), ("PAGE_DOWN", 64), ("ESCAPE", 64), ("COMMA", 64), ("COMMA", 65), ("COMMA", 68), ("COMMA", 72), ("COMMA", 73), ("COMMA", 76)} or (shape[1] in (81, 89) and shape[2] == 64)]
            assert len(new_shapes) == 26
            assert [shape for shape in updated_shapes if shape not in new_shapes and shape[0] not in MEDIA_LEVEL_KEYS] == [
                shape for shape in old_shapes if shape[0] not in MEDIA_LEVEL_KEYS
            ], "existing bindings changed"
            assert all(item.get("has_description") for item in json.loads(command("hyprctl", "-j", "binds")))
            print("System tree exchange, previous binding comparison and final reload passed")

            assert command("hyprctl", "configerrors") == ""
            assert option("general:gaps_in")["css"] == "5 5 5 5"
            assert option("general:layout")["str"] == "dwindle"
            assert option("misc:focus_on_activate")["bool"]
            assert option("decoration:rounding")["int"] == 0
            assert "5fa8d3" in command("hyprctl", "getoption", "general:col:active_border")
            for key, modifiers in (("RETURN", 64), ("W", 64), ("F", 64), ("T", 64), ("O", 64), ("PAGE_UP", 64), ("PAGE_DOWN", 64),
                                   ("F", 65), ("B", 65), ("M", 65), ("N", 65),
                                   ("SPACE", 64), ("SPACE", 72), ("K", 68), ("C", 68), ("T", 68), ("SPACE", 68),
                                   ("PRINT", 0), ("PRINT", 8), ("ESCAPE", 65),
                                   ("XF86AUDIOMICMUTE", 0), ("XF86AUDIONEXT", 0),
                                   ("XF86AUDIOPAUSE", 0), ("XF86AUDIOPLAY", 0),
                                   ("XF86AUDIOPREV", 0)):
                assert len(matching(key, modifiers)) == 1, (key, modifiers, matching(key, modifiers))
            for keycode in (81, 89):
                assert len([entry for entry in json.loads(command("hyprctl", "-j", "binds"))
                            if entry.get("keycode") == keycode and entry.get("modmask") == 64]) == 1
            for modifiers in (64, 65, 68, 72, 73, 76):
                assert len(matching("COMMA", modifiers)) == 1, (modifiers, matching("COMMA", modifiers))
            # The default example aliases must not coexist with MyArch's bindings.
            for key in ("Q", "E", "R", "M"):
                assert not matching(key, 64), (key, matching(key, 64))
            for key, modifiers in (("S", 64), ("S", 65), ("J", 64), ("P", 64),
                                   ("MOUSE_UP", 64), ("MOUSE_DOWN", 64)):
                assert len(matching(key, modifiers)) == 1, (key, modifiers, matching(key, modifiers))
            for key in ("LEFT", "RIGHT", "UP", "DOWN"):
                assert len(matching(key, 64)) == 1, (key, matching(key, 64))
                swap = matching(key, 65)
                assert len(swap) == 1 and swap[0]["dispatcher"] == "HL.Dispatcher(swap)", (key, swap)
            for key in "1234567890":
                for modifiers in (64, 65):
                    assert len(matching(key, modifiers)) == 1, (key, modifiers, matching(key, modifiers))
            binds = json.loads(command("hyprctl", "-j", "binds"))
            combinations = [(entry.get("key", "").upper(), entry.get("keycode"),
                             entry.get("modmask")) for entry in binds]
            assert len(combinations) == len(set(combinations)), "duplicate binding combination"
            for key in MEDIA_LEVEL_KEYS:
                bindings = matching(key, 0)
                assert len(bindings) == 1 and bindings[0]["locked"], (key, bindings)
                expected_native_repeat = key != "XF86AUDIOMUTE" and bindings[0]["dispatcher"] == "HL.Dispatcher(exec_cmd)"
                assert bindings[0]["repeat"] == expected_native_repeat, (key, bindings)
            # Exercise the exact callback in the isolated compositor, including wrap.
            def active_workspace():
                return json.loads(command("hyprctl", "-j", "activeworkspace"))["id"]
            assert command("hyprctl", "dispatch", 'hl.dsp.focus({ workspace = "1" })') == "ok"
            wait_for("workspace 1", lambda: active_workspace() == 1)
            for direction, expected in ((-1, 10), (1, 1), (1, 2), (-1, 1)):
                assert command("hyprctl", "eval", f"MyArch.cycle_workspace({direction})") == "ok"
                wait_for("circular workspace transition", lambda: active_workspace() == expected)
            print("Circular workspace callback passed 1→10→1→2→1")

            print("Supplied defaults, MyArch bindings, Quickshell and saved theme loaded without errors")

            # Inject actual Super+C into a disposable non-terminal and terminal.
            subprocess.run(["wl-copy", "--type", "text/plain"], input=b"myarch-synthetic-paste",
                           env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True, timeout=5)
            def clipboard_entries():
                output = subprocess.check_output(["/usr/bin/python3",
                    str(visual / "straight-bar/clipboard_history.py"), "list"], env=env, text=True, timeout=5)
                return json.loads(output)
            wait_for("clipboard watcher saves synthetic text",
                     lambda: any("myarch-synthetic-paste" in item["title"] for item in clipboard_entries()))
            subprocess.run(["wl-copy", "--sensitive", "--type", "text/plain"], input=b"synthetic-sensitive-test",
                           env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True, timeout=5)
            time.sleep(0.5)
            assert not any("synthetic-sensitive-test" in item["title"] for item in clipboard_entries())
            png_fixture = base / "synthetic.png"
            subprocess.run(["pango-view", "--no-display", "--text=Clipboard fixture",
                            "--output=" + str(png_fixture)], env=env, check=True)
            png_bytes = png_fixture.read_bytes()
            subprocess.run(["wl-copy", "--type", "image/png"], input=png_bytes, env=env,
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True, timeout=5)
            wait_for("clipboard watcher stores image",
                lambda: next((item for item in clipboard_entries() if item["detail"] == "Imagem"), None))
            time.sleep(0.6)
            image_entry = next(item for item in clipboard_entries() if item["detail"] == "Imagem")
            subprocess.run(["/usr/bin/python3", str(visual / "straight-bar/clipboard_history.py"),
                            "copy", image_entry["id"]], env=env, check=True, timeout=5)
            restored = subprocess.check_output(["wl-paste", "--type", "image/png", "--no-newline"], env=env, timeout=5)
            assert restored == png_bytes
            subprocess.run(["wl-copy", "--type", "text/plain"], input=b"myarch-synthetic-paste",
                           env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True, timeout=5)
            wait_for("synthetic text is latest history",
                     lambda: clipboard_entries() and "myarch-synthetic-paste" in clipboard_entries()[0]["title"])
            print("Private clipboard watcher captures text and image and skips sensitive data")
            keyboard = start(["wtype", "-s", "10000", "cvxa"], "virtual-keyboard", env)
            time.sleep(0.2)
            for app_id, destination in (("myarch-normal", "normal-keys"), ("foot", "terminal-keys")):
                target = base / "home" / destination
                start(["foot", "--app-id", app_id, "sh", "-c",
                       'stty raw -echo; cat > "$HOME/' + destination + '"'], "key-" + destination, env)
                def client():
                    return next((item for item in json.loads(command("hyprctl", "-j", "clients"))
                                 if item.get("class") == app_id), None)
                found = wait_for("key test window", client)
                command("hyprctl", "dispatch", 'hl.dsp.focus({ window = "address:' + found["address"] + '" })')
                wait_for("key target active", lambda: json.loads(command("hyprctl", "-j", "activewindow")).get("address") == found["address"])
                result = subprocess.run(["hyprctl", "eval", 'MyArch.universal_key("c", true)'],
                                        env=env, capture_output=True, text=True)
                assert result.returncode == 0, (result.stdout, result.stderr)
                time.sleep(0.35)
                content = target.read_bytes() if target.exists() else b""
                if app_id == "myarch-normal":
                    assert b"\x03" in content, ("normal application did not receive Ctrl+C", content)
                else:
                    assert b"\x03" not in content, ("terminal received interrupt", content)
                result = subprocess.run(["hyprctl", "eval", 'MyArch.universal_key("v", true)'],
                                        env=env, capture_output=True, text=True)
                assert result.returncode == 0, (result.stdout, result.stderr)
                if app_id == "myarch-normal":
                    wait_for("normal app Ctrl+V", lambda: target.exists() and b"\x16" in target.read_bytes())
                else:
                    wait_for("terminal pastes clipboard", lambda: target.exists()
                             and b"myarch-synthetic-paste" in target.read_bytes())
                if app_id == "foot":
                    assert command(*ipc, "panel", "toggle", "clipboard") == "true"
                    wait_for("clipboard panel ready", lambda: json.loads(command(*ipc, "shortcutTest", "clipboardState"))["selected"])
                    before_paste = target.read_bytes().count(b"myarch-synthetic-paste")
                    command(*ipc, "shortcutTest", "clipboardPaste")
                    try:
                        wait_for("clipboard panel pasted to terminal", lambda: target.exists()
                                 and target.read_bytes().count(b"myarch-synthetic-paste") > before_paste)
                    except RuntimeError:
                        print("clipboard diagnostic", command(*ipc, "shortcutTest", "clipboardState"),
                              "terminal bytes", repr(target.read_bytes()), "config", command("hyprctl", "configerrors"))
                        raise
                    wait_for("clipboard panel closed", lambda: not json.loads(command(*ipc, "shortcutTest", "clipboardState"))["visible"])
                command("hyprctl", "dispatch", 'hl.dsp.window.close({ window = "address:' + found["address"] + '" })')
                wait_for("key test window closed", lambda: not client())
            print("Copy and paste dispatchers reached the application and terminal correctly")

            # Two disposable Wayland windows validate the swap operation itself;
            # the inventory above separately validates all four key bindings.
            for app_id in ("myarch-swap-a", "myarch-swap-b"):
                start(["foot", "--app-id", app_id, "sh", "-c", "sleep 60"], app_id, env)

            def swap_windows():
                clients = json.loads(command("hyprctl", "-j", "clients"))
                return [client for client in clients if client.get("class") in
                        ("myarch-swap-a", "myarch-swap-b") and not client.get("floating")]

            windows = wait_for("two tiled swap windows", lambda:
                               found if len(found := swap_windows()) == 2 else None)
            assert "myarch-workspace-preview" not in namespaces()

            windows.sort(key=lambda client: client["at"][0])
            left, right = windows
            assert left["at"][0] < right["at"][0], "expected horizontally tiled windows"
            output = json.loads(command("hyprctl", "-j", "monitors"))[0]
            border = option("general:border_size")["int"]
            left_edge = left["at"][0] - border - output["x"]
            between = right["at"][0] - (left["at"][0] + left["size"][0]) - 2 * border
            top_edge = left["at"][1] - border - output["y"] - output["reserved"][1]
            right_edge = output["x"] + output["width"] / output["scale"] - (
                right["at"][0] + right["size"][0] + border)
            bottom_edge = output["y"] + output["height"] / output["scale"] - (
                left["at"][1] + left["size"][1] + border)
            layers = json.loads(command("hyprctl", "-j", "layers"))
            bar_layer = next(item for values in layers.values() for level in values["levels"].values()
                             for item in level if item["namespace"] == "myarch-straight-bar")
            assert (bar_layer["x"], bar_layer["y"], bar_layer["w"], bar_layer["h"]) == (
                output["x"] + 10, output["y"] + 10, output["width"] / output["scale"] - 20, 34)
            assert output["reserved"][1] == 44
            assert left["at"][1] - border - (bar_layer["y"] + bar_layer["h"]) == 10
            assert (left_edge, between, top_edge, right_edge, bottom_edge) == (10, 10, 10, 10, 10), (
                left_edge, between, top_edge, right_edge, bottom_edge)
            print("Tiled gaps match at 10 logical pixels around windows and bar")

            assert command("hyprctl", "dispatch", 'hl.dsp.focus({ window = "address:' +
                           left["address"] + '" })') == "ok"
            original = {window["address"]: window["at"] for window in windows}
            assert command("hyprctl", "dispatch", 'hl.dsp.window.swap({ direction = "right" })') == "ok"
            wait_for("directional tiled swap", lambda: all(
                item["at"] == original[right["address"] if item["address"] == left["address"]
                                       else left["address"]] for item in swap_windows())
                and len(swap_windows()) == 2)
            print("Directional dispatcher swapped two private tiled windows")

            # Exercise the new command only against this disposable compositor.
            target = left["address"]
            assert command("hyprctl", "dispatch", 'hl.dsp.focus({ window = "address:' + target + '" })') == "ok"
            wait_for("private pop target focus", lambda:
                     json.loads(command("hyprctl", "-j", "activewindow")).get("address") == target)
            pop = visual / "hyprland/window-pop.sh"
            subprocess.run([str(pop)], env=env, check=True, timeout=5)
            popped = wait_for("private window pop", lambda: next((item for item in json.loads(command("hyprctl", "-j", "clients"))
                if item["address"] == target and item.get("floating") and item.get("pinned")
                and "pop" in item.get("tags", [])), None))
            pop_monitor = next(item for item in json.loads(command("hyprctl", "-j", "monitors"))
                               if item["id"] == popped["monitor"])
            delta_x = popped["at"][0] + popped["size"][0] / 2 - (pop_monitor["x"] + pop_monitor["width"] / pop_monitor["scale"] / 2)
            delta_y = popped["at"][1] + popped["size"][1] / 2 - (pop_monitor["y"] + pop_monitor["height"] / pop_monitor["scale"] / 2)
            print("Private command popped the tiled window:", popped["size"], "center offset:", (delta_x, delta_y))
            subprocess.run([str(pop)], env=env, check=True, timeout=5)
            wait_for("private window unpop", lambda: next((item for item in swap_windows()
                if item["address"] == target and not item.get("floating") and not item.get("pinned")
                and "pop" not in item.get("tags", [])), None))
            print("Private window unpinned and returned to tiling")

            semantic = theme_dir / "theme-colors.json"
            semantic.write_text(json.dumps({"version": 1, "mode": "light", "colors": {}}))
            assert command("hyprctl", "reload") == "ok"
            wait_for("light-theme shadows disabled",
                     lambda: option("decoration:shadow:enabled")["bool"] is False)
            semantic.write_text(json.dumps({"version": 1, "mode": "dark", "colors": {}}))
            assert command("hyprctl", "reload") == "ok"
            wait_for("dark-theme shadows restored",
                     lambda: option("decoration:shadow:enabled")["bool"] is True)
            print("Theme mode restores shadow setting after compositor reload")

            # Changing theme data alone must not reload the compositor or restart the bar.
            theme_file.write_text(json.dumps({"accent": "#89d7b5", "border": "#456d5d"}))
            time.sleep(0.3)
            assert "5fa8d3" in command("hyprctl", "getoption", "general:col:active_border")
            assert starts.read_text().splitlines() == ["start"]
            assert command("hyprctl", "reload") == "ok"
            wait_for("theme restored after reload", lambda: "ff89d7b5" in
                     command("hyprctl", "getoption", "general:col:active_border"))

            personal = base / "config/hypr"
            # A standalone config and unrelated helpers must never be imported.
            (personal / "hyprland.lua").write_text('error("unrelated config")\n')
            (personal / "unused.lua").write_text('error("unrelated file")\n')
            (personal / "envs.lua").write_text('hl.env("XCURSOR_SIZE", "32")\n')
            (personal / "input.lua").write_text('hl.config({ input = { kb_layout = "br" } })\n')
            (personal / "animations.lua").write_text(
                'hl.config({ animations = { enabled = false } })\n'
                'hl.animation({ leaf = "layersIn", enabled = true, speed = 2.2, bezier = "myarchMotion", style = "fade" })\n')
            (personal / "layers.lua").write_text(
                'hl.config({ misc = { disable_hyprland_logo = true } })\n'
                'MyArch.layers.tray_menu_motion:set_enabled(false)\n'
                'assert(not MyArch.layers.tray_menu_motion:is_enabled())\n')
            (personal / "workspaces.lua").write_text('hl.workspace_rule({ workspace = "2", gaps_out = 0 })\n')
            (personal / "windows.lua").write_text(
                'MyArch.windows.suppress_maximize:set_enabled(false)\n'
                'assert(not MyArch.windows.suppress_maximize:is_enabled())\n')
            (personal / "autostart.lua").write_text(
                'MyArch.bar_start:remove()\nassert(not MyArch.bar_start:is_active())\n')
            (personal / "looknfeel.lua").write_text(
                'hl.config({ general = { gaps_in = 7 }, misc = { focus_on_activate = false } })\n')
            design = personal / "design.lua"
            design.write_text('hl.config({ decoration = { rounding = 4 }, general = { border_size = 3, col = '
                              '{ active_border = "rgb(654321)" } } })\n')
            output = json.loads(command("hyprctl", "-j", "monitors"))[0]["name"]
            (personal / "monitors.lua").write_text(
                'hl.monitor({output = "' + output + '", scale = 1.25})\n')
            assert command("hyprctl", "reload") == "ok"
            assert command("hyprctl", "configerrors") == "", command("hyprctl", "configerrors")
            wait_for("user monitor", lambda: json.loads(command("hyprctl", "-j", "monitors"))[0]["scale"] == 1.25)
            assert option("general:gaps_in")["css"] == "7 7 7 7"
            assert not option("misc:focus_on_activate")["bool"]
            assert option("decoration:rounding")["int"] == 4
            wait_for("shell design follows override", lambda:
                     json.loads(command(*ipc, "shortcutTest", "design")) == {"radius": 4, "border": 3, "barRadius": 4, "barBorder": 3,
                         "panelRadius": 4, "panelBorder": 3})
            assert option("input:kb_layout")["str"] == "br"
            assert option("input:touchpad:tap-to-click")["bool"]
            assert option("input:touchpad:tap_button_map")["str"] == "lrm"
            assert not option("animations:enabled")["bool"]
            animations, _ = json.loads(command("hyprctl", "-j", "animations"))
            assert abs(next(entry for entry in animations if entry["name"] == "layersIn")["speed"] - 2.2) < 0.001
            assert option("misc:disable_hyprland_logo")["bool"]
            assert command(*ipc, "theme", "apply", "oraculo-dark") == "true"
            wait_for("personal border theme", lambda: theme_status()["current"] == "oraculo-dark"
                     and theme_status()["applying"] == "")
            assert "ff654321" in command("hyprctl", "getoption", "general:col:active_border")
            expected_border = next(entry for entry in catalog["themes"] if entry["id"] == "oraculo-dark")["colors"]["hyprInactiveBorder"][5:11].lower()
            assert expected_border in command("hyprctl", "getoption", "general:col:inactive_border").lower()
            design.write_text('hl.config({ decoration = { rounding = 6 } })\n')
            wait_for("category auto-reload", lambda: option("decoration:rounding")["int"] == 6)
            wait_for("shell design follows auto-reload", lambda:
                     json.loads(command(*ipc, "shortcutTest", "design")) == {"radius": 6, "border": 2, "barRadius": 6, "barBorder": 2,
                         "panelRadius": 6, "panelBorder": 2})
            (personal / "theme.lua").write_text('MyArch.keep_inactive_border = true\n')
            assert command("hyprctl", "reload") == "ok"
            held_border = command("hyprctl", "getoption", "general:col:inactive_border").lower()
            assert command(*ipc, "theme", "apply", "lula-dark") == "true"
            wait_for("pinned inactive border", lambda: theme_status()["current"] == "lula-dark"
                     and theme_status()["applying"] == "")
            assert held_border == command("hyprctl", "getoption", "general:col:inactive_border").lower()
            assert json.loads(theme_file.read_text())["border"][1:].lower() != expected_border
            print("Category overrides, rule handles, monitor scale and live border precedence passed")

            user = base / "config/hypr/myarch.lua"
            user.parent.mkdir(exist_ok=True)
            user.write_text('hl.config({ general = { gaps_in = 9, col = { active_border = "rgb(123456)" } } })\n'
                            'hl.unbind("SUPER + W")\nhl.bind("SUPER + W", hl.dsp.exec_cmd("true"))\n')
            assert command("hyprctl", "reload") == "ok"
            wait_for("user override", lambda: option("general:gaps_in")["css"] == "9 9 9 9")
            assert "ff123456" in command("hyprctl", "getoption", "general:col:active_border")
            assert len(matching("W", 64)) == 1
            assert starts.read_text().splitlines() == ["start"]
            print("User overrides and rebinding win on reload; startup did not repeat")

            user.write_text('hl.config({ general = { gaps_in = 11 } })\n')
            wait_for("user file auto-reload", lambda: option("general:gaps_in")["css"] == "11 11 11 11")
            assert starts.read_text().splitlines() == ["start"]
            user.write_text('this is not valid Lua !\n')
            errors = wait_for("invalid user configuration error", lambda: command("hyprctl", "configerrors"))
            assert "myarch.lua" in errors
            (personal / "looknfeel.lua").unlink()
            user.write_text('-- User configuration restored.\n')
            wait_for("configuration recovery", lambda: command("hyprctl", "configerrors") == ""
                     and option("general:gaps_in")["css"] == "5 5 5 5")
            assert starts.read_text().splitlines() == ["start"]
            print("Auto-reload, syntax error reporting and recovery passed")
        except Exception:
            for name in ("labwc", "hyprland", "shell"):
                path = base / f"{name}.log"
                if path.exists():
                    print(f"{name}:\n" + path.read_text(errors="replace")[-2500:].replace(str(base), "[private]"))
            raise


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--labwc-root", type=Path, required=True)
    from probe_args import parse_options
    options = parse_options(parser)
    run(options.labwc_root.resolve(), options.render_node.resolve())
