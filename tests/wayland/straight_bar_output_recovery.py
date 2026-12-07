"""Exercise launcher IPC during output removal in a disposable Wayland session."""

import argparse
from contextlib import ExitStack
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time


SANDBOX_SCRIPT = Path("/output-recovery-probe.py")
BAR = "myarch-straight-bar"
ARCH_MENU = "myarch-arch-menu"
LAUNCHER = "myarch-launcher"
SECOND_OUTPUT = "MYARCH-OUTPUT-PROBE"
DUPLICATE_HANDLER = "another handler is registered for target launcher"


def stop(process):
    if process.poll() is None:
        process.terminate()
        try:
            process.wait(timeout=2)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()


def start(cleanup, command, name, env=None):
    with (Path("/logs") / f"{name}.log").open("wb") as output:
        process = subprocess.Popen(command, env=env, stdout=output, stderr=subprocess.STDOUT)
    cleanup.callback(stop, process)
    return process


def wait_for(description, check):
    deadline = time.monotonic() + 6
    last_error = None
    while time.monotonic() < deadline:
        try:
            if result := check():
                return result
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired) as error:
            last_error = error
        time.sleep(0.04)
    raise RuntimeError(f"Timed out waiting for {description}") from last_error


def command(*args):
    return subprocess.check_output(args, text=True, timeout=4).strip()


def monitors():
    return {output["name"]: output for output in json.loads(command("hyprctl", "-j", "monitors"))}


def layer_outputs(namespace):
    return [
        output for output, screen in json.loads(command("hyprctl", "-j", "layers")).items()
        for level in screen["levels"].values() for layer in level if layer["namespace"] == namespace
    ]


def run_probe(labwc, render_node):
    runtime = Path(os.environ["XDG_RUNTIME_DIR"])
    runtime.mkdir(mode=0o700)
    Path(os.environ["HOME"]).mkdir(mode=0o700)
    config = Path("/tmp/compositor-config")
    config.mkdir()
    (config / "rc.xml").write_text("<labwc_config><core><xwayland>no</xwayland></core></labwc_config>\n")
    hyprland_config = config / "hyprland.lua"
    hyprland_config.write_text(
        'hl.config({ animations = { enabled = false }, xwayland = { enabled = false } })\n'
        'hl.monitor({ output = "WAYLAND-1", mode = "preferred", position = "0x0", scale = 1 })\n'
    )

    with ExitStack() as cleanup:
        start(cleanup, [labwc, "-C", str(config)], "labwc", env={
            **os.environ, "WLR_BACKENDS": "headless", "WLR_RENDERER": "gles2",
            "WLR_RENDER_DRM_DEVICE": render_node,
        })
        parent_socket = wait_for("Labwc socket", lambda: next(
            (entry for entry in runtime.glob("wayland-*") if entry.is_socket()), None
        ))
        start(cleanup, ["Hyprland", "-c", str(hyprland_config)], "hyprland", env={
            **os.environ, "WAYLAND_DISPLAY": parent_socket.name,
        })
        child_socket = wait_for("nested Wayland socket", lambda: next(
            (entry for entry in runtime.glob("wayland-*") if entry != parent_socket and entry.is_socket()), None
        ))
        signature_socket = wait_for("private Hyprland IPC", lambda: next(
            (entry for entry in runtime.glob("hypr/*/.socket.sock") if entry.is_socket()), None
        ))
        os.environ["WAYLAND_DISPLAY"] = child_socket.name
        os.environ["HYPRLAND_INSTANCE_SIGNATURE"] = signature_socket.parent.name
        original, = wait_for("original output", monitors)
        assert monitors()[original]["reserved"] == [0, 0, 0, 0], "Initial reservation"

        host = start(cleanup, ["quickshell", "--no-color", "-n", "-p", "/lab/shell.qml"], "quickshell")
        wait_for("bar on original output", lambda: layer_outputs(BAR) == [original])
        assert monitors()[original]["reserved"] == [0, 26, 0, 0], "Original bar reservation"
        ipc = ["quickshell", "ipc", "--pid", str(host.pid)]
        wait_for("launcher IPC registration", lambda: "target launcher" in command(*ipc, "show"))
        assert command("hyprctl", "output", "create", "headless", SECOND_OUTPUT) == "ok"
        wait_for("two outputs", lambda: set(monitors()) == {original, SECOND_OUTPUT})
        assert layer_outputs(BAR) == [original], "One bar before removal"
        assert monitors()[SECOND_OUTPUT]["reserved"] == [0, 0, 0, 0], "Unused output reservation"

        assert command(*ipc, "call", "panel", "toggle", "archMenu") == "true"
        wait_for("menu on original output", lambda: layer_outputs(ARCH_MENU) == [original])
        command(*ipc, "call", "launcher", "toggle")
        wait_for("launcher replaces menu on original output", lambda: layer_outputs(LAUNCHER) == [original]
                 and not layer_outputs(ARCH_MENU))
        assert command("hyprctl", "output", "remove", original) == "ok"
        wait_for("original output removal", lambda: set(monitors()) == {SECOND_OUTPUT})
        wait_for("bar on replacement output", lambda: layer_outputs(BAR) == [SECOND_OUTPUT])
        assert not layer_outputs(LAUNCHER), "Launcher closed on output removal"
        assert monitors()[SECOND_OUTPUT]["reserved"] == [0, 26, 0, 0], "Replacement bar reservation"
        assert command(*ipc, "show").splitlines().count("target launcher") == 1

        assert command(*ipc, "call", "panel", "toggle", "archMenu") == "true"
        wait_for("menu on replacement output", lambda: layer_outputs(ARCH_MENU) == [SECOND_OUTPUT])
        command(*ipc, "call", "launcher", "toggle")
        wait_for("launcher replaces menu on replacement output", lambda: layer_outputs(LAUNCHER) == [SECOND_OUTPUT]
                 and not layer_outputs(ARCH_MENU))
        command(*ipc, "call", "launcher", "toggle")
        wait_for("launcher dismissal", lambda: not layer_outputs(LAUNCHER))

        stop(host)
        wait_for("bar reservation cleanup", lambda: not layer_outputs(BAR)
                 and monitors()[SECOND_OUTPUT]["reserved"] == [0, 0, 0, 0])
        log = Path("/logs/quickshell.log").read_text(errors="replace")
        assert DUPLICATE_HANDLER not in log, "Duplicate launcher IPC registration"
        assert not re.search(r"\b(?:TypeError|ReferenceError|Binding loop)\b", log), "QML runtime error"

    print("PASS: Arch menu and launcher IPC and bar reservation recovered after private output removal")


