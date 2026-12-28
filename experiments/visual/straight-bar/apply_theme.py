#!/usr/bin/env python3
"""Publish MyArch application colors and apply the active Hyprland border."""
import ast
import fcntl
import json
import os
from pathlib import Path
import re
import subprocess
import stat
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
from theme_templates import render
from folder_icons import ensure as ensure_folder_icons
from folder_icons import ensure_chooser as ensure_chooser_icons
from browser_theme import apply_chromium_browsers, apply_helium, firefox_css
import btop_theme
import editor_theme

ICON_THEMES = frozenset({
    "Colloid", "MyArch-Colloid-Purple-Catppuccin", "MyArch-Colloid-Purple-Dracula",
    "MyArch-Colloid-Teal-Everforest", "MyArch-Colloid-Yellow-Nord", "MyArch-Colloid-Pink-Catppuccin",
})
GREETER_PALETTE = Path("/var/lib/myarchlinux/greeter/theme.json")


def validate_icon_theme(palette):
    requested = palette.get("iconTheme", "Colloid")
    if not isinstance(requested, str) or requested not in ICON_THEMES:
        raise ValueError("Invalid icon theme")


def colloid_source():
    data_home = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
    data_dirs = os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"
    roots = [data_home, *(Path(path) for path in data_dirs.split(":") if path)]
    for root in roots:
        base = root / "icons" / "Colloid"
        if (base / "index.theme").is_file() and (base / "places/scalable/folder.svg").is_file():
            return base, data_home / "icons"
    return None


def available_icon_theme(palette):
    validate_icon_theme(palette)
    source = colloid_source()
    if source:
        try:
            return ensure_folder_icons(*source, palette["accent"])
        except (OSError, ValueError):
            # Preserve a usable icon theme if source artwork or user storage is unavailable.
            return "Colloid"
    return None


def chooser_icon_theme(palette, inherited):
    source = colloid_source()
    if source:
        try:
            return ensure_chooser_icons(*source, palette["foreground"], inherited or "Colloid")
        except (OSError, ValueError):
            pass
    return None


def retint_foot(palette, proc_root=Path("/proc"), pts_root=Path("/dev/pts")):
    sequence = (f"\033]10;{palette['foreground']}\007"
                f"\033]11;{palette['frame']}\007"
                f"\033]12;{palette['accent']}\007"
                f"\033]17;{palette['accent']}\007"
                f"\033]19;{palette.get('selectionForeground', palette['frame'])}\007")
    for index, color in enumerate(palette.get("ansi", [])):
        sequence += f"\033]4;{index};{color}\007"
    sequence = sequence.encode()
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


def nautilus_css(palette):
    """Build and validate colors for the MyArch Nautilus extension."""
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
    return ":root {\n" + "".join(f"  --{name}: {value};\n" for name, value in colors.items()) + "}\n"


def file_chooser_css(palette, icon_theme=None):
    """Build scoped GTK 3 CSS from the validated semantic colors."""
    frame = palette["frame"]
    foreground = palette["foreground"]
    accent = palette["accent"]
    border = palette["border"]
    tile = palette.get("tile", frame)
    raised = palette.get("raised", tile)
    selected = palette.get("selected", tile)
    window = ".myarch-file-chooser"

    def style(nodes, background, ink=foreground, edge=border):
        selectors = ",\n".join(f"{window} {node}".strip() for node in nodes)
        return (f"{selectors} {{\n  background-color: {background};\n  background-image: none;\n"
                f"  color: {ink};\n  border-color: {edge};\n}}\n")

    icons = f'{window} filechooser {{ -gtk-icon-theme: "{icon_theme}"; }}\n' if icon_theme else ""
    return f"/* MyArch file chooser: {palette.get('mode', 'dark')} */\n" + icons + "".join((
        style(("", "filechooser", ".view", "entry"), frame),
        style(("headerbar", ".dialog-action-area", "placessidebar", "placessidebar list",
               "treeview.view header button"), tile),
        style(("button",), raised),
        style(("button:hover", "button:checked", "placessidebar row:hover"), selected),
        style((".view:selected", "placessidebar row:selected", "entry selection"), selected),
        style(("button.suggested-action", "button.suggested-action:hover"), accent, frame, accent),
        f"{window} .path-bar button:checked {{ box-shadow: inset 0 -2px {accent}; }}\n",
        f"{window} placessidebar row:selected {{ box-shadow: inset 3px 0 {accent}; }}\n",
        f"{window} entry:focus {{ border-color: {accent}; box-shadow: inset 0 0 0 1px {accent}; }}\n",
    ))


