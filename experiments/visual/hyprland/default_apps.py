#!/usr/bin/env python3
"""List and apply desktop defaults for the MyArch application roles."""
import fcntl
import json
import os
from pathlib import Path
import re
import subprocess
import sys

from launch_default import DESKTOP_ID, Gio, GioUnix, GLib, ROLES, config_home, user_choices


CATEGORIES = {"browser": "WebBrowser", "editor": "TextEditor", "files": "FileManager",
              "music": "Music", "terminal": "TerminalEmulator"}
BROWSER_TYPES = (ROLES["browser"], "x-scheme-handler/http", "text/html")
# These entries need a Foot server or start one without opening a terminal.
FOOT_SERVER_ENTRIES = {"foot-server.desktop", "footclient.desktop"}


def categories(app):
    return (app.get_categories() or "").split(";")


def eligible_apps(role):
    mime = ROLES[role]
    associated = {app.get_id() for app in Gio.AppInfo.get_all_for_type(mime)} if mime else set()
    result = {}
    for app in Gio.AppInfo.get_all():
        desktop_id = app.get_id()
        if not isinstance(app, GioUnix.DesktopAppInfo) or not desktop_id or not DESKTOP_ID.fullmatch(desktop_id):
            continue
        if not app.should_show() or (desktop_id not in associated and CATEGORIES[role] not in categories(app)):
            continue
        if role == "browser" and not app.supports_uris():
            continue
        if role == "terminal" and desktop_id in FOOT_SERVER_ENTRIES:
            continue
        result[desktop_id] = app
    return result


def terminal_default():
    try:
        result = subprocess.run(["xdg-terminal-exec", "--print-id"], capture_output=True,
                                text=True, check=True, timeout=3)
    except (OSError, subprocess.SubprocessError):
        return ""
    return result.stdout.strip().split(":", 1)[0]


def catalog():
    choices = user_choices()
    roles = {}
    for role, mime in ROLES.items():
        apps = eligible_apps(role)
        override = choices.get(role)
        default = Gio.AppInfo.get_default_for_type(mime, False) if mime else None
        if isinstance(override, str) and DESKTOP_ID.fullmatch(override):
            current = override
        elif override is not None:
            current = ""
        else:
            current = (default.get_id() or "") if default else (terminal_default() if not mime else "")
        # Preserve visibility of an already selected launcher even when its entry is hidden.
        if current and current not in apps:
            selected = GioUnix.DesktopAppInfo.new(current)
            if selected:
                apps[current] = selected
        roles[role] = {
            "selected": current,
            "override": override is not None,
            "options": [{"id": desktop_id, "name": app.get_display_name()}
                        for desktop_id, app in sorted(apps.items(), key=lambda pair:
                                                      (pair[1].get_display_name().casefold(), pair[0]))],
        }
    return roles


def desktop_settings(config, filename):
    desktops = os.environ.get("XDG_CURRENT_DESKTOP", "").lower().split(":")
    return [config / f"{desktop}-{filename}" for desktop in dict.fromkeys(desktops)
            if re.fullmatch(r"[a-z0-9][a-z0-9_.-]*", desktop)]


def snapshot(path):
    if path.is_symlink():
        raise OSError(f"A configuração usa um link simbólico: {path.name}")
    try:
        return path.read_bytes()
    except FileNotFoundError:
        return None


def write(path, data):
    GLib.file_set_contents_full(str(path), data, GLib.FileSetContentsFlags.CONSISTENT, 0o600)


def set_mime_defaults(app, types, scoped):
    desktop_id = app.get_id()
    group = "Default Applications"
    remaining = set(types)
    for path in scoped:
        keyfile = GLib.KeyFile()
        keyfile.load_from_file(str(path), GLib.KeyFileFlags.KEEP_COMMENTS | GLib.KeyFileFlags.KEEP_TRANSLATIONS)
        keys = keyfile.get_keys(group)[0] if keyfile.has_group(group) else []
        changed = False
        for mime in types:
            if mime in remaining and mime in keys:
                remaining.remove(mime)
                previous = keyfile.get_string_list(group, mime)
                if previous[:1] != [desktop_id]:
                    keyfile.set_string_list(group, mime, [desktop_id, *(item for item in previous if item != desktop_id)])
                    changed = True
        if changed:
            write(path, keyfile.to_data()[0].encode())
    for mime in types:
        if not app.set_as_default_for_type(mime):
            raise RuntimeError("Não foi possível salvar a associação do sistema.")


def apply(role, desktop_id):
    if role not in ROLES:
        raise ValueError("Categoria de aplicativo desconhecida.")
    config = config_home()
    path = config / "myarchlinux/default-apps.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.with_name(".default-apps.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        choices = user_choices()
        app = eligible_apps(role).get(desktop_id) if desktop_id else None
        if desktop_id and app is None:
            if (desktop_id == choices.get(role) and DESKTOP_ID.fullmatch(desktop_id)
                    and GioUnix.DesktopAppInfo.new(desktop_id)):
                return
            raise ValueError("Este aplicativo não está disponível para a categoria.")
        mime = ROLES[role]
        types = BROWSER_TYPES if app and role == "browser" else (
            (mime,) if app and mime in (app.get_supported_types() or []) else ())
        scoped = [entry for entry in desktop_settings(config, "mimeapps.list") if entry.exists()] if types else []
        terminal = None
        if app and role == "terminal":
            terminal = next((entry for entry in desktop_settings(config, "xdg-terminals.list") if entry.exists()),
                            config / "xdg-terminals.list")
        touched = [path, *scoped]
        if types:
            touched.append(config / "mimeapps.list")
        if terminal:
            touched.append(terminal)
        originals = {entry: snapshot(entry) for entry in touched}
        try:
            if types:
                set_mime_defaults(app, types, scoped)
            elif terminal:
                old = (originals[terminal] or b"").decode()
                remaining = "".join(line for line in old.splitlines(keepends=True) if line.strip() != desktop_id)
                write(terminal, (desktop_id + "\n" + remaining).encode())
                if terminal_default() != desktop_id:
                    raise RuntimeError("O terminal padrão do sistema não aceitou este aplicativo.")
            if app and not types and not terminal:
                choices[role] = desktop_id
            else:
                choices.pop(role, None)
            if choices != user_choices():
                write(path, (json.dumps(choices, ensure_ascii=False, indent=2) + "\n").encode())
            if types:
                for content_type in types:
                    effective = Gio.AppInfo.get_default_for_type(content_type, False)
                    if not effective or effective.get_id() != desktop_id:
                        raise RuntimeError("Outra preferência do sistema tem prioridade.")
        except (OSError, ValueError, RuntimeError, GLib.Error):
            for entry, original in reversed(originals.items()):
                if snapshot(entry) != original:
                    if original is None:
                        entry.unlink(missing_ok=True)
                    else:
                        write(entry, original)
            raise


def main():
    try:
        if sys.argv[1:] == ["list"]:
            pass
        elif len(sys.argv) == 4 and sys.argv[1] == "set":
            apply(sys.argv[2], sys.argv[3])
        else:
            raise ValueError("Uso: list ou set CATEGORIA APLICATIVO")
        print(json.dumps(catalog(), ensure_ascii=False))
    except (OSError, ValueError, RuntimeError, GLib.Error) as error:
        print(str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