def run_in_namespace(options):
    render_node = options.render_node.resolve()
    if (render_node.parent != Path("/dev/dri") or not re.fullmatch(r"renderD\d+", render_node.name)
            or not render_node.is_char_device()):
        raise ValueError(f"Expected a DRM render character device, got {render_node}")

    labwc = "/usr/bin/labwc"
    extra_mounts = []
    if options.labwc_root:
        extracted = options.labwc_root.resolve()
        if not (extracted / "usr/bin/labwc").is_file():
            raise ValueError(f"Missing usr/bin/labwc inside {extracted}")
        labwc = "/opt/labwc/usr/bin/labwc"
        extra_mounts = ["--ro-bind", str(extracted), "/opt/labwc",
                        "--setenv", "LD_LIBRARY_PATH", "/opt/labwc/usr/lib"]
    elif not Path(labwc).is_file():
        raise ValueError("Labwc is unavailable. Use --labwc-root with an extracted dependency tree.")

    for program in ("unshare", "bwrap", "Hyprland", "hyprctl", "quickshell"):
        if shutil.which(program, path="/usr/bin") is None:
            raise ValueError(f"Required program is unavailable in /usr/bin: {program}")

    bar_source = Path(__file__).resolve().parents[2] / "experiments/visual/straight-bar"
    with tempfile.TemporaryDirectory(prefix="myarch-output-recovery-") as directory:
        invocation = [
            "/usr/bin/unshare", "--user", "--map-current-user", "--net", "/usr/bin/bwrap",
            "--die-with-parent", "--unshare-pid", "--unshare-ipc", "--unshare-uts",
            "--ro-bind", "/usr", "/usr", "--symlink", "usr/lib", "/lib", "--symlink", "usr/lib64", "/lib64",
            "--proc", "/proc", "--dev", "/dev", "--ro-bind", "/sys", "/sys",
            "--dev-bind", str(render_node), str(render_node), "--tmpfs", "/tmp",
            "--ro-bind-try", "/etc/fonts", "/etc/fonts", "--ro-bind", str(bar_source), "/lab",
            "--ro-bind", str(Path(__file__).resolve()), str(SANDBOX_SCRIPT), "--bind", directory, "/logs",
            "--clearenv", "--setenv", "PATH", "/usr/bin", "--setenv", "LANG", "C.UTF-8",
            "--setenv", "HOME", "/tmp/home", "--setenv", "XDG_RUNTIME_DIR", "/tmp/runtime",
            "--setenv", "HYPRLAND_NO_SD_VARS", "1", "--setenv", "HYPRLAND_NO_RT", "1",
            "--setenv", "QT_QPA_PLATFORM", "wayland", "--setenv", "QT_QUICK_BACKEND", "software",
            "--setenv", "QT_SCALE_FACTOR", "1", "--setenv", "QS_DISABLE_FILE_WATCHER", "1",
            "--setenv", "DBUS_SESSION_BUS_ADDRESS", "unix:path=/tmp/runtime/no-session-bus",
            "--setenv", "DBUS_SYSTEM_BUS_ADDRESS", "unix:path=/tmp/runtime/no-system-bus",
            *extra_mounts, "/usr/bin/python", str(SANDBOX_SCRIPT), labwc, str(render_node),
        ]
        try:
            returncode = subprocess.run(invocation, timeout=40).returncode
        except subprocess.TimeoutExpired:
            print("Private output recovery probe timed out after 40 seconds", file=sys.stderr)
            returncode = 1
        if returncode:
            for log in sorted(Path(directory).glob("*.log")):
                tail = "\n".join(log.read_text(errors="replace").splitlines()[-10:])
                print(f"{log.name}\n{tail}", file=sys.stderr)
        return returncode


if __name__ == "__main__":
    if Path(__file__) == SANDBOX_SCRIPT:
        run_probe(*sys.argv[1:])
    else:
        parser = argparse.ArgumentParser(description=__doc__)
        parser.add_argument("--labwc-root", type=Path, help="root of an extracted Labwc dependency tree")
        parser.add_argument("--render-node", type=Path, default=Path("/dev/dri/renderD128"))
        try:
            sys.exit(run_in_namespace(parser.parse_args()))
        except ValueError as error:
            parser.error(str(error))
