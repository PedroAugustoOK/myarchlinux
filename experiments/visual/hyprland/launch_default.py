#!/usr/bin/env python3
"""Launch a configurable default application without embedding it in keybinds."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

import gi

gi.require_version("GioUnix", "2.0")
from gi.repository import Gio, GioUnix, GLib


ROLES = {
    "terminal": None,
    "files": "inode/directory",
    "browser": "x-scheme-handler/https",
    "music": "audio/mpeg",
    "editor": "text/plain",
}
LABELS = {"terminal": "terminal", "files": "arquivos", "browser": "navegador",
          "music": "música", "editor": "editor de texto"}
DESKTOP_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.-]*\.desktop\Z")


def config_home():
    return Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")


def user_choices():
    path = config_home() / "myarchlinux/default-apps.json"
    try:
        text = path.read_text(encoding="utf-8")
    except FileNotFoundError:
        return {}
    choices = json.loads(text)
    if not isinstance(choices, dict):
        raise ValueError("A configuração de aplicativos deve ser um objeto JSON.")
    return choices


def select_application(role, choices):
    if role not in ROLES:
        raise ValueError("Categoria de aplicativo desconhecida.")
    selected = choices.get(role)
    if selected is not None:
        if not isinstance(selected, str) or not DESKTOP_ID.fullmatch(selected):
            raise ValueError(f"Aplicativo inválido para {LABELS[role]}.")
        app = GioUnix.DesktopAppInfo.new(selected)
        if app is None:
            raise ValueError(f"Aplicativo para {LABELS[role]} não encontrado: {selected}")
        return app
    if role == "terminal":
        return None
    app = Gio.AppInfo.get_default_for_type(ROLES[role], False)
    if app is None:
        raise ValueError(f"Nenhum aplicativo padrão configurado para {LABELS[role]}.")
    return app


def launch(role):
    app = select_application(role, user_choices())
    if app is None:
        terminal = shutil.which("xdg-terminal-exec")
        if not terminal:
            raise ValueError("Nenhum lançador de terminal padrão está instalado.")
        subprocess.Popen([terminal], close_fds=True)
    elif role == "files" and isinstance(app, GioUnix.DesktopAppInfo):
        # Desktop actions can request a fresh window even for D-Bus-activated apps.
        action = next((name for name in app.list_actions()
                       if name.casefold().replace("-", "") == "newwindow"), None)
        if action:
            app.launch_action(action, None)
        elif not app.launch([], None):
            raise RuntimeError(f"Não foi possível abrir o aplicativo de {LABELS[role]}.")
    elif not app.launch([], None):
        raise RuntimeError(f"Não foi possível abrir o aplicativo de {LABELS[role]}.")


def main():
    try:
        if len(sys.argv) != 2:
            raise ValueError("Expected one application role")
        launch(sys.argv[1])
    except (ValueError, OSError, RuntimeError, GLib.Error) as error:
        message = str(error)
        print(f"MyArch applications: {message}", file=sys.stderr)
        notifier = shutil.which("notify-send")
        if notifier:
            try:
                subprocess.run([notifier, "MyArch", message], timeout=3, check=False,
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            except (OSError, subprocess.SubprocessError):
                pass
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
