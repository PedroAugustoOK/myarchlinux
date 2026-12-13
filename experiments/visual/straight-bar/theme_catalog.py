#!/usr/bin/env python3
"""Discover directory themes as data and translate palettes for the MyArch shell."""
import json
import os
from pathlib import Path
import re
import sys
import tomllib

ID = re.compile(r"[A-Za-z0-9_][A-Za-z0-9._+-]{0,63}\Z")
HEX = re.compile(r"#?[0-9a-fA-F]{6}\Z")
NAMES = ("black", "red", "green", "yellow", "blue", "magenta", "cyan", "white")
DEFAULTS = ("#1d2021", "#cc6666", "#b5bd68", "#f0c674", "#81a2be", "#b294bb", "#8abeb7", "#c5c8c6")


def color(value):
    if isinstance(value, int) and not isinstance(value, bool) and 0 <= value <= 0xffffff:
        return f"#{value:06x}"
    if not isinstance(value, str):
        return None
    value = value.strip()
    if HEX.fullmatch(value):
        return "#" + value.lstrip("#").lower()
    if re.fullmatch(r"#[0-9a-fA-F]{8}", value):
        return value[:7].lower()
    if re.fullmatch(r"0[xX][0-9a-fA-F]{6}", value):
        return "#" + value[2:].lower()
    if re.fullmatch(r"0[xX][0-9a-fA-F]{8}", value):
        return "#" + value[4:].lower()
    match = re.fullmatch(r"rgba?\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})(?:\s*,\s*(?:0(?:\.\d+)?|1(?:\.0+)?))?\s*\)", value, re.I)
    if match and all(int(part) <= 255 for part in match.groups()):
        return "#" + "".join(f"{int(part):02x}" for part in match.groups())
    return None


def mix(first, second, fraction):
    a = [int(first[i:i+2], 16) for i in (1, 3, 5)]
    b = [int(second[i:i+2], 16) for i in (1, 3, 5)]
    return "#" + "".join(f"{round(x * (1 - fraction) + y * fraction):02x}" for x, y in zip(a, b))


def parse_toml(path):
    if path.is_symlink() or not path.is_file() or path.stat().st_size > 262144:
        raise ValueError("missing or oversized palette")
    with path.open("rb") as stream:
        return tomllib.load(stream)


def legacy_palette(data):
    colors = data.get("colors", {})
    if not isinstance(colors, dict):
        raise ValueError("invalid legacy palette")
    normal, bright, primary = (colors.get(k, {}) for k in ("normal", "bright", "primary"))
    if not all(isinstance(part, dict) for part in (normal, bright, primary)):
        raise ValueError("invalid legacy palette")
    def old(value):
        if isinstance(value, str) and value.lower().startswith("0x"):
            value = value[2:]
        return color(value)
    values = [old(normal.get(name)) for name in NAMES]
    if any(value is None for value in values):
        raise ValueError("legacy palette requires eight normal colors")
    values += [old(bright.get(name)) or values[i] for i, name in enumerate(NAMES)]
    result = {f"color{i}": value for i, value in enumerate(values)}
    result.update(background=old(primary.get("background")) or values[0],
                  foreground=old(primary.get("foreground")) or values[7], accent=values[4])
    selection = colors.get("selection", {})
    if isinstance(selection, dict):
        result["selection"] = old(selection.get("background")) or result["background"]
    return result


