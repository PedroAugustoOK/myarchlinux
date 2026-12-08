#!/usr/bin/env python3
"""Open the experimental straight bar in a disposable nested Hyprland window."""

import argparse
from contextlib import ExitStack
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import time


PILOT = Path("/pilot")
RUNTIME = Path("/tmp/runtime")
PARENT_SOCKET = Path("/tmp/parent-wayland")
PROFILE = Path("/tmp/catalog")
CONFIG = Path("/tmp/hyprland.lua")
HYPRLAND_CONFIG = """\
hl.config({
    animations = { enabled = false },
    xwayland = { enabled = false },
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true }
})
hl.monitor({ output = "WAYLAND-1", mode = "preferred", position = "0x0", scale = 1 })
"""


def parent_socket():
    display = os.environ.get("WAYLAND_DISPLAY")
    if display:
        path = Path(display)
        if not path.is_absolute() and os.environ.get("XDG_RUNTIME_DIR"):
            path = Path(os.environ["XDG_RUNTIME_DIR"]) / path
        if path.is_absolute() and path.is_socket():
            return path
    raise RuntimeError("A local Wayland window is required. Run this from a terminal on the Omarchy desktop.")


def check_dependencies():
    programs = ("/usr/bin/unshare", "/usr/bin/bwrap", "/usr/bin/Hyprland",
                "/usr/bin/hyprctl", "/usr/bin/quickshell", "/usr/lib/qt6/bin/qml")
    missing = [program for program in programs if not os.access(program, os.X_OK)]
    if missing:
        raise RuntimeError("Missing pilot programs: " + ", ".join(missing))


def sandbox_command(socket, render_node, mode):
    source = Path(__file__).resolve().parent
    return [
        "/usr/bin/unshare", "--user", "--map-current-user", "--net", "/usr/bin/bwrap",
        "--die-with-parent", "--unshare-pid", "--unshare-ipc", "--unshare-uts",
        "--ro-bind", "/usr", "/usr",
        "--symlink", "usr/lib", "/lib",
        "--symlink", "usr/lib64", "/lib64",
        "--proc", "/proc", "--dev", "/dev", "--ro-bind", "/sys", "/sys",
        "--dev-bind", str(render_node), str(render_node),
        "--tmpfs", "/tmp", "--ro-bind-try", "/etc/fonts", "/etc/fonts",
        "--ro-bind", str(socket), str(PARENT_SOCKET),
        "--ro-bind", str(source), str(PILOT),
        "--clearenv", "--setenv", "PATH", "/usr/bin", "--setenv", "LANG", "C.UTF-8",
        "--setenv", "HOME", "/tmp/home", "--setenv", "XDG_RUNTIME_DIR", str(RUNTIME),
        "--setenv", "HYPRLAND_NO_SD_VARS", "1", "--setenv", "HYPRLAND_NO_RT", "1",
        "--setenv", "QS_DISABLE_FILE_WATCHER", "1", "--setenv", "QT_QPA_PLATFORM", "wayland",
        "--setenv", "QT_QUICK_BACKEND", "software",
        "--setenv", "DBUS_SESSION_BUS_ADDRESS", "unix:path=/tmp/runtime/no-session-bus",
        "--setenv", "DBUS_SYSTEM_BUS_ADDRESS", "unix:path=/tmp/runtime/no-system-bus",
        "/usr/bin/python3", str(PILOT / "run_nested_pilot.py"), mode,
    ]


def stop(process):
    if process.poll() is not None:
        return
    process.terminate()
    try:
        process.wait(timeout=3)
    except subprocess.TimeoutExpired:
        process.kill()
        process.wait()


def start(cleanup, argv, environment):
    child = subprocess.Popen(argv, env=environment)
    cleanup.callback(stop, child)
    return child


def wait_for(description, process, check):
    deadline = time.monotonic() + 12
    while time.monotonic() < deadline:
        if process.poll() is not None:
            raise RuntimeError(f"{process.args[0]} exited while waiting for {description}.")
        found = check()
        if found:
            return found
        time.sleep(0.05)
    raise RuntimeError(f"Timed out waiting for {description}.")


def nested_connection():
    display = next((path for path in RUNTIME.glob("wayland-*") if path.is_socket()), None)
    ipc = next((path for path in RUNTIME.glob("hypr/*/.socket.sock") if path.is_socket()), None)
    if display and ipc:
        return display.name, ipc.parent.name