def atomic_write(path, content, mode=None):
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(mode="wb", dir=path.parent, delete=False) as file:
            temporary = Path(file.name)
            if mode is not None:
                os.fchmod(file.fileno(), mode)
            file.write(content)
            file.flush()
            os.fsync(file.fileno())
        temporary.replace(path)
    finally:
        if temporary is not None:
            temporary.unlink(missing_ok=True)


def publish_nautilus_palette(palette):
    """Publish a validated Nautilus palette for standalone callers and probes."""
    cache = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "myarchlinux/nautilus"
    atomic_write(cache / "colors.css", nautilus_css(palette).encode())


def read_snapshot(path):
    if path.is_symlink():
        raise OSError(f"Refusing to replace a symbolic link: {path.name}")
    try:
        return path.read_bytes(), stat.S_IMODE(path.stat().st_mode)
    except FileNotFoundError:
        return None


def theme_integrations(config):
    """Read the optional user-owned opt-ins without creating the file."""
    try:
        settings = json.loads((config / "theme-integrations.json").read_text(encoding="utf-8"))
    except FileNotFoundError:
        return {}
    if not isinstance(settings, dict) or any(
            not isinstance(settings.get(key, False), bool) for key in ("greeter", "helium", "browsers", "editors")):
        raise ValueError("Invalid theme integrations configuration")
    return settings


def restore_snapshot(path, snapshot):
    if snapshot is None:
        path.unlink(missing_ok=True)
    else:
        atomic_write(path, snapshot[0], snapshot[1])


def publish_editor_themes(palette, config):
    statuses = {}
    for editor, outputs in editor_theme.outputs(palette, Path.home(), config):
        snapshots, written = {}, []
        try:
            for path, content in outputs:
                if path.parent.is_symlink():
                    raise OSError(f"Refusing to write into a linked editor theme directory: {path.parent.name}")
                previous = read_snapshot(path)
                if previous is not None and not editor_theme.managed(path, previous[0]):
                    raise OSError(f"Existing {editor} theme file is not managed by MyArch")
                snapshots[path] = previous
            for path, content in outputs:
                previous = snapshots[path]
                if previous is not None and path.name == "package.json":
                    # The editor records local installation metadata in its manifest.
                    installed = json.loads(previous[0])
                    expected = json.loads(content)
                    if "__metadata" in installed:
                        expected["__metadata"] = installed["__metadata"]
                    if installed == expected:
                        continue
                    content = editor_theme.json_theme(expected)
                if previous is None or previous[0] != content:
                    atomic_write(path, content, previous[1] if previous else None)
                    written.append(path)
            statuses[editor] = "saved"
            if editor in editor_theme.CODE_DIRECTORIES:
                registration = editor_theme.register_code_theme(editor, outputs)
                if registration is not None:
                    statuses[editor + " registration"] = registration
        except OSError:
            statuses[editor] = "failed"
            for path in reversed(written):
                try:
                    restore_snapshot(path, snapshots[path])
                except OSError:
                    statuses[editor] = "restore-failed"
    for editor, (relative, content) in editor_theme.NEW_PROFILES.items():
        if statuses[editor] != "saved":
            continue
        profile = config / relative
        try:
            if not profile.parent.is_symlink():
                with profile.open("x", encoding="utf-8") as settings:
                    settings.write(content)
        except FileExistsError:
            pass
        except OSError:
            statuses[editor + " profile"] = "failed"
    return statuses


