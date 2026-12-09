"""Test a real Nautilus window in a private Wayland and D-Bus session.

Creates its own D-Bus session; requires an extracted Labwc tree and a DRM render node.
No real user D-Bus, Wayland socket or configuration is used.
"""
import argparse
from contextlib import ExitStack
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

import gi

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf


ROOT = Path(__file__).resolve().parents[2]
VISUAL = ROOT / "experiments/visual/straight-bar"
PALETTES = [
    {"frame": "#1d1b25", "foreground": "#e9e1f1", "accent": "#cbb8f4", "tile": "#292633", "raised": "#383045"},
    {"frame": "#1a2f28", "foreground": "#e1f1e9", "accent": "#89d7b5", "tile": "#223d33", "raised": "#2c4a3e"},
]


def wait_for(description, probe, timeout=10):
    until = time.monotonic() + timeout
    while time.monotonic() < until:
        try:
            result = probe()
            if result:
                return result
        except (OSError, ValueError, subprocess.SubprocessError):
            pass
        time.sleep(0.05)
    raise RuntimeError(f"Timed out waiting for {description}")


def stop(process):
    if process.poll() is None:
        process.terminate()
        try:
            process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()


def count_color(image, color):
    pixbuf = GdkPixbuf.Pixbuf.new_from_file(str(image))
    data = pixbuf.get_pixels()
    channels, stride = pixbuf.get_n_channels(), pixbuf.get_rowstride()
    target = bytes.fromhex(color[1:])
    return sum(data[row * stride + col * channels:row * stride + col * channels + 3] == target
               for row in range(pixbuf.get_height()) for col in range(pixbuf.get_width()))


