#!/usr/bin/env python3
"""Discover directory themes as data and translate palettes for the MyArch shell."""
import json
import configparser
import os
from pathlib import Path
import re
import sys
import tomllib

sys.path.insert(0, str(Path(__file__).resolve().parent))
from theme_templates import render

ID = re.compile(r"[A-Za-z0-9_][A-Za-z0-9._+-]{0,63}\Z")
HEX = re.compile(r"#?[0-9a-fA-F]{6}\Z")
NAMES = ("black", "red", "green", "yellow", "blue", "magenta", "cyan", "white")
DEFAULTS = ("#1d2021", "#cc6666", "#b5bd68", "#f0c674", "#81a2be", "#b294bb", "#8abeb7", "#c5c8c6")
ICON_PALETTE = {
    "Colloid": "#60c0f0",
    "MyArch-Colloid-Purple-Catppuccin": "#ca9ee6",
    "MyArch-Colloid-Purple-Dracula": "#bd93f9",
    "MyArch-Colloid-Teal-Everforest": "#83c092",
    "MyArch-Colloid-Yellow-Nord": "#eac985",
    "MyArch-Colloid-Pink-Catppuccin": "#f4b8e4",
}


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


def closest_icon(value):
    reference = [int(value[i:i+2], 16) for i in (1, 3, 5)]
    return min(ICON_PALETTE, key=lambda name: sum(
        weight * (reference[index] - int(ICON_PALETTE[name][offset:offset+2], 16)) ** 2
        for index, (offset, weight) in enumerate(((1, 2), (3, 4), (5, 1)))))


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
            "error": get("red", "color1") or ansi[1], "ansi": ansi,
            "iconTheme": closest_icon(get("icon_mark") or accent)}


def template_values(data, translated):
    values = {key: value for key, raw in data.items() if isinstance(key, str) and (value := color(raw))}
    for key, raw in data.items():
        if isinstance(key, str) and key.startswith("hyprland_") and isinstance(raw, str) and len(raw) <= 512:
            values[key] = raw
    pairs = {"background": "desktop", "foreground": "foreground", "accent": "accent",
             "muted": "muted", "selection": "selected", "dark_background": "bar",
             "lighter_background": "tile", "dark_foreground": "muted"}
    for canonical, old in (("background", "bg"), ("foreground", "fg"), ("dark_background", "dark_bg"),
                           ("lighter_background", "lighter_bg"), ("dark_foreground", "dark_fg")):
        values.setdefault(canonical, values.get(old, translated[pairs[canonical]]))
        values[old] = values[canonical]
    for key, semantic in pairs.items():
        values.setdefault(key, translated[semantic])
    values.setdefault("darker_background", values["dark_background"])
    values.setdefault("light_foreground", values["foreground"])
    values.setdefault("bright_foreground", values["foreground"])
    for canonical, old in (("darker_background", "darker_bg"), ("light_foreground", "light_fg"),
                           ("bright_foreground", "bright_fg")):
        if old in values and canonical not in data:
            values[canonical] = values[old]
        values[old] = values[canonical]
    values["selection_background"] = values["selection"]
    values["selection_foreground"] = values["bright_foreground"]
    for index, value in enumerate(translated["ansi"]):
        values.setdefault(f"color{index}", value)
        name = NAMES[index % 8]
        values.setdefault(("bright_" if index >= 8 else "") + name, value)
    values.setdefault("purple", values["magenta"])
    return values


