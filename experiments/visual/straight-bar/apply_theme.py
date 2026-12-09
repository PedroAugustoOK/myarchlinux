#!/usr/bin/env python3
"""Publish MyArch application colors and apply the active Hyprland border."""
import json
import os
from pathlib import Path
import re
import subprocess
import stat
import sys
import tempfile

ICON_THEMES = frozenset({
    "Colloid", "MyArch-Colloid-Purple-Catppuccin", "MyArch-Colloid-Purple-Dracula",
    "MyArch-Colloid-Teal-Everforest", "MyArch-Colloid-Yellow-Nord", "MyArch-Colloid-Pink-Catppuccin",
})


def available_icon_theme(palette):
    requested = palette.get("iconTheme", "Colloid")
    if not isinstance(requested, str) or requested not in ICON_THEMES:
        raise ValueError("Invalid icon theme")
    data_home = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
    data_dirs = os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"
    roots = [data_home, *(Path(path) for path in data_dirs.split(":") if path)]
    for name in (requested, "Colloid"):
        if any((root / "icons" / name / "index.theme").is_file()
               and (root / "icons" / name / "places/scalable/folder.svg").is_file() for root in roots):
            return name
    return None


def retint_foot(palette, proc_root=Path("/proc"), pts_root=Path("/dev/pts")):
    sequence = (f"\033]10;{palette['foreground']}\007"
                f"\033]11;{palette['frame']}\007"
                f"\033]12;{palette['accent']}\007").encode()
    terminals = set()
    for process in proc_root.iterdir():
        if not process.name.isdecimal():
            continue
        try:
            if process.stat().st_uid != os.getuid() or (process / "comm").read_text().strip() != "foot":
                continue
            for info in (process / "fdinfo").iterdir():
                try:
                    match = re.search(r"^tty-index:\s*(\d+)\s*$", info.read_text(), re.MULTILINE)
                    if match:
                        terminals.add(pts_root / match.group(1))
                except (OSError, UnicodeError):
                    continue
        except (OSError, UnicodeError):
            continue
    for terminal in terminals:
        try:
            flags = os.O_WRONLY | os.O_NONBLOCK | os.O_NOCTTY | os.O_NOFOLLOW
            descriptor = os.open(terminal, flags)
            try:
                info = os.fstat(descriptor)
                if stat.S_ISCHR(info.st_mode) and info.st_uid == os.getuid():
                    os.write(descriptor, sequence)
            finally:
                os.close(descriptor)
        except OSError:
            continue


def publish_nautilus_palette(palette):
    """Atomically publish colors consumed only by the MyArch Nautilus extension."""
    colors = {
        "window-bg-color": palette["frame"], "window-fg-color": palette["foreground"],
        "view-bg-color": palette["frame"], "view-fg-color": palette["foreground"],
        "headerbar-bg-color": palette.get("tile", palette["frame"]),
        "headerbar-fg-color": palette["foreground"],
        "sidebar-bg-color": palette.get("tile", palette["frame"]),
        "sidebar-fg-color": palette["foreground"],
        "sidebar-backdrop-color": palette.get("tile", palette["frame"]),
        "popover-bg-color": palette.get("raised", palette["frame"]),
        "popover-fg-color": palette["foreground"],
        "dialog-bg-color": palette.get("tile", palette["frame"]),
        "dialog-fg-color": palette["foreground"],
        "card-bg-color": palette.get("raised", palette["frame"]),
        "card-fg-color": palette["foreground"],
        "accent-bg-color": palette["accent"], "accent-fg-color": palette["frame"],
        "accent-color": palette["accent"],
    }
    if any(not isinstance(value, str) or not re.fullmatch(r"#[0-9a-fA-F]{6}", value)
           for value in colors.values()):
        raise ValueError("Invalid Nautilus theme color")
    cache = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "myarchlinux/nautilus"
    cache.mkdir(parents=True, exist_ok=True)
    css = ":root {\n" + "".join(f"  --{name}: {value};\n" for name, value in colors.items()) + "}\n"
    with tempfile.NamedTemporaryFile(mode="w", dir=cache, delete=False, encoding="utf-8") as file:
        file.write(css)
        temporary = Path(file.name)
    try:
        temporary.replace(cache / "colors.css")
    finally:
        temporary.unlink(missing_ok=True)


def main():
    palette = json.loads(sys.argv[1])
    keys = ("foreground", "frame", "accent", "border")
    if any(not re.fullmatch(r"#[0-9a-fA-F]{6}", palette.get(key, "")) for key in keys):
        raise ValueError("Invalid theme color")

    icon_theme = available_icon_theme(palette)
    publish_nautilus_palette(palette)

    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "myarchlinux"
    config.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", dir=config, delete=False) as file:
        json.dump({key: palette[key] for key in keys}, file)
        file.flush()
        os.fsync(file.fileno())
        temporary = Path(file.name)
    temporary.replace(config / "terminal-colors.json")

    color_file = config / "foot-colors.ini"
    with tempfile.NamedTemporaryFile(mode="w", dir=config, delete=False) as file:
        file.write("[colors-dark]\n")
        for key, setting in (("foreground", "foreground"), ("frame", "background"),
                             ("accent", "selection-background")):
            file.write(f"{setting}={palette[key][1:]}\n")
        file.flush()
        os.fsync(file.fileno())
        temporary = Path(file.name)
    temporary.replace(color_file)

    foot_config = config.parent / "foot/foot.ini"
    if not foot_config.exists():
        foot_config.parent.mkdir(parents=True, exist_ok=True)
        try:
            with foot_config.open("x") as file:
                file.write(f"include={color_file}\n")
        except FileExistsError:
            pass

    if os.environ.get("MYARCH_THEME_TEST_NO_RETINT") != "1":
        retint_foot(palette)

    expression = (
        'hl.config({ general = { col = { active_border = "rgb('
        + palette["accent"][1:] + ')", inactive_border = "rgb('
        + palette["border"][1:] + ')" } } })'
    )
    result = subprocess.run(["hyprctl", "eval", expression], capture_output=True, text=True, timeout=5)
    if result.returncode or result.stdout.strip() != "ok":
        raise RuntimeError(result.stderr.strip() or result.stdout.strip() or "Hyprland rejected the theme")

    if os.environ.get("DBUS_SESSION_BUS_ADDRESS"):
        result = subprocess.run(
            ["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", "prefer-dark"],
            capture_output=True, text=True, timeout=5,
        )
        if result.returncode:
            raise RuntimeError(result.stderr.strip() or "Desktop appearance preference failed")
        if icon_theme:
            result = subprocess.run(
                ["gsettings", "set", "org.gnome.desktop.interface", "icon-theme", icon_theme],
                capture_output=True, text=True, timeout=5,
            )
            if result.returncode:
                raise RuntimeError(result.stderr.strip() or "Icon theme selection failed")


if __name__ == "__main__":
    try:
        main()
    except (IndexError, ValueError, OSError, RuntimeError, subprocess.TimeoutExpired) as error:
        print(f"Theme: {error}", file=sys.stderr)
        sys.exit(1)