def translate(data):
    if not isinstance(data, dict):
        raise ValueError("invalid palette")
    def get(*keys):
        return next((value for key in keys if (value := color(data.get(key)))), None)
    background = get("background", "bg", "color0")
    foreground = get("foreground", "fg", "color7")
    if not background or not foreground:
        raise ValueError("palette requires background and foreground")
    accent = get("accent", "color4", "blue") or foreground
    muted = get("muted", "dark_foreground", "dark_fg", "color8") or mix(background, foreground, .58)
    selection = get("selection", "selection_background") or mix(background, foreground, .18)
    frame = get("dark_background", "dark_bg") or mix(background, foreground, .04)
    tile = get("lighter_background", "lighter_bg") or mix(background, foreground, .08)
    ansi_names = ("background", "red", "green", "yellow", "blue", "magenta", "cyan", "foreground")
    ansi = [get(f"color{i}", ansi_names[i]) or DEFAULTS[i] for i in range(8)]
    ansi += [get(f"color{i+8}", "bright_" + NAMES[i]) or (muted if i == 0 else ansi[i]) for i in range(8)]
    inferred = "light" if sum(int(background[i:i+2], 16) for i in (1, 3, 5)) > 3 * 127 else "dark"
    mode = data.get("mode") if data.get("mode") in ("light", "dark") else inferred
    return {"bar": frame, "barText": foreground, "barAccent": accent, "desktop": background, "mode": mode,
            "frame": background, "border": mix(background, foreground, .3), "foreground": foreground,
            "muted": muted, "accent": accent, "tile": tile, "raised": mix(background, foreground, .13),
            "selected": selection, "divider": mix(background, foreground, .18),
            "success": get("green", "color2") or ansi[2], "warning": get("yellow", "color3") or ansi[3],
            "error": get("red", "color1") or ansi[1], "ansi": ansi, "iconTheme": "Colloid"}


def discover(roots, reserved=()):
    entries, problems = [], []
    seen = set(reserved)
    for root in roots:
        root = Path(root)
        if not root.is_dir():
            continue
        try:
            children = sorted(root.iterdir(), key=lambda item: item.name.casefold())
        except OSError:
            problems.append("A theme directory could not be read")
            continue
        for directory in children[:512]:
            name = directory.name
            if not ID.fullmatch(name) or name in seen or directory.is_symlink() or not directory.is_dir():
                continue
            try:
                modern = directory / "colors.toml"
                palette = parse_toml(modern) if modern.exists() else legacy_palette(parse_toml(directory / "alacritty.toml"))
                if (directory / "light.mode").is_file() and "mode" not in palette:
                    palette["mode"] = "light"
                translated = translate(palette)
                preview = directory / "preview.png"
                background = directory / "backgrounds"
                stills = []
                if background.is_dir() and not background.is_symlink():
                    stills = sorted((item for item in background.iterdir() if not item.is_symlink()
                                     and item.is_file() and item.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp", ".bmp")),
                                    key=lambda item: item.name.casefold())
                warnings = []
                if (directory / "light.mode").exists() or palette.get("mode") == "light":
                    warnings.append("light")
                if any(key.startswith("icon_") for key in palette):
                    warnings.append("icon-palette")
                known = {"colors.toml", "alacritty.toml", "preview.png", "light.mode", "backgrounds", ".git"}
                if any(item.name not in known and item.is_file() and item.suffix.lower() in
                       (".ini", ".toml", ".lua", ".conf", ".css", ".theme", ".json")
                       for item in directory.iterdir()):
                    warnings.append("application-overrides")
                if background.is_dir() and not background.is_symlink() and any(
                        item.is_file() and item.suffix.lower() in (".mp4", ".m4v", ".mov", ".webm", ".mkv", ".avi")
                        for item in background.iterdir()):
                    warnings.append("animated-backgrounds")
                entries.append({"id": name, "name": name.replace("-", " ").replace("_", " ").title(),
                    "artwork": 1, "colors": translated,
                    "preview": preview.as_uri() if preview.is_file() and not preview.is_symlink() else "",
                    "backgroundDir": background.as_uri() if not background.is_symlink() else "",
                    "firstBackground": stills[0].as_uri() if stills else "",
                    "compatibility": warnings})
                seen.add(name)
            except (OSError, ValueError, tomllib.TOMLDecodeError):
                problems.append(name)
    return {"themes": entries, "invalid": problems}


def main():
    shell = Path(__file__).resolve().parent
    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    roots = [config / "myarchlinux/themes", shell / "appearance/themes",
             config / "omarchy/themes", Path("/usr/share/omarchy/themes")]
    reserved = json.loads((shell / "appearance/themes.json").read_text())["themes"]
    print(json.dumps(discover(roots, [entry["id"] for entry in reserved]), ensure_ascii=True))


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, json.JSONDecodeError) as error:
        print(json.dumps({"themes": [], "invalid": [str(error)]}))
        sys.exit(1)
