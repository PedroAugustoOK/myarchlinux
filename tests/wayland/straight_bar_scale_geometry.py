"""Measure shell surfaces at several scales in a private nested compositor.

Requires an extracted Labwc tree with its libraries and a DRM render node.
The probe never uses the caller's Wayland, Hyprland or D-Bus sockets.
"""
import argparse
from contextlib import ExitStack
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time


ROOT = Path(__file__).resolve().parents[2]
PANELS = {
    "archMenu": "myarch-arch-menu", "capture": "myarch-capture", "record": "myarch-screenrecord",
    "energy": "myarch-energy", "session": "myarch-session", "calendar": "myarch-calendar", "clipboard": "myarch-clipboard",
    "wifi": "myarch-wifi", "bluetooth": "myarch-bluetooth",
    "volume": "myarch-volume", "monitor": "myarch-monitor", "resources": "myarch-resources",
    "shortcuts": "myarch-shortcuts",
    "notifications": "myarch-notifications", "ai": "myarch-agent",
    "systemTray": "myarch-tray", "themes": "myarch-themes",
    "wallpapers": "myarch-wallpapers",
}


def wait_for(description, probe, timeout=10):
    deadline = time.monotonic() + timeout
    error = None
    while time.monotonic() < deadline:
        try:
            value = probe()
            if value:
                return value
        except (OSError, ValueError, subprocess.SubprocessError) as exc:
            error = exc
        time.sleep(0.05)
    raise RuntimeError(f"Timed out waiting for {description}: {error}")


def stop(process):
    if process.poll() is None:
        process.terminate()
        try:
            process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()