def foot_overrides(path, data, translated):
    if path.is_symlink() or not path.is_file() or path.stat().st_size > 262144:
        raise ValueError("Invalid Foot theme")
    text = path.read_text(encoding="utf-8")
    if "{{" in text or "}}" in text:
        text = render(text, template_values(data, translated))
    parser = configparser.ConfigParser(interpolation=None, strict=False)
    parser.read_string(text)
    mode = translated.get("mode", "dark")
    if mode == "light" and parser.has_section("colors-light"):
        section = "colors-light"
    elif mode == "light" and parser.has_section("colors2"):
        section = "colors2"
    else:
        section = "colors-dark"
    candidates = ("colors", section)
    result, unsupported = {}, False
    allowed = {"foreground", "background", "selection-foreground", "selection-background"}
    allowed.update(f"{group}{index}" for group in ("regular", "bright") for index in range(8))
    for section in parser.sections():
        if section not in ("colors", "colors2", "colors-dark", "colors-light"):
            unsupported = True
            continue
        if section not in candidates:
            continue
        for key, raw in parser.items(section):
            if key not in allowed:
                unsupported = True
                continue
            value = color(raw)
            if not value:
                raise ValueError("Invalid Foot theme color")
            result[key] = value
    return result, unsupported


def shell_overrides(directory, translated):
    """Read supported surface colors without interpreting theme-provided code."""
    roles = {"bar": {"background": "bar", "text": "barText", "active": "barAccent"},
             "menu": {"background": "frame", "text": "foreground", "border": "border"}}
    unsupported = False
    shared = directory / "shell.toml"
    sections = {}
    if shared.exists():
        parsed = parse_toml(shared)
        sections.update(parsed)
    for section in roles:
        specific = directory / f"shell.{section}.toml"
        if specific.exists():
            parsed = parse_toml(specific)
            sections[section] = parsed.get(section, parsed)
    for section, values in sections.items():
        if section not in roles or not isinstance(values, dict):
            unsupported = True
            continue
        for key, raw in values.items():
            if key not in roles[section]:
                unsupported = True
                continue
            resolved = color(raw)
            if not resolved:
                unsupported = True
                continue
            translated[roles[section][key]] = resolved
    return unsupported