def compositor_state(topic, environment):
    try:
        result = subprocess.run(["/usr/bin/hyprctl", "-j", topic], env=environment,
                                capture_output=True, text=True, timeout=2)
    except subprocess.TimeoutExpired:
        return None
    return json.loads(result.stdout) if result.returncode == 0 else None


def bar_ready(environment):
    layers = compositor_state("layers", environment) or {}
    return any(layer["namespace"] == "myarch-straight-bar"
               for output, screen in layers.items() if output.startswith("WAYLAND-")
               for level in screen["levels"].values() for layer in level)


def has_nested_output(environment):
    outputs = compositor_state("monitors", environment)
    if outputs is None:
        return None
    return any(output["name"].startswith("WAYLAND-") for output in outputs)


def write_sample_catalog():
    applications = PROFILE / "user" / "applications"
    applications.mkdir(parents=True)
    (PROFILE / "system").mkdir()
    (applications / "myarch-pilot.desktop").write_text(
        "[Desktop Entry]\nType=Application\nName=MyArch Demo\n"
        "Exec=/usr/lib/qt6/bin/qml /pilot/fixtures/pilot-demo.qml\nTerminal=false\n",
        encoding="utf-8",
    )


def sandbox_main(mode):
    if not PARENT_SOCKET.is_socket():
        raise RuntimeError("The parent Wayland socket is unavailable.")
    RUNTIME.mkdir(mode=0o700)
    Path(os.environ["HOME"]).mkdir(mode=0o700)
    try:
        import gi

        gi.require_version("GioUnix", "2.0")
    except (ImportError, ValueError) as error:
        raise RuntimeError("The pilot needs Python PyGObject and the GioUnix namespace.") from error
    if mode == "check":
        print("Pilot prerequisites passed. Run again without --check to open the nested window.")
        return 0

    CONFIG.write_text(HYPRLAND_CONFIG, encoding="utf-8")
    write_sample_catalog()
    with ExitStack() as cleanup:
        compositor = start(cleanup, ["/usr/bin/Hyprland", "-c", str(CONFIG)],
                           {**os.environ, "WAYLAND_DISPLAY": str(PARENT_SOCKET)})
        display, signature = wait_for("the nested Wayland and Hyprland sockets", compositor, nested_connection)
        environment = {**os.environ, "WAYLAND_DISPLAY": display,
                       "HYPRLAND_INSTANCE_SIGNATURE": signature,
                       "MYARCH_LAUNCHER_TEST_PROFILE": str(PROFILE)}
        wait_for("the nested Wayland output", compositor, lambda: has_nested_output(environment))
        shell = start(cleanup, ["/usr/bin/quickshell", "-n", "-p", str(PILOT / "shell.qml")], environment)
        wait_for("the MyArch bar", shell, lambda: bar_ready(environment))
        print("MyArch pilot is ready. Click the Arch logo and search for MyArch Demo.", flush=True)
        print("Close the nested window or press Ctrl+C in this terminal to end the pilot.", flush=True)
        while compositor.poll() is None and shell.poll() is None:
            if has_nested_output(environment) is False:
                # Hyprland can keep a headless fallback after the parent closes the window.
                return 0
            time.sleep(0.5)
        if compositor.poll() is None:
            raise RuntimeError(f"Quickshell exited with status {shell.returncode}.")
        return 0 if compositor.returncode in (0, -signal.SIGTERM) else 1


def main():
    if Path(__file__).resolve().parent == PILOT:
        return sandbox_main(sys.argv[1])
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="check prerequisites without opening a window")
    parser.add_argument("--render-node", type=Path, default=Path("/dev/dri/renderD128"))
    options = parser.parse_args()
    socket = parent_socket()
    check_dependencies()
    node = options.render_node.resolve()
    if node.parent != Path("/dev/dri") or not node.name.startswith("renderD") or not node.is_char_device():
        raise RuntimeError(f"Invalid render node: {node}. Select a /dev/dri/renderD* device with --render-node.")
    mode = "check" if options.check else "run"
    return subprocess.call(sandbox_command(socket, node, mode))


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        sys.exit(130)
    except (OSError, RuntimeError, subprocess.TimeoutExpired) as error:
        print(f"MyArch pilot: {error}", file=sys.stderr)
        sys.exit(1)