def run(labwc_root, render_node, notification_fixture=False, launcher_fixture=False):
    labwc = labwc_root / "usr/bin/labwc"
    if not labwc.is_file() or not render_node.is_char_device():
        raise ValueError("Provide an extracted Labwc tree and a DRM render node")
    # Hyprland's instance signature is long; keep Unix socket paths below 108 bytes.
    with tempfile.TemporaryDirectory(prefix="ms-", dir="/tmp") as temporary, ExitStack() as cleanup:
        base = Path(temporary)
        for name in ("runtime", "home", "config", "cache", "state"):
            (base / name).mkdir(mode=0o700)
        env = {
            "PATH": "/usr/bin:/bin", "LANG": "C.UTF-8", "HOME": str(base / "home"),
            "XDG_RUNTIME_DIR": str(base / "runtime"), "XDG_CONFIG_HOME": str(base / "config"),
            "XDG_CACHE_HOME": str(base / "cache"), "XDG_STATE_HOME": str(base / "state"),
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={base}/no-session-bus",
            "DBUS_SYSTEM_BUS_ADDRESS": f"unix:path={base}/no-system-bus",
            "QT_QPA_PLATFORM": "wayland", "QT_QUICK_BACKEND": "software",
            "HYPRLAND_NO_SD_VARS": "1", "HYPRLAND_NO_RT": "1",
            "MYARCH_THEME_TEST_NO_RETINT": "1", "GSETTINGS_BACKEND": "memory",
            "MYARCH_POWER": "disabled", "MYARCH_LAUNCHER": "session", "MYARCH_MONITORS": "hyprland",
            "MYARCH_NOTIFICATIONS": "disabled", "QS_DISABLE_FILE_WATCHER": "1",
        }
        if launcher_fixture:
            catalog = base / "catalog" / "applications"
            catalog.mkdir(parents=True)
            empty_catalog = base / "empty-catalog"
            empty_catalog.mkdir()
            env.update(XDG_DATA_HOME=str(catalog.parent), XDG_DATA_DIRS=str(empty_catalog))
            marker = base / "launcher-activated"
            (catalog / "org.myarch.LauncherProbe.desktop").write_text(
                "[Desktop Entry]\nType=Application\nName=Edição isolada\n"
                f"Exec=/usr/bin/touch {marker}\nTerminal=false\n", encoding="utf-8")
        multimedia_root = os.environ.get("MYARCH_TEST_MULTIMEDIA_ROOT")
        if multimedia_root:
            env.update(LD_LIBRARY_PATH=str(Path(multimedia_root) / "usr/lib"),
                       QML2_IMPORT_PATH=str(Path(multimedia_root) / "usr/lib/qt6/qml"),
                       QT_PLUGIN_PATH=str(Path(multimedia_root) / "usr/lib/qt6/plugins"))

        def start(command, name, process_env):
            with (base / f"{name}.log").open("wb") as output:
                process = subprocess.Popen(command, env=process_env, stdout=output, stderr=subprocess.STDOUT)
            cleanup.callback(stop, process)
            return process

        def command(*args):
            return subprocess.check_output(args, env=env, text=True, timeout=5).strip()

        if notification_fixture:
            bus_socket = base / "private-session-bus"
            bus_address = f"unix:path={bus_socket}"
            start(["dbus-daemon", "--session", "--nofork", "--nopidfile", "--address=" + bus_address],
                  "private-dbus", env)
            wait_for("private D-Bus", lambda: bus_socket.is_socket())
            env["DBUS_SESSION_BUS_ADDRESS"] = bus_address
            env["QS_NO_RELOAD_POPUP"] = "1"

        parent_env = {**env, "LD_LIBRARY_PATH": str(labwc_root / "usr/lib"),
                      "WLR_BACKENDS": "headless", "WLR_HEADLESS_OUTPUTS": "1",
                      "WLR_RENDERER": "gles2", "WLR_RENDER_DRM_DEVICE": str(render_node)}
        start([str(labwc)], "labwc", parent_env)
        parent_socket = wait_for("private parent socket", lambda: next(
            (entry for entry in (base / "runtime").glob("wayland-*") if entry.is_socket()), None))
        start(["wtype", "-s", "120000"], "parent-keyboard", {**env, "WAYLAND_DISPLAY": parent_socket.name})
        if os.environ.get("MYARCH_TEST_POINTER"):
            start([os.environ["MYARCH_TEST_POINTER"], "hold"], "parent-pointer",
                  {**env, "WAYLAND_DISPLAY": parent_socket.name})
        visual = base / "visual"
        shutil.copytree(ROOT / "experiments/visual/straight-bar", visual / "straight-bar")
        # Never allow power or logout commands in the private compositor.
        (visual / "straight-bar/SessionCommands.js").write_text(
            '.pragma library\nfunction command(action) { return ["/usr/bin/false"] }\n')
        shutil.copytree(ROOT / "experiments/visual/preview/wallpapers", visual / "preview/wallpapers")
        (visual / "hyprland").mkdir()
        shutil.copy2(ROOT / "experiments/visual/hyprland/level_control.py", visual / "hyprland/level_control.py")
        subprocess.run(["/usr/bin/python3", str(visual / "straight-bar/clipboard_history.py"), "store"],
                       input=(visual / "straight-bar/fixtures/clipboard-image.png").read_bytes(),
                       env=env, check=True, timeout=10)
        shell = visual / "straight-bar/shell.qml"
        launcher = visual / "straight-bar/LauncherSurface.qml"
        # Exercise the real Wayland idle monitor without enabling any system adapter.
        power = visual / "straight-bar/PowerService.qml"
        power.write_text(power.read_text().replace("automatic: live &&", "automatic: true &&"))
        # The private compositor never samples the host's processes or devices.
        (visual / "straight-bar/system_metrics.py").write_text('''import json, time
while True:
    print(json.dumps({"cpu": 24, "cpuTemp": 48, "gpu": None, "gpuTemp": None,
        "cpuHistory": [20, 24], "gpuHistory": [], "memory": {"used": 50, "total": 100},
        "disk": {"used": 10, "total": 100}, "network": {"down": 10, "up": 5},
        "processes": [{"name": "private-fixture", "pid": 7, "cpu": 1, "ram": 1, "glyph": ""}]}), flush=True)
    time.sleep(0.4)
''')
        (visual / "straight-bar/shortcut_inventory.py").write_text('''import json
print(json.dumps({"entries": [{"keys": "SUPER + " + str(i),
    "description": "Área de trabalho " + str(i), "submap": ""} for i in range(1, 10)]}))
''')
        # Exercise the real QML queue against a private fake device, never sysfs.
        (visual / "straight-bar/backlight.py").write_text('''import json, os, pathlib, sys, time
root = pathlib.Path(os.environ["XDG_RUNTIME_DIR"])
state = root / "fake-brightness"
for line in sys.stdin:
    operation, raw = line.split()
    value = int(state.read_text()) if state.exists() else 70
    time.sleep(0.12)
    if (root / "fake-brightness-fail").exists() and operation == "absolute":
        print(json.dumps({"error": "write-failed"}), flush=True)
    else:
        value = int(raw) if operation == "absolute" else max(0, min(100, value + int(raw)))
        state.write_text(str(value))
        print(json.dumps({"percent": value}), flush=True)
''')
        launcher.write_text(launcher.read_text().replace('    id: surface\n',
            '    id: surface\n    readonly property alias testLauncher: launcher\n', 1))
        source = shell.read_text().replace('            id: barWindow\n',
            '            id: barWindow\n            readonly property alias testBar: bar\n            readonly property real testResourceCenterX: bar.resourceCenterX\n            readonly property alias testLauncherSurface: launcherSurface\n            readonly property alias testResourceProcess: resourceProcess\n', 1)
        source = source.replace('readonly property var audio: audioBackend.item',
                                'readonly property var audio: testAudio', 1)
        source = source.replace('                    backlight: backlightBackend.item\n',
                                '                    backlight: testBacklight\n', 1)
        hook = '''    property int testBrightnessEvents: 0
    QtObject {
        id: testAudio
        property bool outputAvailable: true
        property real outputVolume: 0
        property bool muted: false
        function setOutputVolume(value: real): void { outputVolume = value }
        function setMuted(value: bool): void { muted = value }
    }
    Connections {
        target: backlightBackend.item
        ignoreUnknownSignals: true
        function onLevelRead(value: int): void { shell.testBrightnessEvents++ }
    }
    QtObject {
        id: testBacklight
        property int percent: 70
        property string lastError: ""
        function refresh(): bool { return true }
        function setAbsolute(value: real): bool { percent = value; return true }
    }
    IpcHandler {
        target: "geometryTest"
        function setWallpaper(url: string): void { shell.selectedWallpaper = url }
        function setPowerSource(value: string): void { powerService.info = Object.assign({}, powerService.info, {source: value}) }
        function videoStatus(): string {
            const output = Array.from(wallpaperOutputs.instances)[0]
            const loader = output?.videoLoader
            return JSON.stringify({active: loader?.active ?? false, loaded: loader?.status === Loader.Ready,
                playing: loader?.item?.playbackState === 1, position: loader?.item?.position ?? 0,
                muted: loader?.item?.muted ?? false, intro: loader?.item?.oneShot ?? false,
                opacity: loader?.opacity ?? 0,
                started: loader?.item?.started ?? false, introSource: String(shell.wallpaperIntro),
                videoSource: String(loader?.item?.wallpaperSource ?? ""),
                saved: String(shell.selectedWallpaper), error: shell.wallpaperVideoError})
        }
        function playingWallpapers(): string {
            return JSON.stringify(Array.from(wallpaperOutputs.instances)
                .filter(output => output.modelData && output.videoLoader?.item?.playbackState === 1)
                .map(output => output.modelData.name).sort())
        }
        function reloadShell(): void { Qt.callLater(() => Quickshell.reload(false)) }
        function cornerState(): string {
            const bar = shell.currentBar
            return JSON.stringify({style: DesktopTheme.cornerStyle, radius: DesktopTheme.windowRadius,
                barRadius: bar?.testBar.radius, compositorRadius: DesktopTheme.compositorRadius})
        }
        function notificationView(): string {
            const surface = shell.focusedBar?.panels.notifications
            return JSON.stringify({visible: surface?.visible ?? false, history: surface?.panel.showingHistory ?? false})
        }
        function setPower(): void {
            powerService.info = {saver: 1, lock: 0, percent: 72, source: "ac", state: 1, limit: true, end: 80, chargeMinimum: 30,
                profile: "balanced", profiles: ["power-saver", "balanced", "performance"],
                history: [{age:2, value:70}, {age:1, value:71}, {age:0, value:72}], seconds: 8040, health: 97}
        }
        function stopSaver(): void {
            powerService.info = Object.assign({}, powerService.info, {awake: true})
            powerService.showing = false
        }
        function resetEvents(): void { shell.testBrightnessEvents = 0 }
        function resources(): string {
            const bar = shell.currentBar
            const panel = bar.panels.resources.panel
            return JSON.stringify({ visible: bar.panels.resources.visible, running: bar.testResourceProcess.running,
                                    cpu: panel.snapshot?.cpu, processes: panel.processes.length })
        }
        function clipboardPreview(): bool {
            const panel = shell.currentBar.panels.clipboard.panel
            return panel.livePreview.id === panel.selectedEntry?.id &&
                   (panel.livePreview.image ?? "").startsWith("data:image/png;base64,")
        }
        function setAudio(value: int): void { testAudio.outputVolume = value }
        function menuSystem(): void { shell.currentBar.panels.archMenu.panel.openEntry(7) }
        function sessionEnable(): void {
            const panel = shell.currentBar.panels.session.panel
            panel.live = true
            panel.availableActions = ["logout", "reboot", "poweroff"]
        }
        function sessionSelect(index: int): void {
            const panel = shell.currentBar.panels.session.panel
            panel.feedback = ""
            panel.activateAction(index)
        }
        function sessionConfirm(confirmed: bool): void { shell.currentBar.panels.session.panel.finishConfirmation(confirmed) }
        function sessionFromMenu(index: int): void {
            const menu = shell.currentBar.panels.archMenu.panel
            menu.availableTargets = ["logout", "reboot", "poweroff"]
            menu.openEntry(7)
            menu.openEntry(index)
        }
        function sessionState(): string {
            const panel = shell.currentBar.panels.session.panel
            return JSON.stringify({confirming: panel.confirming, index: panel.pendingIndex, feedback: panel.feedback})
        }
        function panelButton(name: string): string {
            const window = shell.currentBar
            const bar = window.testBar
            const button = bar.statusButtons.children.find(item => item.objectName === name)
            const center = button.mapToItem(bar, button.width / 2, button.height / 2)
            return JSON.stringify([window.margins.left + center.x, window.margins.top + center.y,
                window.screen.width, window.screen.height])
        }
        function setAudioAvailable(value: bool): void { testAudio.outputAvailable = value }
        function hideOsd(): void { shell.currentBar.levelDisplay.showing = false }
        function osd(): string {
            const item = shell.currentBar.levelDisplay
            return JSON.stringify({ showing: item.showing, brightness: item.showingBrightness,
                                    percentage: item.percentage, muted: item.muted, error: item.statusMessage })
        }
        function state(name: string): string {
            const bar = shell.currentBar
            const surface = name === "launcher" ? bar?.testLauncherSurface : bar?.panels[name]
            const panel = name === "launcher" ? surface?.testLauncher : surface?.panel
            return JSON.stringify({ screenWidth: bar?.screen?.width, screenHeight: bar?.screen?.height,
                screenRatio: bar?.screen?.devicePixelRatio, windowRatio: bar?.devicePixelRatio,
                resourceCenterX: bar?.margins?.left + bar?.testResourceCenterX,
                surfaceRatio: surface?.devicePixelRatio, width: surface?.width, height: surface?.height,
                opened: panel?.opened ?? false,
                dimmed: surface?.dimBackground ?? false,
                panelX: panel?.x, panelY: panel?.y, panelWidth: panel?.width, panelHeight: panel?.height,
                monitorPreferredHeight: name === "monitor" ? panel?.preferredHeight : 0,
                monitorPending: name === "monitor" ? panel?.pending : false,
                launcherStatus: name === "launcher" ? panel?.statusText : "",
                launcherResults: name === "launcher" ? panel?.results?.length : 0 })
        }
        function draftScale(value: real): bool {
            const panel = shell.currentBar?.panels.monitor.panel
            if (!panel || !panel.liveScaleEnabled || panel.scaleChanging)
                return false
            const index = panel.liveScales.indexOf(value)
            if (index < 0)
                return false
            panel.changeScale(index)
            return panel.pending
        }
        function discardScale(): void { shell.currentBar?.panels.monitor.panel.revertDraft() }
        function requestScale(output: string, value: real): bool {
            const panel = shell.currentBar?.panels.monitor.panel
            if (!panel || !panel.liveScaleEnabled || panel.scaleChanging)
                return false
            const selected = panel.displays.findIndex(entry => entry.port === output)
            if (selected < 0)
                return false
            panel.selectDisplay(selected)
            const index = panel.liveScales.indexOf(value)
            if (index < 0)
                return false
            panel.changeScale(index)
            panel.applyDraft()
            return true
        }
        function brightnessRead(): bool { return backlightBackend.item?.refresh() ?? false }
        function brightnessSet(value: real): bool { return backlightBackend.item?.setAbsolute(value) ?? false }
        function brightnessAdjust(step: int): bool { return backlightBackend.item?.request(step) ?? false }
        function brightnessState(): string {
            const item = backlightBackend.item
            return JSON.stringify({ percent: item?.percent, error: item?.lastError,
                running: item?.running, queued: item?.queued, events: shell.testBrightnessEvents })
        }
    }
'''
        shell.write_text(source.replace("    SystemClock {", hook + "\n    SystemClock {", 1))
        config = base / "hyprland.lua"
        config.write_text('hl.config({ animations = { enabled = false }, xwayland = { enabled = false }, '
                          'general = { border_size = 3 }, decoration = { rounding = 4, rounding_power = 3 } })\n')
        start(["Hyprland", "-c", str(config)], "hyprland", {**env, "WAYLAND_DISPLAY": parent_socket.name})
        child_socket = wait_for("private nested socket", lambda: next(
            (entry for entry in (base / "runtime").glob("wayland-*")
             if entry != parent_socket and entry.is_socket()), None))
        try:
            signature = wait_for("private Hyprland IPC", lambda: next(
                (entry.parent.name for entry in (base / "runtime").glob("hypr/*/.socket.sock") if entry.is_socket()), None))
        except RuntimeError:
            print((base / "hyprland.log").read_text(errors="replace")[-2500:].replace(str(base), "[private]"))
            raise
        env.update(WAYLAND_DISPLAY=child_socket.name, HYPRLAND_INSTANCE_SIGNATURE=signature)
        start(["quickshell", "-n", "-p", str(shell)], "shell", env)

        def monitors():
            return {item["name"]: item for item in json.loads(command("hyprctl", "-j", "monitors"))}

        def layers_by_output():
            return {
                name: {item["namespace"]: item for level in output["levels"].values() for item in level}
                for name, output in json.loads(command("hyprctl", "-j", "layers")).items()
            }

        def layers():
            return {name: item for output in layers_by_output().values() for name, item in output.items()}

        def ipc(*args):
            return command("quickshell", "ipc", "-p", str(shell), "call", *args)

        def geometry(name):
            return json.loads(ipc("geometryTest", "state", name))

        try:
            wait_for("bar", lambda: "myarch-straight-bar" in layers())
            def corner_state():
                return json.loads(ipc("geometryTest", "cornerState"))

            wait_for("compositor-derived geometry before choosing a style", lambda: corner_state()
                     == {"style": "", "radius": 4, "barRadius": 4, "compositorRadius": 4})
            assert ipc("panel", "toggle", "archMenu") == "true"
            wait_for("corner style menu", lambda: geometry("archMenu").get("opened"))
            command("wtype", "-k", "Home", "-k", "Down", "-k", "Return", "-s", "100", "-k", "End", "-k", "Return")
            wait_for("sharp selection", lambda: corner_state()
                     == {"style": "sharp", "radius": 0, "barRadius": 0, "compositorRadius": 0})
            def window_radius():
                return json.loads(command("hyprctl", "-j", "getoption", "decoration:rounding"))["int"]

            assert window_radius() == 0
            settings = base / "config/myarchlinux/desktop.ini"
            assert "cornerStyle=sharp" in settings.read_text()
            assert geometry("archMenu")["opened"]
            command("wtype", "-k", "Return")
            rounded = {"style": "rounded", "radius": 12, "barRadius": 8, "compositorRadius": 12}
            wait_for("rounded selection", lambda: corner_state() == rounded)
            assert "cornerStyle=rounded" in settings.read_text()
            assert window_radius() == 12
            assert command("hyprctl", "reload") == "ok"
            wait_for("saved rounded style after compositor reload", lambda: window_radius() == 12)
            ipc("geometryTest", "reloadShell")
            wait_for("saved rounded style after reload", lambda: PANELS["archMenu"] not in layers()
                     and corner_state() == rounded)
            assert json.loads(command("hyprctl", "-j", "getoption", "general:border_size"))["int"] == 3
            assert json.loads(command("hyprctl", "-j", "getoption", "decoration:rounding_power"))["float"] == 3
            print("Corner style followed the compositor default, updated windows and survived both reloads", flush=True)

            if launcher_fixture:
                ipc("launcher", "toggle")
                wait_for("launcher catalog", lambda: geometry("launcher").get("opened")
                         and geometry("launcher").get("launcherResults") == 1)
                command("wtype", "edicao isolada", "-s", "100", "-k", "Return")
                wait_for("disposable launcher marker", marker.is_file)
                wait_for("launcher closed after activation", lambda: "myarch-launcher" not in layers())
                print("Private launcher matched an accented title and activated the disposable desktop entry", flush=True)
            if multimedia_root:
                fixture_video = base / "private-wallpaper.mp4"
                subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i",
                                "color=c=blue:s=64x64:r=10", "-t", "1", "-c:v", "mpeg4",
                                "-y", str(fixture_video)], env=env, check=True, timeout=20)
                ipc("geometryTest", "setWallpaper", fixture_video.as_uri())
                wait_for("private video wallpaper playing", lambda: next(
                    (state for state in [json.loads(ipc("geometryTest", "videoStatus"))]
                     if state["active"] and state["loaded"] and state["playing"] and state["position"] > 50 and not state["muted"]), None))
                video_window = start(["foot", "--app-id", "myarch-video-fixture", "/bin/sleep", "120"],
                                     "video-window", env)
                wait_for("private video fixture window", lambda:
                         json.loads(command("hyprctl", "-j", "activewindow")).get("pid") == video_window.pid)
                command("hyprctl", "eval", 'hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen" }))')
                wait_for("video pauses under fullscreen", lambda: not json.loads(ipc("geometryTest", "videoStatus"))["playing"])
                command("hyprctl", "eval", 'hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen" }))')
                wait_for("video resumes after fullscreen", lambda: json.loads(ipc("geometryTest", "videoStatus"))["playing"])
                stop(video_window)
                ipc("geometryTest", "setWallpaper", "")
                wait_for("private video wallpaper stopped", lambda: not json.loads(ipc("geometryTest", "videoStatus"))["active"])
                ipc("geometryTest", "setWallpaper", (base / "missing.mp4").as_uri())
                wait_for("invalid video shows fallback", lambda: next(
                    (state for state in [json.loads(ipc("geometryTest", "videoStatus"))]
                     if state["error"] and state["opacity"] == 0), None))
                ipc("geometryTest", "setWallpaper", "")
                still = base / "loop-fixture.png"
                shutil.copy2(visual / "straight-bar/fixtures/clipboard-image.png", still)
                loop_dir = base / "loops"
                loop_dir.mkdir()
                shutil.copy2(fixture_video, loop_dir / "loop-fixture.mp4")
                intro_dir = base / "intros"
                intro_dir.mkdir()
                shutil.copy2(fixture_video, intro_dir / "loop-fixture.mp4")
                ipc("geometryTest", "setPowerSource", "ac")
                ipc("geometryTest", "setWallpaper", still.as_uri())
                wait_for("matching still intro playing", lambda: next(
                    (state for state in [json.loads(ipc("geometryTest", "videoStatus"))]
                     if state["active"] and state["playing"] and state["muted"] and state["intro"]), None))
                try:
                    wait_for("matching image loop playing muted", lambda: next(
                        (state for state in [json.loads(ipc("geometryTest", "videoStatus"))]
                         if state["active"] and state["playing"] and state["muted"] and not state["intro"]
                         and state["saved"] == still.as_uri()), None))
                except RuntimeError:
                    print("Video state:", ipc("geometryTest", "videoStatus"), flush=True)
                    raise
                ipc("geometryTest", "setPowerSource", "battery")
                wait_for("image loop stopped on battery", lambda: not json.loads(ipc("geometryTest", "videoStatus"))["active"])
                ipc("geometryTest", "setPowerSource", "ac")
                wait_for("image loop resumed on AC", lambda: json.loads(ipc("geometryTest", "videoStatus"))["playing"])
                ipc("geometryTest", "setWallpaper", "")
                wait_for("image loop stopped after deselection", lambda: not json.loads(ipc("geometryTest", "videoStatus"))["active"])
                print("Private video wallpaper played and stopped", flush=True)
            for name, namespace in PANELS.items():
                assert ipc("panel", "toggle", name) == "true", name
                wait_for("panel and outside dismiss surface", lambda: namespace in layers()
                         and "myarch-panel-dismiss" in layers() and geometry(name).get("opened"))
                assert geometry(name)["dimmed"] == (name in {"archMenu", "capture", "record", "shortcuts", "themes", "wallpapers", "clipboard", "session"}), name
                time.sleep(0.3)
                command("wtype", "-k", "Escape", "-s", "500")
                wait_for("Escape closes " + name, lambda: namespace not in layers()
                         and "myarch-panel-dismiss" not in layers())
            ipc("launcher", "toggle")
            wait_for("launcher for Escape", lambda: "myarch-launcher" in layers())
            command("wtype", "-k", "Escape", "-s", "500")
            wait_for("Escape closes launcher", lambda: "myarch-launcher" not in layers())
            print("Escape and dismiss surfaces verified for every panel and launcher", flush=True)
            ipc("panel", "toggle", "session")
            wait_for("session menu", lambda: geometry("session").get("opened"))
            ipc("geometryTest", "sessionEnable")
            capture_dir = os.environ.get("MYARCH_CAPTURE_DIR")
            if capture_dir:
                ipc("geometryTest", "sessionSelect", "6")
                wait_for("session confirmation", lambda: json.loads(ipc("geometryTest", "sessionState"))["confirming"])
                wait_for("session confirmation geometry", lambda: layers()["myarch-session"]["h"] <= 176)
                time.sleep(0.2)
                layer = layers()["myarch-session"]
                region = f'{layer["x"]},{layer["y"]} {layer["w"]}x{layer["h"]}'
                command("grim", "-g", region, str(Path(capture_dir) / "session-confirm.png"))
                ipc("geometryTest", "sessionConfirm", "false")
            for index in (4, 5, 6):
                ipc("geometryTest", "sessionSelect", str(index))
                assert json.loads(ipc("geometryTest", "sessionState"))["confirming"]
                ipc("geometryTest", "sessionConfirm", "false")
                assert not json.loads(ipc("geometryTest", "sessionState"))["confirming"]
                ipc("geometryTest", "sessionSelect", str(index))
                ipc("geometryTest", "sessionConfirm", "true")
                wait_for("safe session action failure", lambda: "Não foi possível" in
                         json.loads(ipc("geometryTest", "sessionState"))["feedback"])
            ipc("panel", "toggle", "session")
            print("Session confirmation and command failure reporting passed with a private false command", flush=True)
            for index in (4, 5, 6):
                ipc("panel", "toggle", "archMenu")
                wait_for("central menu", lambda: geometry("archMenu").get("opened"))
                ipc("geometryTest", "sessionFromMenu", str(index))
                wait_for("central menu action confirmation", lambda: geometry("session").get("opened")
                         and json.loads(ipc("geometryTest", "sessionState"))["index"] == index)
                ipc("geometryTest", "sessionConfirm", "false")
                ipc("panel", "toggle", "session")
            print("Central menu routes all three actions to the matching confirmation", flush=True)
            pointer_probe = os.environ.get("MYARCH_TEST_POINTER")
            if pointer_probe:
                for name, namespace in PANELS.items():
                    assert ipc("panel", "toggle", name) == "true", name
                    wait_for("panel for outside click", lambda: namespace in layers()
                             and "myarch-panel-dismiss" in layers() and geometry(name).get("opened"))
                    command(pointer_probe)
                    wait_for("outside click closes " + name, lambda: namespace not in layers()
                             and "myarch-panel-dismiss" not in layers())
                ipc("launcher", "toggle")
                wait_for("launcher for outside click", lambda: "myarch-launcher" in layers())
                time.sleep(0.3)
                command(pointer_probe)
                wait_for("outside click closes launcher", lambda: "myarch-launcher" not in layers())
                print("Outside clicks closed every panel and launcher", flush=True)
                if os.environ.get("MYARCH_TEST_POINTER_COORDS"):
                    def click_button(name):
                        point = json.loads(ipc("geometryTest", "panelButton", name))
                        command(pointer_probe, *(str(round(value)) for value in point))

                    click_button("wifi")
                    wait_for("Wi-Fi opened by pointer", lambda: geometry("wifi").get("opened"))
                    click_button("bluetooth")
                    wait_for("Bluetooth replaced Wi-Fi with one click",
                             lambda: geometry("bluetooth").get("opened") and PANELS["wifi"] not in layers())
                    click_button("bluetooth")
                    wait_for("same button closes Bluetooth",
                             lambda: PANELS["bluetooth"] not in layers() and "myarch-panel-dismiss" not in layers())
                    ipc("launcher", "toggle")
                    wait_for("launcher opened before pointer handoff", lambda: geometry("launcher").get("opened"))
                    click_button("wifi")
                    try:
                        wait_for("Wi-Fi replaced the launcher with one click",
                                 lambda: geometry("wifi").get("opened") and "myarch-launcher" not in layers())
                    except RuntimeError:
                        print("Pointer handoff state", geometry("wifi"), geometry("launcher"), sorted(layers()), flush=True)
                        raise
                    command(pointer_probe)
                    wait_for("outside click after direct handoff", lambda: "myarch-panel-dismiss" not in layers())
                    print("One-click Wi-Fi, Bluetooth and launcher handoffs passed", flush=True)
            if notification_fixture:
                assert not json.loads(ipc("notifications", "status"))["enabled"]
                assert ipc("notifications", "enable") == "true"
                wait_for("notification server", lambda: json.loads(ipc("notifications", "status"))["historyReady"])
                reply = command("busctl", "--user", "call", "org.freedesktop.Notifications",
                                "/org/freedesktop/Notifications", "org.freedesktop.Notifications",
                                "Notify", "susssasa{sv}i", "Fixture", "0", "", "Synthetic notification",
                                "Private session", "0", "0", "0")
                notification_id = reply.split()[1]
                banner = wait_for("notification banner", lambda: layers().get("myarch-notification-banner"))
                assert 0 < banner["h"] < 75, banner
                wait_for("notification count", lambda: json.loads(ipc("notifications", "status"))["count"] == 1)
                ipc("geometryTest", "reloadShell")
                wait_for("notification retained after shell reload", lambda:
                         json.loads(ipc("notifications", "status"))["count"] == 1 and
                         json.loads(ipc("notifications", "status"))["historyReady"])
                command("busctl", "--user", "call", "org.freedesktop.Notifications",
                        "/org/freedesktop/Notifications", "org.freedesktop.Notifications",
                        "CloseNotification", "u", notification_id)
                wait_for("notification history", lambda: json.loads(ipc("notifications", "status"))["historyCount"] == 1)
                ipc("notifications", "showHistory")
                wait_for("keyboard history panel", lambda: json.loads(ipc("geometryTest", "notificationView"))["history"])
                ipc("notifications", "keyboard")
                wait_for("keyboard notification panel closed", lambda: not json.loads(ipc("geometryTest", "notificationView"))["visible"])
                ipc("notifications", "toggleQuiet")
                wait_for("keyboard quiet enabled", lambda: json.loads(ipc("notifications", "status"))["quiet"])
                ipc("notifications", "toggleQuiet")
                wait_for("keyboard quiet disabled", lambda: not json.loads(ipc("notifications", "status"))["quiet"])
                fixture_window = start(["foot", "--title", "Private notification fixture", "/bin/sleep", "120"],
                                       "notification-window", env)
                wait_for("private focused window", lambda: json.loads(command("hyprctl", "-j", "activewindow")).get("pid") == fixture_window.pid)
                command("hyprctl", "eval", 'hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized" }))')
                wait_for("private maximized window", lambda: json.loads(command("hyprctl", "-j", "activewindow")).get("fullscreen") == 1)
                wait_for("maximized context", lambda: json.loads(ipc("notifications", "status"))["fullscreen"] is False)
                reply = command("busctl", "--user", "call", "org.freedesktop.Notifications",
                                "/org/freedesktop/Notifications", "org.freedesktop.Notifications",
                                "Notify", "susssasa{sv}i", "Fixture", "0", "", "Maximized notice",
                                "Private session", "0", "0", "0")
                maximized_id = reply.split()[1]
                wait_for("maximized notification banner", lambda: json.loads(ipc("notifications", "status"))["banner"])
                command("busctl", "--user", "call", "org.freedesktop.Notifications",
                        "/org/freedesktop/Notifications", "org.freedesktop.Notifications",
                        "CloseNotification", "u", maximized_id)
                wait_for("maximized notification history", lambda: json.loads(ipc("notifications", "status"))["historyCount"] == 2)
                command("hyprctl", "eval", 'hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized" }))')
                wait_for("private restored window", lambda: json.loads(command("hyprctl", "-j", "activewindow")).get("fullscreen") == 0)
                command("hyprctl", "eval", 'hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen" }))')
                wait_for("private fullscreen window", lambda: json.loads(command("hyprctl", "-j", "activewindow")).get("fullscreen", 0) & 2)
                wait_for("fullscreen context", lambda: json.loads(ipc("notifications", "status"))["fullscreen"] is True)
                command("busctl", "--user", "call", "org.freedesktop.Notifications",
                        "/org/freedesktop/Notifications", "org.freedesktop.Notifications",
                        "Notify", "susssasa{sv}i", "Fixture", "0", "", "Fullscreen notice",
                        "Private session", "0", "0", "0")
                wait_for("fullscreen notification history", lambda: json.loads(ipc("notifications", "status"))["historyCount"] == 3)
                assert not json.loads(ipc("notifications", "status"))["banner"]
                stop(fixture_window)
                wait_for("fullscreen context cleared", lambda: json.loads(ipc("notifications", "status"))["fullscreen"] is False)
                print("private D-Bus notification, reload, maximized, fullscreen and history passed", flush=True)
            ipc("geometryTest", "setPower")
            wait_for("screen saver", lambda: "myarch-saver" in layers())
            ipc("geometryTest", "stopSaver")
            wait_for("screen saver close", lambda: "myarch-saver" not in layers())
            assert ipc("panel", "toggle", "resources") == "true"
            wait_for("private resource sample", lambda: next(
                (state for state in [json.loads(ipc("geometryTest", "resources"))]
                 if state.get("visible") and state.get("running") and state.get("cpu") == 24
                 and state.get("processes") == 1), None))
            assert ipc("panel", "toggle", "resources") == "true"
            wait_for("private sampler stopped", lambda: not json.loads(ipc("geometryTest", "resources"))["running"])
            assert ipc("panel", "toggle", "resources") == "true"
            wait_for("private sampler reopened", lambda: json.loads(ipc("geometryTest", "resources")).get("cpu") == 24)
            assert ipc("panel", "toggle", "resources") == "true"
            print("resource sampler started, stopped and reopened with synthetic data", flush=True)
            wait_for("media key socket", (base / "runtime" / f"myarch-level-{child_socket.name}.sock").is_socket)
            helper = visual / "hyprland/level_control.py"
            for action, value in (("volume-up", 100), ("volume-down", 0)):
                ipc("geometryTest", "setAudio", str(value))
                ipc("geometryTest", "hideOsd")
                command("python3", "-S", str(helper), action)
                state = json.loads(ipc("geometryTest", "osd"))
                assert state["showing"] and not state["brightness"] and state["percentage"] == value, state
            ipc("geometryTest", "setAudioAvailable", "false")
            ipc("geometryTest", "hideOsd")
            command("python3", "-S", str(helper), "volume-up")
            state = json.loads(ipc("geometryTest", "osd"))
            assert state["showing"] and state["error"], state
            ipc("geometryTest", "setAudioAvailable", "true")
            for action, value in (("brightness-up", 100), ("brightness-down", 0)):
                (base / "runtime/fake-brightness").write_text(str(value))
                ipc("geometryTest", "hideOsd")
                command("python3", "-S", str(helper), action)
                wait_for("brightness OSD at boundary", lambda: next(
                    (state for state in [json.loads(ipc("geometryTest", "osd"))]
                     if state["showing"] and state["brightness"] and state["percentage"] == value), None))
            (base / "runtime/fake-brightness").unlink()
            ipc("geometryTest", "resetEvents")
            print("shortcut IPC showed unchanged volume and brightness boundaries", flush=True)
            assert ipc("geometryTest", "brightnessRead") == "true"
            read = wait_for("brightness read", lambda: next(
                (v for v in [json.loads(ipc("geometryTest", "brightnessState"))]
                 if v.get("percent") == 70 and not v.get("running")), None))
            assert read["events"] == 0, read
            assert ipc("geometryTest", "brightnessSet", "-1") == "false"
            assert ipc("geometryTest", "brightnessSet", "80") == "true"
            assert ipc("geometryTest", "brightnessSet", "60") == "true"
            assert ipc("geometryTest", "brightnessAdjust", "5") == "true"
            adjusted = wait_for("queued brightness changes", lambda: next(
                (v for v in [json.loads(ipc("geometryTest", "brightnessState"))]
                 if v.get("percent") == 65 and not v.get("running") and not v.get("queued")), None))
            assert adjusted["events"] == 1, adjusted
            failure = base / "runtime/fake-brightness-fail"
            failure.touch()
            assert ipc("geometryTest", "brightnessSet", "55") == "true"
            failed = wait_for("failed brightness write", lambda: next(
                (v for v in [json.loads(ipc("geometryTest", "brightnessState"))]
                 if v.get("error") == "write-failed" and not v.get("running")), None))
            assert failed["percent"] == 65, failed
            failure.unlink()
            assert ipc("geometryTest", "brightnessSet", "75") == "true"
            wait_for("brightness retry", lambda: next(
                (v for v in [json.loads(ipc("geometryTest", "brightnessState"))]
                 if v.get("percent") == 75 and not v.get("error") and not v.get("running")), None))
            print("brightness read, queue, failure and retry passed with private fake device", flush=True)
            original, = monitors()
            assert command("hyprctl", "output", "create", "headless", "eDP-PROBE") == "ok"
            wait_for("headless output", lambda: "eDP-PROBE" in monitors())
            assert command("hyprctl", "eval", 'hl.monitor({ output = "eDP-PROBE", mode = "1920x1080@60", position = "0x0", scale = 1 })') == "ok"
            def wallpapers_on_both_outputs():
                outputs = layers_by_output()
                return set(outputs) == {original, "eDP-PROBE"} and all(
                    "myarch-wallpaper" in layers for layers in outputs.values())

            wait_for("wallpaper on both outputs", wallpapers_on_both_outputs)
            if multimedia_root:
                ipc("geometryTest", "setWallpaper", fixture_video.as_uri())
                wait_for("video on both outputs", lambda: json.loads(ipc("geometryTest", "playingWallpapers"))
                         == sorted([original, "eDP-PROBE"]))
            assert ipc("panel", "toggle", "calendar") == "true"
            wait_for("calendar on retiring output", lambda: PANELS["calendar"] in layers_by_output().get(original, {}))
            assert command("hyprctl", "output", "remove", original) == "ok"
            def retired_output_is_clear():
                outputs = layers_by_output()
                if set(outputs) != {"eDP-PROBE"}:
                    return False
                remaining = outputs["eDP-PROBE"]
                return ({"myarch-straight-bar", "myarch-wallpaper"} <= remaining.keys()
                        and PANELS["calendar"] not in remaining and "myarch-panel-dismiss" not in remaining)

            wait_for("bar and wallpaper on surviving output", retired_output_is_clear)
            if multimedia_root:
                wait_for("video continues on surviving output", lambda: json.loads(ipc("geometryTest", "playingWallpapers"))
                         == ["eDP-PROBE"] and not json.loads(ipc("geometryTest", "videoStatus"))["muted"])
                ipc("geometryTest", "setWallpaper", "")
            print("Retired output released its panel and backdrop; surviving output kept bar and wallpaper", flush=True)
            initial = monitors()["eDP-PROBE"]
            assert ipc("panel", "toggle", "clipboard") == "true"
            wait_for("private image preview", lambda: ipc("geometryTest", "clipboardPreview") == "true")
            assert ipc("panel", "toggle", "clipboard") == "true"
            print("private clipboard PNG preview loaded", flush=True)
            launcher_size = None
            for scale in (1, 1.25, 1.5, 2):
                wait_for("monitor scale control", lambda: ipc("geometryTest", "requestScale", "eDP-PROBE", str(scale)) == "true")
                output = wait_for("output scale", lambda: next(
                    (m for m in [monitors()["eDP-PROBE"]] if abs(m["scale"] - scale) < 0.001), None))
                assert (output["width"], output["height"], output["transform"]) == (
                    initial["width"], initial["height"], initial["transform"]), (scale, output)
                width, height = round(output["width"] / scale), round(output["height"] / scale)
                state = wait_for("Qt screen geometry", lambda: next(
                    (g for g in [geometry("monitor")]
                     if g.get("screenWidth") == width and g.get("screenHeight") == height), None))
                assert state["screenRatio"] > 0 and state["windowRatio"] > 0, (scale, state)
                bar = layers()["myarch-straight-bar"]
                assert (bar["x"], bar["y"], bar["w"], bar["h"]) == (10, 10, width - 20, 34), (scale, bar)
                assert output["reserved"][1] == 44, (scale, output)
                assert abs(state["windowRatio"] - scale) < 0.01, (scale, state)
                assert "myarch-workspace-preview" not in layers()

                monitor_ratio = None
                monitor_size = None
                for name, namespace in PANELS.items():
                    assert ipc("panel", "toggle", name) == "true", name
                    layer = wait_for(namespace, lambda: layers().get(namespace))
                    capture_dir = os.environ.get("MYARCH_CAPTURE_DIR")
                    if capture_dir and scale == 1.5 and name in ("archMenu", "session", "resources", "shortcuts", "energy"):
                        if name == "resources":
                            wait_for("resource fixture", lambda: json.loads(ipc("geometryTest", "resources")).get("cpu") == 24)
                        time.sleep(0.3)
                        region = f'{layer["x"]},{layer["y"]} {layer["w"]}x{layer["h"]}'
                        command("grim", "-g", region, str(Path(capture_dir) / f"{name}.png"))
                        if name == "archMenu":
                            ipc("geometryTest", "menuSystem")
                            time.sleep(0.2)
                            command("grim", "-g", region, str(Path(capture_dir) / "archMenu-system.png"))
                    g = geometry(name)
                    assert 8 <= layer["x"] and 52 <= layer["y"], (scale, name, layer)
                    assert (layer["x"] + layer["w"] <= width - 8
                            and layer["y"] + layer["h"] <= height - 8), (scale, name, layer)
                    assert g["panelWidth"] <= g["width"] and g["panelHeight"] <= g["height"], (scale, name, g)
                    opened = wait_for("panel fractional ratio", lambda: next(
                        (item for item in [geometry(name)]
                         if abs(item.get("surfaceRatio", 0) - scale) < 0.01), None))
                    if name == "energy":
                        assert layer["w"] == 384 and 0 < layer["h"] < 326, (scale, layer)
                    if name == "resources":
                        assert layer["y"] == 52, (scale, layer)
                        assert abs(layer["x"] + layer["w"] / 2 - g["resourceCenterX"]) <= 2, (scale, layer, g)
                    if name == "clipboard":
                        assert (layer["w"], layer["h"]) == (
                            min(768, width - 16, max(360, int((width - 16) * .8))),
                            min(500, height - 60, max(320, int((height - 60) * .76)))), (scale, layer)
                        assert abs(layer["x"] + layer["w"] / 2 - width / 2) <= 1, (scale, layer)
                        assert abs(layer["y"] + layer["h"] / 2 - (height + 44) / 2) <= 1, (scale, layer)
                    if name == "monitor":
                        opened = wait_for("monitor height to settle", lambda: next(
                            (item for item in [geometry(name)]
                             if item.get("height") == min(item.get("monitorPreferredHeight", 0), height - 60)), None))
                        layer = layers()[namespace]
                        if scale == 1:
                            before = (layer["address"], layer["w"], layer["h"])
                            assert ipc("geometryTest", "draftScale", "1.25") == "true"
                            time.sleep(0.25)
                            pending_layer = layers()[namespace]
                            assert geometry(name)["monitorPending"]
                            assert (pending_layer["address"], pending_layer["w"], pending_layer["h"]) == before
                            ipc("geometryTest", "discardScale")
                            time.sleep(0.25)
                            clean_layer = layers()[namespace]
                            assert not geometry(name)["monitorPending"]
                            assert (clean_layer["address"], clean_layer["w"], clean_layer["h"]) == before
                            assert monitors()["eDP-PROBE"]["scale"] == 1
                            print("monitor draft and discard kept the same layer and size", flush=True)
                    if name == "monitor":
                        monitor_ratio = opened["surfaceRatio"]
                        monitor_size = (layer["w"], layer["h"])
                    ipc("panel", "toggle", name)
                    wait_for("panel close", lambda: namespace not in layers())
                ipc("launcher", "toggle")
                layer = wait_for("launcher", lambda: layers().get("myarch-launcher"))
                g = geometry("launcher")
                assert layer["w"] == width and layer["h"] == height, (scale, layer)
                assert 8 <= g["panelX"] and 52 <= g["panelY"], (scale, g)
                assert g["panelX"] + g["panelWidth"] <= width - 8 and g["panelY"] + g["panelHeight"] <= height - 8, (scale, g)
                launcher_state = wait_for("launcher fractional ratio", lambda: next(
                    (item for item in [geometry("launcher")]
                     if abs(item.get("surfaceRatio", 0) - scale) < 0.01 and item.get("launcherStatus") == ""), None))
                if scale == 1:
                    launcher_size = (launcher_state["panelWidth"], launcher_state["panelHeight"])
                else:
                    assert (launcher_state["panelWidth"], launcher_state["panelHeight"]) == launcher_size, (scale, launcher_state)
                ipc("launcher", "toggle")
                wait_for("launcher close", lambda: "myarch-launcher" not in layers())
                print(f"scale={scale:g} logical={width}x{height} screenRatio={state['screenRatio']} "
                      f"windowRatio={state['windowRatio']} monitorRatio={monitor_ratio} monitorSize={monitor_size} "
                      f"panels={len(PANELS)} launcher=ok", flush=True)
            # A third-party layer can change the usable area while a MyArch panel is open.
            reserve_fixture = base / "reserve.qml"
            reserve_fixture.write_text("""import Quickshell
import Quickshell.Wayland
ShellRoot {
    PanelWindow {
        anchors { top: true; left: true; right: true }
        implicitHeight: 36
        exclusiveZone: 36
        WlrLayershell.namespace: "fixture-top-reserve"
    }
    PanelWindow {
        anchors { top: true; bottom: true; right: true }
        implicitWidth: 180
        exclusiveZone: 180
        WlrLayershell.namespace: "fixture-side-reserve"
    }
}
""")
            assert ipc("panel", "toggle", "clipboard") == "true"
            original_clipboard = wait_for("clipboard before added reservations", lambda: layers().get(PANELS["clipboard"]))
            reserve_process = start(["quickshell", "-n", "-p", str(reserve_fixture)], "work-area-reserve", env)
            wait_for("external top and right reservations", lambda:
                     monitors()["eDP-PROBE"]["reserved"] == [0, 80, 180, 0])

            def fitted_clipboard():
                layer = layers().get(PANELS["clipboard"])
                if layer and layer["address"] == original_clipboard["address"]:
                    if (layer["w"] < original_clipboard["w"] and layer["y"] >= 88
                            and layer["x"] + layer["w"] <= width - 188):
                        return layer
                return None

            wait_for("open clipboard fits external work area", fitted_clipboard)
            stop(reserve_process)
            def restored_clipboard():
                layer = layers().get(PANELS["clipboard"])
                return layer and all(layer[key] == original_clipboard[key] for key in ("address", "x", "y", "w", "h"))

            wait_for("open clipboard returns to original work area", restored_clipboard)
            assert ipc("panel", "toggle", "clipboard") == "true"
            print("Existing panel fitted an external top and side layer and restored its previous size", flush=True)

            assert command("hyprctl", "output", "create", "headless", "MYARCH-ROTATED") == "ok"
            wait_for("second output", lambda: "MYARCH-ROTATED" in monitors())
            assert command("hyprctl", "eval", 'hl.monitor({ output = "MYARCH-ROTATED", mode = "1920x1080@60", position = "1920x0", scale = 1, transform = 1 })') == "ok"
            before = wait_for("rotated output", lambda: next(
                (m for m in [monitors()["MYARCH-ROTATED"]] if m["transform"] == 1 and m["x"] == 1920), None))
            wait_for("second output control", lambda: ipc("geometryTest", "requestScale", "MYARCH-ROTATED", "1.25") == "true")
            after = wait_for("rotated output scale", lambda: next(
                (m for m in [monitors()["MYARCH-ROTATED"]] if abs(m["scale"] - 1.25) < 0.001), None))
            fields = ("width", "height", "x", "y", "transform")
            assert tuple(before[key] for key in fields) == tuple(after[key] for key in fields), (before, after)
            print("scale change preserved mode, position and rotation on second output", flush=True)
            shell_log = (base / "shell.log").read_text(errors="replace")
            assert 'Binding loop detected for property "panelHeight"' not in shell_log
            assert "Cannot read property 'name' of null" not in shell_log
            if shutil.which("swaylock"):
                # This is the disposable compositor's last operation. Never use the host socket.
                assert (base / "runtime" / env["WAYLAND_DISPLAY"]).is_socket()
                assert not Path(env["WAYLAND_DISPLAY"]).is_absolute()
                subprocess.run(["/usr/bin/python3", str(visual / "straight-bar/power.py"), "lock"],
                               env=env, check=True, timeout=6, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                print("Private Wayland lock acquired on two outputs", flush=True)
        except Exception:
            for name in ("labwc", "hyprland", "shell"):
                log = base / f"{name}.log"
                if log.exists():
                    print(f"{name}:\n" + log.read_text(errors="replace")[-1800:].replace(str(base), "[private]"))
            raise


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--labwc-root", type=Path, required=True)
    parser.add_argument("--notification-fixture", action="store_true",
                        help="start a private D-Bus and verify notification delivery")
    parser.add_argument("--launcher-fixture", action="store_true",
                        help="use a disposable XDG catalog and verify keyboard activation")
    from probe_args import parse_options
    options = parse_options(parser)
    run(options.labwc_root.resolve(), options.render_node.resolve(), options.notification_fixture, options.launcher_fixture)
