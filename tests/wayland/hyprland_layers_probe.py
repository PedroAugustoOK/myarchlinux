"""Probe Lua layer precedence in private nested Wayland compositors."""
import argparse
from contextlib import ExitStack
import json
from pathlib import Path
import subprocess
import tempfile
import time


def wait_for(description, probe, timeout=10):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        try:
            value = probe()
            if value:
                return value
        except (OSError, ValueError, subprocess.SubprocessError):
            pass
        time.sleep(0.05)
    raise RuntimeError(f"Timeout waiting for {description}")


def stop(process):
    if process.poll() is None:
        process.terminate()
        try:
            process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()


def run(labwc_root, render_node):
    labwc = labwc_root / "usr/bin/labwc"
    if not labwc.is_file() or not render_node.is_char_device():
        raise ValueError("Provide an extracted Labwc tree and a DRM render node")

    # Short paths leave room for Hyprland's instance-specific Unix sockets.
    with tempfile.TemporaryDirectory(prefix="hp-", dir="/tmp") as temporary, ExitStack() as cleanup:
        base = Path(temporary)
        for name in ("runtime", "home", "config", "cache", "state"):
            (base / name).mkdir(mode=0o700)
        env = {
            "PATH": "/usr/bin:/bin", "LANG": "C.UTF-8", "HOME": str(base / "home"),
            "XDG_RUNTIME_DIR": str(base / "runtime"), "XDG_CONFIG_HOME": str(base / "config"),
            "XDG_CACHE_HOME": str(base / "cache"), "XDG_STATE_HOME": str(base / "state"),
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={base}/no-session-bus",
            "DBUS_SYSTEM_BUS_ADDRESS": f"unix:path={base}/no-system-bus",
            "HYPRLAND_NO_SD_VARS": "1", "HYPRLAND_NO_RT": "1", "GSETTINGS_BACKEND": "memory",
        }

        def start(args, name, process_env):
            with (base / f"{name}.log").open("wb") as output:
                process = subprocess.Popen(args, env=process_env, stdout=output, stderr=subprocess.STDOUT)
            cleanup.callback(stop, process)
            return process

        parent_env = {
            **env, "LD_LIBRARY_PATH": str(labwc_root / "usr/lib"), "WLR_BACKENDS": "headless",
            "WLR_HEADLESS_OUTPUTS": "1", "WLR_RENDERER": "gles2", "WLR_RENDER_DRM_DEVICE": str(render_node),
        }
        start([str(labwc)], "parent", parent_env)
        parent = wait_for("private parent socket", lambda: next(
            (entry for entry in (base / "runtime").glob("wayland-*") if entry.is_socket()), None))

        defaults = base / "defaults.lua"
        theme = base / "theme.lua"
        user = base / "home/.config/hypr/myarch.lua"
        main = base / "hyprland.lua"
        user.parent.mkdir(parents=True)
        defaults.write_text('hl.config({ general = { border_size = 2 } })\n'
                            'hl.bind("SUPER + E", hl.dsp.exec_cmd("true"))\n')
        theme.write_text('hl.config({ general = { border_size = 3 } })\n')
        user.write_text('hl.config({ general = { border_size = 4 } })\n'
                        'hl.bind("SUPER + E", hl.dsp.exec_cmd("false"))\n')
        main.write_text(
            'hl.config({ animations = { enabled = false }, xwayland = { enabled = false } })\n'
            f'require("{defaults.with_suffix("")}")\n'
            f'require("{theme.with_suffix("")}")\n'
            f'local f = io.open("{user}", "r")\n'
            f'if f then f:close(); require("{user.with_suffix("")}") end\n'
        )
        start(["Hyprland", "-c", str(main)], "hyprland", {**env, "WAYLAND_DISPLAY": parent.name})
        child = wait_for("private nested socket", lambda: next(
            (entry for entry in (base / "runtime").glob("wayland-*")
             if entry != parent and entry.is_socket()), None))
        signature = wait_for("private Hyprland IPC", lambda: next(
            (entry.parent.name for entry in (base / "runtime").glob("hypr/*/.socket.sock")
             if entry.is_socket()), None))
        env.update(WAYLAND_DISPLAY=child.name, HYPRLAND_INSTANCE_SIGNATURE=signature)

        def command(*args):
            return subprocess.check_output(args, env=env, text=True, timeout=3).strip()

        def border_size():
            return json.loads(command("hyprctl", "-j", "getoption", "general:border_size"))["int"]

        def matching_bindings():
            return [binding for binding in json.loads(command("hyprctl", "-j", "binds"))
                    if binding.get("key", "").upper() == "E" and binding.get("modmask") == 64]

        wait_for("initial configuration", lambda: border_size() == 4 and len(matching_bindings()) == 2)
        print("user option overrides default and theme: border_size=4; repeated key registered twice")
        user.write_text('hl.config({ general = { border_size = 6 } })\n'
                        'hl.unbind("SUPER + E")\n'
                        'hl.bind("SUPER + E", hl.dsp.exec_cmd("false"))\n')
        wait_for("module auto-reload", lambda: border_size() == 6 and len(matching_bindings()) == 1)
        print("user module auto-reloaded: border_size=6; unbind leaves one key binding")

        assert command("hyprctl", "eval", 'hl.config({ general = { border_size = 7 } })') == "ok"
        assert border_size() == 7
        assert command("hyprctl", "reload") == "ok"
        wait_for("user precedence after reload", lambda: border_size() == 6 and len(matching_bindings()) == 1)
        print("runtime setting overrides user until reload; reload restores user value")

        user.unlink()
        assert command("hyprctl", "reload") == "ok"
        wait_for("optional user file absent", lambda: border_size() == 3 and len(matching_bindings()) == 1)
        print("optional user file absent: theme and defaults still load")
        errors = command("hyprctl", "configerrors")
        assert not errors, errors
        print("configerrors: (empty)")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--labwc-root", type=Path, required=True)
    parser.add_argument("--render-node", type=Path, default=Path("/dev/dri/renderD128"))
    options = parser.parse_args()
    run(options.labwc_root.resolve(), options.render_node.resolve())
