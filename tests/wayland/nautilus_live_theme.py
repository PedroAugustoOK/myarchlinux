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
import re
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
    {"frame": "#1d1b25", "foreground": "#e9e1f1", "accent": "#cbb8f4", "tile": "#292633",
     "raised": "#383045", "iconTheme": "Colloid"},
    {"frame": "#1a2f28", "foreground": "#e1f1e9", "accent": "#89d7b5", "tile": "#223d33",
     "raised": "#2c4a3e", "iconTheme": "Colloid"},
]
FOLDER_COLORS = tuple(palette["accent"] for palette in PALETTES)


def verify_private_bus():
    """Refuse to update activation state on a bus belonging to the user session."""
    parent = os.getppid()
    if Path(f"/proc/{parent}/exe").resolve().name != "dbus-run-session":
        raise RuntimeError("The test must be started by its private dbus-run-session")
    identity = subprocess.check_output(
        ["gdbus", "call", "--session", "--dest", "org.freedesktop.DBus", "--object-path",
         "/org/freedesktop/DBus", "--method", "org.freedesktop.DBus.GetConnectionUnixProcessID",
         "org.freedesktop.DBus"], text=True, timeout=5)
    match = re.search(r"uint32\s+(\d+)", identity)
    status = Path("/proc", match.group(1), "status").read_text() if match else ""
    daemon_parent = re.search(r"^PPid:\s*(\d+)", status, re.MULTILINE)
    if not daemon_parent or int(daemon_parent.group(1)) != parent:
        raise RuntimeError("D-Bus daemon is not owned by the private test session")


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