def setting(command, key, value=None):
    args = ["gsettings", command, "org.gnome.desktop.interface", key]
    if value is not None:
        args.append(value)
    result = subprocess.run(args, capture_output=True, text=True, timeout=5)
    if result.returncode:
        raise RuntimeError(result.stderr.strip() or f"Desktop setting {key} failed")
    if command == "get":
        result_value = ast.literal_eval(result.stdout.strip())
        if not isinstance(result_value, str):
            raise ValueError(f"Invalid desktop setting {key}")
        return result_value
    return None


def apply(palette):
    """Apply a palette; restore files and settings on a reported failure.

    External effects are not a single transaction. A process crash or a
    compositor that applies a command and reports failure needs reconciliation
    on the next start. The shell persists the selected ID only after success.
    """
    if not isinstance(palette, dict):
        raise ValueError("Invalid theme palette")
    if palette.get("mode", "dark") not in ("light", "dark"):
        raise ValueError("Invalid theme mode")
    keys = ("foreground", "frame", "accent", "border")
    if any(not isinstance(palette.get(key), str) or not re.fullmatch(r"#[0-9a-fA-F]{6}", palette[key]) for key in keys):
        raise ValueError("Invalid theme color")
    def border_expression(key, fallback):
        if key not in palette:
            return '"rgb(' + fallback[1:] + ')"'
        return render("{{ hypr_gradient value fallback }}", {"value": palette[key], "fallback": fallback})
    active_border = border_expression("hyprActiveBorder", palette["accent"])
    inactive_border = border_expression("hyprInactiveBorder", palette["border"])
    ansi = palette.get("ansi", [])
    if not isinstance(ansi, list) or (ansi and len(ansi) != 16) or any(
            not isinstance(color, str) or not re.fullmatch(r"#[0-9a-fA-F]{6}", color) for color in ansi):
        raise ValueError("Invalid terminal palette")
    overrides = palette.get("footOverrides", {})
    allowed_foot = {"foreground", "background", "selection-foreground", "selection-background"}
    allowed_foot.update(f"{group}{index}" for group in ("regular", "bright") for index in range(8))
    if not isinstance(overrides, dict) or any(key not in allowed_foot or not isinstance(value, str)
            or not re.fullmatch(r"#[0-9a-fA-F]{6}", value) for key, value in overrides.items()):
        raise ValueError("Invalid Foot color overrides")
    semantic_keys = ("bar", "barText", "barAccent", "desktop", "frame", "border", "foreground",
                     "muted", "accent", "tile", "raised", "selected", "divider", "success", "warning", "error")
    if any(key in palette and (not isinstance(palette[key], str)
           or not re.fullmatch(r"#[0-9a-fA-F]{6}", palette[key])) for key in semantic_keys):
        raise ValueError("Invalid semantic theme color")
    validate_icon_theme(palette)
    css = nautilus_css(palette).encode()
    foot_palette = dict(palette)
    foot_palette["foreground"] = overrides.get("foreground", palette["foreground"])
    foot_palette["frame"] = overrides.get("background", palette["frame"])
    foot_palette["accent"] = overrides.get("selection-background", palette["accent"])
    foot_palette["selectionForeground"] = overrides.get("selection-foreground", foot_palette["frame"])
    foot_palette["ansi"] = [overrides.get(f"{'regular' if i < 8 else 'bright'}{i % 8}", value)
                            for i, value in enumerate(ansi)]
    legacy_colors = {key: palette[key] for key in keys}
    if overrides:
        legacy_colors.update(footForeground=foot_palette["foreground"], footBackground=foot_palette["frame"],
                             footAccent=foot_palette["accent"], footSelectionForeground=foot_palette["selectionForeground"])
        if foot_palette["ansi"]:
            legacy_colors["footAnsi"] = foot_palette["ansi"]
    colors = json.dumps(legacy_colors).encode()
    semantic = json.dumps({"version": 1, "mode": palette.get("mode", "dark"),
                           "colors": {key: palette[key] for key in semantic_keys if key in palette},
                           "ansi": ansi}).encode()
    foot_colors = ("".join(
        f"{setting_name}={foot_palette[key][1:]}\n" for key, setting_name in
        (("foreground", "foreground"), ("frame", "background"), ("accent", "selection-background"),
         ("selectionForeground", "selection-foreground"))) + "".join(
        f"{'regular' if index < 8 else 'bright'}{index % 8}={color[1:]}\n"
        for index, color in enumerate(foot_palette["ansi"])))
    foot = ("[colors-dark]\n" + foot_colors + "[colors-light]\n" + foot_colors).encode()
    btop = btop_theme.render(palette)

    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "myarchlinux"
    cache = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "myarchlinux"
    config.mkdir(parents=True, exist_ok=True)
    paths = {"Nautilus": cache / "nautilus/colors.css", "File chooser": cache / "file-chooser/colors.css",
             "Palette": config / "theme-colors.json",
             "Neovim": config / "terminal-colors.json",
             "Foot": config / "foot-colors.ini", "btop": config / btop_theme.THEME,
             "btop profile": config / btop_theme.PROFILE}
    foot_config = config.parent / "foot/foot.ini"
    integrations = theme_integrations(config)
    enable_greeter = integrations.get("greeter", False)
    if enable_greeter:
        if not GREETER_PALETTE.parent.is_dir() or GREETER_PALETTE.parent.is_symlink():
            raise ValueError("Greeter palette directory is unavailable")
        if GREETER_PALETTE.parent.stat().st_uid != os.getuid():
            raise ValueError("Greeter palette directory is not owned by the session user")
        paths["Greeter"] = GREETER_PALETTE
    statuses = {"Nautilus": "pending", "File chooser": "pending", "Palette": "pending", "Neovim": "pending", "Foot": "pending",
                "btop": "pending", "Hyprland": "pending", "Desktop": "skipped",
                "Greeter": "pending" if enable_greeter else "skipped"}
    stage = "Validation"
    snapshots, written, old_settings, changed_settings = {}, [], {}, []
    created_foot_config = False
    with (config / ".theme.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        try:
            stage = "Desktop"
            icon_theme = None
            if os.environ.get("DBUS_SESSION_BUS_ADDRESS"):
                icon_theme = available_icon_theme(palette)
                statuses["Folder icons"] = "applied" if icon_theme and icon_theme != "Colloid" else "unavailable"
                for key in ("color-scheme", "icon-theme") if icon_theme else ("color-scheme",):
                    old_settings[key] = setting("get", key)
                for key, value in (("color-scheme", "prefer-light" if palette.get("mode") == "light" else "prefer-dark"), ("icon-theme", icon_theme)):
                    if value is not None and old_settings[key] != value:
                        changed_settings.append(key)
                        setting("set", key, value)
                statuses["Desktop"] = "applied"
            file_icons = chooser_icon_theme(palette, icon_theme)
            outputs = [("Nautilus", css), ("File chooser", file_chooser_css(palette, file_icons).encode()),
                       ("Palette", semantic), ("Neovim", colors),
                       ("Foot", foot), ("btop", btop)]
            if not paths["btop profile"].exists():
                outputs.append(("btop profile", btop_theme.INITIAL_PROFILE))
            if enable_greeter:
                public_colors = {key: palette[key] for key in ("frame", "foreground", "accent", "muted", "tile", "raised", "error")
                                 if key in palette}
                outputs.append(("Greeter", json.dumps({"version": 1, "colors": public_colors}).encode()))
            for stage, content in outputs:
                path = paths[stage]
                snapshots[stage] = read_snapshot(path)
                mode = snapshots[stage][1] if snapshots[stage] else (0o640 if stage == "Greeter" else None)
                atomic_write(path, content, mode)
                written.append(stage)
                statuses[stage] = "applied"
            # Create only a missing Foot config before the compositor change so
            # a failed write cannot leave the compositor on the new colors.
            stage = "Foot configuration"
            if not foot_config.exists():
                foot_config.parent.mkdir(parents=True, exist_ok=True)
                try:
                    with foot_config.open("x") as file:
                        file.write(f"include={paths['Foot']}\n")
                    created_foot_config = True
                except FileExistsError:
                    pass
            stage = "Hyprland"
            expression = (
                'local style = MyArch or {} local col = {} '
                'if not style.keep_active_border then col.active_border = '
                + active_border + ' end '
                'if not style.keep_inactive_border then col.inactive_border = '
                + inactive_border + ' end '
                'local config = { decoration = { shadow = { enabled = '
                + ('false' if palette.get("mode") == "light" else 'true') + ' } } } '
                'if next(col) then config.general = { col = col } end hl.config(config)'
            )
            result = subprocess.run(["hyprctl", "eval", expression], capture_output=True, text=True, timeout=5)
            if result.returncode or result.stdout.strip() != "ok":
                raise RuntimeError(result.stderr.strip() or result.stdout.strip() or "Hyprland rejected the theme")
            statuses["Hyprland"] = "applied"
            if os.environ.get("MYARCH_THEME_TEST_NO_RETINT") != "1":
                try:
                    retint_foot(foot_palette)
                except OSError:
                    statuses["Foot live"] = "unavailable"
        except (ValueError, OSError, RuntimeError, subprocess.TimeoutExpired) as error:
            statuses[stage] = "failed"
            rollback_errors = []
            for name in reversed(written):
                try:
                    restore_snapshot(paths[name], snapshots[name])
                    statuses[name] = "restored"
                except OSError:
                    statuses[name] = "restore-failed"
                    rollback_errors.append(name)
            if created_foot_config:
                try:
                    if foot_config.read_text() == f"include={paths['Foot']}\n":
                        foot_config.unlink()
                    else:
                        rollback_errors.append("Foot configuration changed")
                except FileNotFoundError:
                    pass
                except OSError:
                    rollback_errors.append("Foot configuration")
            for key in reversed(changed_settings):
                try:
                    setting("set", key, old_settings[key])
                except (OSError, RuntimeError, subprocess.TimeoutExpired):
                    rollback_errors.append("Desktop " + key)
            if changed_settings and not any(item.startswith("Desktop") for item in rollback_errors):
                statuses["Desktop"] = "restored"
            return {"ok": False, "stage": stage, "adapters": statuses,
                    "rollback_errors": rollback_errors, "error": str(error)}

        # Refresh running applications only after the desktop accepts the palette.
        if integrations.get("editors", True):
            statuses.update(publish_editor_themes(palette, config.parent))
        if snapshots["btop"] is None or snapshots["btop"][0] != btop:
            try:
                btop_theme.reload_running(config)
            except OSError:
                statuses["btop live"] = "unavailable"
        if integrations.get("browsers", False):
            statuses.update(apply_chromium_browsers(palette["frame"]))
            stylesheet = config / "firefox-chrome.css"
            try:
                content = firefox_css(palette).encode()
                previous = read_snapshot(stylesheet)
                if previous is not None and previous[0].splitlines()[:1] != content.splitlines()[:1]:
                    raise OSError("Existing Firefox stylesheet is not managed by MyArch")
                if previous is None or previous[0] != content:
                    atomic_write(stylesheet, content)
                statuses["Firefox stylesheet"] = "saved"
            except OSError:
                statuses["Firefox stylesheet"] = "failed"
        elif integrations.get("helium", False):
            statuses["Helium"] = apply_helium(palette["frame"])
        return {"ok": True, "adapters": statuses}


def main():
    palette = json.loads(sys.argv[1])
    result = apply(palette)
    print(json.dumps(result, ensure_ascii=True), flush=True)
    if not result["ok"]:
        print(f"Theme: {result['stage']}: {result['error']}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (IndexError, ValueError, OSError, RuntimeError, subprocess.TimeoutExpired) as error:
        print(json.dumps({"ok": False, "stage": "Validation", "error": str(error)}), flush=True)
        print(f"Theme: {error}", file=sys.stderr)
        sys.exit(1)
