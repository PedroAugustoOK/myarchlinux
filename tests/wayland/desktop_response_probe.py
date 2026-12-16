"""Measure mapping and workspace events in a private nested Hyprland session."""

import argparse
from contextlib import ExitStack
import json
import os
from pathlib import Path
import signal
import socket
import subprocess
import tempfile
import time

from hyprland_layers_probe import stop, wait_for


ROOT = Path(__file__).resolve().parents[2]


def run(labwc_root, profile, trials, recorder=None, capture=None,
        quickshell=Path("/usr/bin/quickshell"), require_matched_qt=False, panels_only=False, *, render_node):
    with tempfile.TemporaryDirectory(prefix="dr-", dir="/tmp") as temporary, ExitStack() as cleanup:
        base = Path(temporary)
        dirs = {key: base / name for key, name in {
            "HOME": "home", "XDG_RUNTIME_DIR": "run", "XDG_CONFIG_HOME": "config",
            "XDG_CACHE_HOME": "cache", "XDG_DATA_HOME": "data", "XDG_STATE_HOME": "state",
        }.items()}
        for path in dirs.values():
            path.mkdir(mode=0o700)
        runtime = dirs["XDG_RUNTIME_DIR"]
        env = {
            "PATH": "/usr/bin:/bin", "LANG": "C.UTF-8", **{k: str(v) for k, v in dirs.items()},
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={runtime}/private-bus",
            "DBUS_SYSTEM_BUS_ADDRESS": f"unix:path={runtime}/no-system-bus",
            "HYPRLAND_NO_SD_VARS": "1", "HYPRLAND_NO_RT": "1",
            "GSETTINGS_BACKEND": "memory", "XDG_CURRENT_DESKTOP": "Hyprland",
            "MYARCH_POWER": "disabled", "MYARCH_NOTIFICATIONS": "off",
        }
        qml_imports = quickshell.parent.parent / "lib/qt6/qml"
        if qml_imports.is_dir():
            env["QML_IMPORT_PATH"] = str(qml_imports)
        active_groups = set()

        def start(args, name, process_env):
            with (base / f"{name}.log").open("ab") as output:
                process = subprocess.Popen(args, env=process_env, stdout=output, stderr=subprocess.STDOUT,
                                           start_new_session=True)
            active_groups.add(process)
            cleanup.callback(stop_group, process)
            return process

        def command(*args):
            return subprocess.check_output(args, env=env, text=True, timeout=5).strip()

        def stop_group(process):
            if process not in active_groups:
                return
            active_groups.remove(process)
            try:
                os.killpg(process.pid, signal.SIGTERM)
            except ProcessLookupError:
                return
            stop(process)

        def event_path(excluding=None):
            return next((p for p in runtime.glob("wayland-*") if p.is_socket() and p != excluding), None)

        if not panels_only:
            # App launches may activate session services. The IPC-only workload
            # uses no bus services and can avoid activating private portal mounts.
            start(["dbus-daemon", "--session", "--nofork",
                   f"--address={env['DBUS_SESSION_BUS_ADDRESS']}"], "dbus", env)
        start([str(labwc_root / "usr/bin/labwc")], "parent", {
            **env, "LD_LIBRARY_PATH": str(labwc_root / "usr/lib"), "WLR_BACKENDS": "headless",
            "WLR_HEADLESS_OUTPUTS": "1", "WLR_RENDERER": "gles2",
            "WLR_RENDER_DRM_DEVICE": str(render_node),
        })
        parent = wait_for("private parent output", event_path)
        config = base / "hyprland.lua"
        animations = ROOT / "experiments/visual/hyprland/defaults/animations.lua"
        config.write_text(f'dofile("{animations}")\nhl.config({{ xwayland = {{ enabled = false }} }})\n')
        start(["Hyprland", "-c", str(config)], "hyprland", {**env, "WAYLAND_DISPLAY": parent.name})
        child = wait_for("private Hyprland output", lambda: event_path(parent))
        events = wait_for("private Hyprland events", lambda: next(
            (p for p in runtime.glob("hypr/*/.socket2.sock") if p.is_socket()), None))
        env.update(WAYLAND_DISPLAY=child.name, HYPRLAND_INSTANCE_SIGNATURE=events.parent.name)
        shell = ROOT / "experiments/visual/straight-bar/shell.qml"
        start([quickshell, "-n", "-p", str(shell)], "shell", env)
        ipc = (quickshell, "ipc", "-p", str(shell), "call")
        wait_for("private shell IPC", lambda: command(quickshell, "ipc", "-p", str(shell), "show"))
        if require_matched_qt:
            if "was built against Qt" in (base / "shell.log").read_text():
                raise RuntimeError("Quickshell warned of a Qt build/runtime mismatch")
            print("Private shell loaded without a Qt build/runtime warning.", flush=True)

        def measure(event, trigger):
            with socket.socket(socket.AF_UNIX) as stream:
                stream.settimeout(8)
                stream.connect(str(events))
                with stream.makefile("rb") as messages:
                    start_ns = time.monotonic_ns()
                    process = trigger()
                    for line in messages:
                        if line.startswith(event):
                            return (time.monotonic_ns() - start_ns) / 1e6, process
            raise RuntimeError(f"Private socket closed before {event!r}")

        def mapped_window(args, name):
            ms, process = measure(b"openwindow>>", lambda: start(args, name, env))
            stop_group(process)
            wait_for(f"{name} to close", lambda: not json.loads(command("hyprctl", "-j", "clients")))
            return ms

        apps = {
            "foot": ["foot", "/usr/bin/sleep", "10"],
            "nautilus": ["nautilus", "--new-window", str(dirs["HOME"])],
            "helium": ["helium-browser", "--ozone-platform=wayland", "--no-first-run",
                       "--no-default-browser-check", "--disable-background-networking", "about:blank"],
        }
        command("hyprctl", "eval", 'hl.dispatch(hl.dsp.focus({ workspace = "1" }))')
        if panels_only:
            # Start with one warmup per panel. Alternate directly through the same
            # IPC route used by global shortcuts and let each transition settle.
            for trial in range(trials + 2):
                name = "wifi" if trial % 2 == 0 else "bluetooth"
                ms, _ = measure(f"openlayer>>myarch-{name}".encode(), lambda: command(
                    *ipc, "panel", "toggle", name))
                print(json.dumps({"profile": profile, "trial": trial - 2, "ms": {name: ms}}), flush=True)
                time.sleep(0.22)
            return
        if recorder:
            _, browser = measure(b"openwindow>>", lambda: start(apps["helium"], "helium", env))
            capture_process = start([str(recorder), "-c", "libx264", "-p", "preset=ultrafast",
                                     "-b", "0", "-f", str(capture)], "recorder", env)
            try:
                time.sleep(1)
                for _ in range(4):
                    command("hyprctl", "eval", 'hl.dispatch(hl.dsp.focus({ workspace = "2" }))')
                    time.sleep(0.65)
                    command("hyprctl", "eval", 'hl.dispatch(hl.dsp.focus({ workspace = "1" }))')
                    time.sleep(0.65)
                    command(*ipc, "panel", "toggle", "wifi")
                    time.sleep(0.65)
                    command(*ipc, "panel", "toggle", "bluetooth")
                    time.sleep(0.65)
                    command(*ipc, "panel", "toggle", "bluetooth")
                    time.sleep(0.65)
            finally:
                if capture_process.poll() is None:
                    capture_process.send_signal(signal.SIGINT)
                capture_process.wait(timeout=5)
                stop_group(browser)
            if capture_process.returncode or not capture.is_file():
                raise RuntimeError((base / "recorder.log").read_text(errors="replace").replace(str(base), "[private]"))
            return
        for trial in range(trials + 1):
            try:
                values = {name: mapped_window(args, name) for name, args in apps.items()}
                values["workspace"], _ = measure(b"workspacev2>>2,", lambda: command(
                    "hyprctl", "eval", 'hl.dispatch(hl.dsp.focus({ workspace = "2" }))'))
                command("hyprctl", "eval", 'hl.dispatch(hl.dsp.focus({ workspace = "1" }))')
                values["wifi"], _ = measure(b"openlayer>>myarch-wifi", lambda: command(
                    *ipc, "panel", "toggle", "wifi"))
                values["bluetooth"], _ = measure(b"openlayer>>myarch-bluetooth", lambda: command(
                    *ipc, "panel", "toggle", "bluetooth"))
                command(*ipc, "panel", "toggle", "bluetooth")
                time.sleep(0.2)
                print(json.dumps({"profile": profile, "trial": trial, "ms": values}), flush=True)
            except Exception:
                for name in ("foot", "nautilus", "helium", "shell", "hyprland"):
                    log = base / f"{name}.log"
                    if log.exists():
                        print(log.read_text(errors="replace")[-700:].replace(str(base), "[private]"))
                raise


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--labwc-root", type=Path, required=True)
    parser.add_argument("--trials", type=int, default=5)
    parser.add_argument("--profile", default="probe")
    parser.add_argument("--recorder", type=Path)
    parser.add_argument("--capture", type=Path)
    parser.add_argument("--quickshell", type=Path, default=Path("/usr/bin/quickshell"))
    parser.add_argument("--require-matched-qt", action="store_true")
    parser.add_argument("--panels-only", action="store_true", help="alternate Wi-Fi and Bluetooth instead of launching apps")
    from probe_args import parse_options
    args = parse_options(parser)
    if bool(args.recorder) != bool(args.capture) or (args.capture and args.capture.exists()):
        parser.error("--recorder and a new --capture file must be specified together")
    if args.panels_only and args.recorder:
        parser.error("--panels-only cannot be combined with --recorder")
    run(args.labwc_root, args.profile, args.trials, args.recorder, args.capture,
        args.quickshell.resolve(), args.require_matched_qt, args.panels_only, render_node=args.render_node)