def run(labwc_root, render_node, capture_dir, icons_root):
    verify_private_bus()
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
        (base / "home/Sample folder").mkdir()
        if icons_root:
            icons = base / "data/icons"
            icons.mkdir()
            for name in ("Colloid", "Colloid-Light", "Colloid-Dark"):
                source = icons_root / name
                if not (source / "index.theme").is_file():
                    raise ValueError(f"Missing base icon theme {name}")
                (icons / name).symlink_to(source, target_is_directory=True)
            os.environ["XDG_DATA_HOME"] = str(base / "data")
        env = {
            "PATH": "/usr/bin:/bin", "LANG": "C.UTF-8", "HOME": str(base / "home"),
            "XDG_RUNTIME_DIR": str(base / "runtime"), "XDG_CONFIG_HOME": str(base / "config"),
            "XDG_DATA_HOME": str(base / "data"), "XDG_CACHE_HOME": str(base / "cache"),
            "XDG_STATE_HOME": str(base / "state"), "XDG_SESSION_TYPE": "wayland",
            "XDG_CURRENT_DESKTOP": "Hyprland", "XDG_DATA_DIRS": "/usr/local/share:/usr/share",
            "DBUS_SESSION_BUS_ADDRESS": os.environ["DBUS_SESSION_BUS_ADDRESS"],
            "DBUS_SYSTEM_BUS_ADDRESS": f"unix:path={base}/no-system-bus",
            "HYPRLAND_NO_SD_VARS": "1", "HYPRLAND_NO_RT": "1", "GDK_BACKEND": "wayland",
            "GSETTINGS_BACKEND": "dconf" if icons_root else "memory", "MYARCH_THEME_TEST_NO_RETINT": "1",
            "GIO_USE_VFS": "local", "GVFS_DISABLE_FUSE": "1",
        }
        # D-Bus services can start as soon as the compositor connects. Set their
        # environment before starting any client, including the parent compositor.
        subprocess.run(["dbus-update-activation-environment", "--all"], env=env, check=True, timeout=5)
        if icons_root:
            subprocess.run(["gdbus", "call", "--session", "--dest", "org.freedesktop.DBus",
                            "--object-path", "/org/freedesktop/DBus", "--method",
                            "org.freedesktop.DBus.StartServiceByName", "ca.desrt.dconf", "0"],
                           env=env, check=True, capture_output=True, text=True, timeout=5)
            identity = subprocess.check_output(
                ["gdbus", "call", "--session", "--dest", "org.freedesktop.DBus", "--object-path",
                 "/org/freedesktop/DBus", "--method", "org.freedesktop.DBus.GetConnectionUnixProcessID",
                 "ca.desrt.dconf"], env=env, text=True, timeout=5)
            match = re.search(r"uint32\s+(\d+)", identity)
            if not match:
                raise RuntimeError("Cannot identify isolated dconf service")
            service_env = Path("/proc", match.group(1), "environ").read_bytes().split(b"\0")
            if f"HOME={base / 'home'}".encode() not in service_env or f"XDG_CONFIG_HOME={base / 'config'}".encode() not in service_env:
                raise RuntimeError("Dconf service is not using the isolated configuration")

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
        if icons_root:
            def icon_paths():
                script = '''import json, gi
gi.require_version("Gtk", "4.0")
from gi.repository import Gtk, Gdk
Gtk.init()
theme = Gtk.IconTheme.get_for_display(Gdk.Display.get_default())
out = {}
for name in ("system-file-manager", "utilities-terminal", "document-open", "folder"):
    for scale in (1, 2):
        for size in (16, 24, 64):
            icon = theme.lookup_icon(name, None, size, scale, Gtk.TextDirection.NONE, Gtk.IconLookupFlags(0))
            file = icon.get_file() if icon else None
            out[name + ":" + str(size) + ":" + str(scale)] = file.get_path() if file else None
print(json.dumps(out))
'''
                result = subprocess.check_output([sys.executable, "-c", script], env=env, text=True, timeout=5)
                return json.loads(result)
            subprocess.run(["gsettings", "set", "org.gnome.desktop.interface", "icon-theme",
                            "Colloid"], env=env, check=True, timeout=5)
            original_paths = icon_paths()
            initial_icon_theme = theme.available_icon_theme(PALETTES[0])
            assert initial_icon_theme and initial_icon_theme.startswith("MyArch-Colloid-Folders-")
            subprocess.run(["gsettings", "set", "org.gnome.desktop.interface", "icon-theme",
                            initial_icon_theme], env=env, check=True, timeout=5)
        nautilus = start(["nautilus", "--new-window", str(base / "home")], "nautilus", env)
        try:
            def nautilus_window():
                return next((client for client in json.loads(command("hyprctl", "-j", "clients"))
                             if "Nautilus" in client.get("class", "")), None)

            window = wait_for("Nautilus window", nautilus_window)
            shot = base / "screen.png"

            def image_has(color, folder_color=None):
                subprocess.run(["grim", str(shot)], env=env, check=True, timeout=5)
                return (count_color(shot, color) > 1000
                        and (not folder_color or count_color(shot, folder_color) > 20))

            wait_for("initial palette", lambda: image_has(PALETTES[0]["frame"], FOLDER_COLORS[0] if icons_root else None))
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
                folder_color = FOLDER_COLORS[PALETTES.index(palette)] if icons_root else None
                wait_for("updated palette and icons in the same window", lambda: image_has(palette["frame"], folder_color))
                elapsed = time.monotonic() - started
                assert nautilus.poll() is None and nautilus.pid == pid
                assert nautilus_window()["address"] == window["address"]
                if icons_root:
                    paths = icon_paths()
                    for key, original in original_paths.items():
                        if not key.startswith("folder:"):
                            assert original and paths[key] and Path(original).resolve() == Path(paths[key]).resolve(), (key, original, paths[key])
                    for scale in (1, 2):
                        for size in (16, 24):
                            key = "folder:" + str(size) + ":" + str(scale)
                            assert Path(paths[key]).read_bytes() == Path(original_paths[key]).read_bytes(), (key, paths[key])
                        key = "folder:64:" + str(scale)
                        assert Path(paths[key]).resolve() != Path(original_paths[key]).resolve()
                what = "palette and folder icons" if icons_root else "palette"
                print(f"Nautilus {what} recolored in {elapsed:.3f}s; process and window unchanged", flush=True)
                if capture_dir and palette is PALETTES[1]:
                    shutil.copy2(shot, capture_dir / "aurora.png")
            if icons_root:
                catalog = json.loads((VISUAL / "appearance/themes.json").read_text())
                for entry in catalog["themes"]:
                    palette = entry["colors"]
                    applied = subprocess.run([sys.executable, str(VISUAL / "apply_theme.py"), json.dumps(palette)],
                                             env=env, capture_output=True, text=True, timeout=8)
                    assert applied.returncode == 0, (entry["id"], applied.stderr)
                    wait_for("paired theme folder color", lambda: image_has(palette["frame"], palette["accent"]))
                    paths = icon_paths()
                    for key, original in original_paths.items():
                        if not key.startswith("folder:"):
                            assert original and paths[key] and Path(original).resolve() == Path(paths[key]).resolve(), (entry["id"], key)
                    assert nautilus.poll() is None and nautilus_window()["address"] == window["address"]
                    if capture_dir:
                        shutil.copy2(shot, capture_dir / (entry["id"] + ".png"))
                applied = subprocess.run([sys.executable, str(VISUAL / "apply_theme.py"),
                                          json.dumps({**PALETTES[1], "border": "#51485f"})],
                                         env=env, capture_output=True, text=True, timeout=8)
                assert applied.returncode == 0, applied.stderr
                wait_for("restore test palette", lambda: image_has(PALETTES[1]["frame"], FOLDER_COLORS[1]))
                print("All six paired theme folder colors and unchanged non-folder icon lookups passed", flush=True)
            css = base / "cache/myarchlinux/nautilus/colors.css"
            invalid = css.parent / "invalid.tmp"
            invalid.write_text(":root { color: ; }\n")
            invalid.replace(css)
            wait_for("rejected CSS diagnostic", lambda: "MyArch Nautilus palette:" in
                     (base / "nautilus.log").read_text(errors="replace"))
            assert image_has(PALETTES[1]["frame"]) and nautilus.poll() is None
            theme.publish_nautilus_palette(PALETTES[1])
            print("Invalid replacement preserved the previous live palette", flush=True)

            # User GTK CSS should take precedence over the MyArch application provider.
            stop(nautilus)
            wait_for("first Nautilus window to close", lambda: nautilus_window() is None)
            user_css = base / "config/gtk-4.0/gtk.css"
            user_css.parent.mkdir(parents=True, exist_ok=True)
            user_css.write_text(":root { --window-bg-color: #173b27; --view-bg-color: #173b27; }\n")
            nautilus = start(["nautilus", "--new-window", str(base / "home")], "nautilus-user-css", env)
            wait_for("Nautilus with user CSS", nautilus_window)
            wait_for("user CSS precedence", lambda: image_has("#173b27"))
            applied = subprocess.run([sys.executable, str(VISUAL / "apply_theme.py"),
                                      json.dumps({**PALETTES[0], "border": "#51485f"})],
                                     env=env, capture_output=True, text=True, timeout=5)
            assert applied.returncode == 0, applied.stderr
            wait_for("user CSS retained after theme change", lambda: image_has("#173b27"))
            assert nautilus.poll() is None
            print("User GTK CSS retained precedence across a live theme change", flush=True)

            # Exercise the real desktop action twice in the same isolated session.
            apps_config = base / "config/myarchlinux/default-apps.json"
            apps_config.parent.mkdir(parents=True, exist_ok=True)
            apps_config.write_text(json.dumps({"files": "org.gnome.Nautilus.desktop"}))
            def nautilus_count():
                return sum("Nautilus" in client.get("class", "")
                           for client in json.loads(command("hyprctl", "-j", "clients")))
            initial = nautilus_count()
            launcher = ROOT / "experiments/visual/hyprland/launch_default.py"
            for expected in (initial + 1, initial + 2):
                result = subprocess.run([str(launcher), "files"], env=env,
                                        capture_output=True, text=True, timeout=5)
                assert result.returncode == 0, result.stderr
                wait_for("new Nautilus window", lambda: nautilus_count() >= expected)
            print("Two repeated file-manager activations opened two new Nautilus windows", flush=True)
        except Exception:
            if icons_root:
                for probe in (["gsettings", "get", "org.gnome.desktop.interface", "icon-theme"],
                              [sys.executable, "-c", "import gi; gi.require_version('Gtk','4.0'); "
                               "from gi.repository import Gtk; Gtk.init(); "
                               "print(Gtk.Settings.get_default().get_property('gtk-icon-theme-name'))"]):
                    result = subprocess.run(probe, env=env, capture_output=True, text=True, timeout=5)
                    print("Icon probe:", result.stdout.strip(), result.stderr.strip())
            if capture_dir and (base / "screen.png").is_file():
                capture_dir.mkdir(parents=True, exist_ok=True)
                shutil.copy2(base / "screen.png", capture_dir / "failed.png")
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
    parser.add_argument("--icons-root", type=Path, help="test folder overlays using the installed Colloid base")
    parser.add_argument("--private-bus", action="store_true", help=argparse.SUPPRESS)
    options = parser.parse_args()
    if not options.private_bus:
        command = ["dbus-run-session", "--", sys.executable, __file__,
                   "--labwc-root", str(options.labwc_root.resolve()),
                   "--render-node", str(options.render_node.resolve()), "--private-bus"]
        if options.capture_dir:
            command.extend(["--capture-dir", str(options.capture_dir.resolve())])
        if options.icons_root:
            command.extend(["--icons-root", str(options.icons_root.resolve())])
        os.execvp(command[0], command)
    run(options.labwc_root.resolve(), options.render_node.resolve(), options.capture_dir,
        options.icons_root.resolve() if options.icons_root else None)