def discover(roots, reserved=(), bundled_root=None, template_roots=()):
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
            bundled = bundled_root is not None and root == Path(bundled_root) and name in reserved
            if not ID.fullmatch(name) or (name in seen and not bundled) or directory.is_symlink() or not directory.is_dir():
                continue
            try:
                modern = directory / "colors.toml"
                palette = parse_toml(modern) if modern.exists() else legacy_palette(parse_toml(directory / "alacritty.toml"))
                if (directory / "light.mode").is_file() and "mode" not in palette:
                    palette["mode"] = "light"
                translated = translate(palette)
                for source, target in (("hyprland_active_border", "hyprActiveBorder"),
                                       ("hyprland_inactive_border", "hyprInactiveBorder")):
                    if source in palette:
                        try:
                            render("{{ hypr_gradient value fallback }}", {"value": palette[source], "fallback": translated["accent"]})
                            translated[target] = palette[source]
                        except ValueError:
                            pass
                metadata = palette.get("myarch", {}) if bundled else {}
                if bundled:
                    required = ("bar", "barText", "barAccent", "desktop", "frame", "border", "foreground",
                                "muted", "accent", "tile", "raised", "selected", "divider", "success", "warning", "error")
                    icons = {"Colloid", "MyArch-Colloid-Purple-Catppuccin", "MyArch-Colloid-Purple-Dracula",
                             "MyArch-Colloid-Teal-Everforest", "MyArch-Colloid-Yellow-Nord", "MyArch-Colloid-Pink-Catppuccin"}
                    if (not isinstance(metadata, dict) or not all(color(metadata.get(key)) for key in required)
                            or metadata.get("iconTheme") not in icons or not isinstance(metadata.get("artwork"), int)
                            or not 1 <= metadata["artwork"] <= 6 or not isinstance(metadata.get("name"), str)):
                        raise ValueError("invalid bundled metadata")
                    translated.update({key: color(metadata[key]) for key in required})
                    translated["iconTheme"] = metadata["iconTheme"]
                    translated.pop("mode", None)
                preview = directory / "preview.png"
                background = directory / "backgrounds"
                stills = []
                videos = []
                if background.is_dir() and not background.is_symlink():
                    stills = sorted((item for item in background.iterdir() if not item.is_symlink()
                                     and item.is_file() and item.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp", ".bmp")),
                                    key=lambda item: item.name.casefold())
                    videos = sorted((item for item in background.iterdir() if not item.is_symlink()
                                     and item.is_file() and item.suffix.lower() in (".mp4", ".m4v", ".mov", ".webm", ".mkv", ".avi")),
                                    key=lambda item: item.name.casefold())
                warnings = []
                if any(key.startswith("icon_") and key != "icon_mark" for key in palette):
                    warnings.append("icon-palette")
                icon_mark = color(palette.get("icon_mark"))
                if icon_mark and icon_mark != ICON_PALETTE[translated["iconTheme"]]:
                    warnings.append("icon-approximation")
                if any(isinstance(palette.get(key), str) and " " in palette[key]
                       for key in ("hyprland_active_border", "hyprland_inactive_border")):
                    warnings.append("shell-gradient")
                terminal_defaults = {"foreground": translated["foreground"], "background": translated["frame"]}
                try:
                    if shell_overrides(directory, translated):
                        warnings.append("shell-options")
                except (OSError, ValueError, tomllib.TOMLDecodeError):
                    warnings.append("shell-options")
                for option, semantic in (("foreground", "foreground"), ("background", "frame")):
                    if translated[semantic] != terminal_defaults[option]:
                        translated.setdefault("footOverrides", {})[option] = terminal_defaults[option]
                foot_file = directory / "foot.ini"
                if not foot_file.exists():
                    foot_file = next((Path(root) / "foot.ini.tpl" for root in template_roots
                                      if (Path(root) / "foot.ini.tpl").is_file()), foot_file)
                if foot_file.exists():
                    try:
                        overrides, unsupported = foot_overrides(foot_file, palette, translated)
                        if overrides:
                            translated.setdefault("footOverrides", {}).update(overrides)
                        if unsupported:
                            warnings.append("foot-options")
                    except (OSError, ValueError, configparser.Error):
                        warnings.append("foot-options")
                known = {"colors.toml", "alacritty.toml", "foot.ini", "shell.toml", "shell.bar.toml", "shell.menu.toml", "preview.png", "light.mode", "backgrounds", ".git"}
                if any(item.name not in known and item.is_file() and item.suffix.lower() in
                       (".ini", ".toml", ".lua", ".conf", ".css", ".theme", ".json")
                       for item in directory.iterdir()):
                    warnings.append("application-overrides")
                if any((background / name).is_dir() for name in ("intros", "loops")):
                    warnings.append("video-transitions")
                entries.append({"id": name, "name": metadata["name"] if bundled else name.replace("-", " ").replace("_", " ").title(),
                    "artwork": metadata["artwork"] if bundled else 1, "colors": translated, "bundled": bundled,
                    "preview": preview.as_uri() if preview.is_file() and not preview.is_symlink() else "",
                    "backgroundDir": background.as_uri() if not background.is_symlink() else "",
                    "firstBackground": (stills or videos)[0].as_uri() if stills or videos else "",
                    "compatibility": warnings})
                seen.add(name)
            except (OSError, ValueError, tomllib.TOMLDecodeError):
                problems.append(name)
    return {"themes": entries, "invalid": problems}


def main():
    shell = Path(__file__).resolve().parent
    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    bundled_root = shell / "appearance/themes"
    roots = [config / "myarchlinux/themes", bundled_root,
             config / "omarchy/themes", Path("/usr/share/omarchy/themes")]
    reserved = json.loads((shell / "appearance/themes.json").read_text())["themes"]
    templates = [config / "myarchlinux/themed", config / "omarchy/themed"]
    print(json.dumps(discover(roots, [entry["id"] for entry in reserved], bundled_root, templates), ensure_ascii=True))


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, json.JSONDecodeError) as error:
        print(json.dumps({"themes": [], "invalid": [str(error)]}))
        sys.exit(1)