def run(labwc_root, render_node, capture_dir):
    if not os.environ.get("DBUS_SESSION_BUS_ADDRESS", "").startswith("unix:"):
        raise ValueError("Private D-Bus session unavailable")
    labwc = labwc_root / "usr/bin/labwc"
    if not labwc.is_file() or not render_node.is_char_device():
        raise ValueError("Provide an extracted Labwc tree and a DRM render node")
    spec = importlib.util.spec_from_file_location("myarch_theme", VISUAL / "apply_theme.py")
    theme = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(theme)
    with tempfile.TemporaryDirectory(prefix="nf-", dir="/tmp") as temporary, ExitStack() as cleanup:
        base = Path(temporary)
        for name in ("runtime", "home", "config", "data", "cache", "state"):
            (base / name).mkdir(mode=0o700)

        def unmount_private_portals():
            for name in ("doc", "gvfs"):
                path = base / "runtime" / name
                if path.exists():
                    subprocess.run(["fusermount3", "-uz", str(path)], stdout=subprocess.DEVNULL,
                                   stderr=subprocess.DEVNULL, timeout=5, check=False)

        # Portal services may mount FUSE filesystems under the private runtime.
        cleanup.callback(unmount_private_portals)
        os.environ["XDG_CACHE_HOME"] = str(base / "cache")
        theme.publish_nautilus_palette(PALETTES[0])
        extensions = base / "data/nautilus-python/extensions"
        extensions.mkdir(parents=True)
        shutil.copy2(VISUAL / "nautilus_theme.py", extensions / "myarch_theme.py")
        env = {
            "PATH": "/usr/bin:/bin", "LANG": "C.UTF-8", "HOME": str(base / "home"),
            "XDG_RUNTIME_DIR": str(base / "runtime"), "XDG_CONFIG_HOME": str(base / "config"),
            "XDG_DATA_HOME": str(base / "data"), "XDG_CACHE_HOME": str(base / "cache"),
            "XDG_STATE_HOME": str(base / "state"), "XDG_SESSION_TYPE": "wayland",
            "XDG_CURRENT_DESKTOP": "Hyprland", "XDG_DATA_DIRS": "/usr/local/share:/usr/share",
            "DBUS_SESSION_BUS_ADDRESS": os.environ["DBUS_SESSION_BUS_ADDRESS"],
            "DBUS_SYSTEM_BUS_ADDRESS": f"unix:path={base}/no-system-bus",
            "HYPRLAND_NO_SD_VARS": "1", "HYPRLAND_NO_RT": "1", "GDK_BACKEND": "wayland",
            "GSETTINGS_BACKEND": "memory", "MYARCH_THEME_TEST_NO_RETINT": "1",
            "GIO_USE_VFS": "local", "GVFS_DISABLE_FUSE": "1",
        }

        def start(args, name, process_env):
            with (base / f"{name}.log").open("wb") as output:
                process = subprocess.Popen(args, env=process_env, stdout=output, stderr=subprocess.STDOUT)
            cleanup.callback(stop, process)
            return process

        def command(*args):
            return subprocess.check_output(args, env=env, text=True, timeout=5).strip()

        parent = {**env, "LD_LIBRARY_PATH": str(labwc_root / "usr/lib"), "WLR_BACKENDS": "headless",
                  "WLR_HEADLESS_OUTPUTS": "1", "WLR_RENDERER": "gles2",
                  "WLR_RENDER_DRM_DEVICE": str(render_node)}
        start([str(labwc)], "labwc", parent)
        parent_socket = wait_for("private parent socket", lambda: next(
            (p for p in (base / "runtime").glob("wayland-*") if p.is_socket()), None))
        config = base / "hyprland.lua"
        config.write_text('hl.config({ animations = { enabled = false }, xwayland = { enabled = false } })\n')
        start(["Hyprland", "-c", str(config)], "hyprland", {**env, "WAYLAND_DISPLAY": parent_socket.name})
        child_socket = wait_for("private nested socket", lambda: next(
            (p for p in (base / "runtime").glob("wayland-*") if p != parent_socket and p.is_socket()), None))
        signature = wait_for("private Hyprland IPC", lambda: next(
            (p.parent.name for p in (base / "runtime").glob("hypr/*/.socket.sock") if p.is_socket()), None))
        env.update(WAYLAND_DISPLAY=child_socket.name, HYPRLAND_INSTANCE_SIGNATURE=signature)
        # Services started by this private bus must inherit the disposable home and sockets too.
        subprocess.run(["dbus-update-activation-environment", "--all"], env=env, check=True, timeout=5)
        nautilus = start(["nautilus", "--new-window", str(base / "home")], "nautilus", env)
        try:
            def nautilus_window():
                return next((client for client in json.loads(command("hyprctl", "-j", "clients"))
                             if "Nautilus" in client.get("class", "")), None)

            window = wait_for("Nautilus window", nautilus_window)
            shot = base / "screen.png"

            def image_has(color):
                subprocess.run(["grim", str(shot)], env=env, check=True, timeout=5)
                return count_color(shot, color) > 1000

            wait_for("initial palette", lambda: image_has(PALETTES[0]["frame"]))
            if capture_dir:
                capture_dir.mkdir(parents=True, exist_ok=True)
                shutil.copy2(shot, capture_dir / "lavender.png")
            pid = nautilus.pid
            for palette in (PALETTES[1], PALETTES[0], PALETTES[1]):
                started = time.monotonic()
                applied = subprocess.run([sys.executable, str(VISUAL / "apply_theme.py"),
                                          json.dumps({**palette, "border": "#51485f"})],
                                         env=env, capture_output=True, text=True, timeout=5)
                assert applied.returncode == 0, applied.stderr
                wait_for("updated palette in the same window", lambda: image_has(palette["frame"]))
                elapsed = time.monotonic() - started
                assert nautilus.poll() is None and nautilus.pid == pid
                assert nautilus_window()["address"] == window["address"]
                print(f"Nautilus recolored in place in {elapsed:.3f}s; process and window unchanged", flush=True)
                if capture_dir and palette is PALETTES[1]:
                    shutil.copy2(shot, capture_dir / "aurora.png")
            css = base / "cache/myarchlinux/nautilus/colors.css"
            invalid = css.parent / "invalid.tmp"
            invalid.write_text(":root { color: ; }\n")
            invalid.replace(css)
            wait_for("rejected CSS diagnostic", lambda: "MyArch Nautilus palette:" in
                     (base / "nautilus.log").read_text(errors="replace"))
            assert image_has(PALETTES[1]["frame"]) and nautilus.poll() is None
            theme.publish_nautilus_palette(PALETTES[1])
            print("Invalid replacement preserved the previous live palette", flush=True)
        except Exception:
            for name in ("labwc", "hyprland", "nautilus"):
                log = base / f"{name}.log"
                if log.exists():
                    print(f"{name}:\n" + log.read_text(errors="replace")[-2400:].replace(str(base), "[private]"))
            raise


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--labwc-root", type=Path, required=True)
    parser.add_argument("--render-node", type=Path, default=Path("/dev/dri/renderD128"))
    parser.add_argument("--capture-dir", type=Path, help="save synthetic screenshots")
    parser.add_argument("--private-bus", action="store_true", help=argparse.SUPPRESS)
    options = parser.parse_args()
    if not options.private_bus:
        command = ["dbus-run-session", "--", sys.executable, __file__,
                   "--labwc-root", str(options.labwc_root.resolve()),
                   "--render-node", str(options.render_node.resolve()), "--private-bus"]
        if options.capture_dir:
            command.extend(["--capture-dir", str(options.capture_dir.resolve())])
        os.execvp(command[0], command)
    run(options.labwc_root.resolve(), options.render_node.resolve(), options.capture_dir)
