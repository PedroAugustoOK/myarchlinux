#!/usr/bin/env python3
"""Private clipboard history integration using the installed cliphist executable."""
import base64
import fcntl
import json
import os
from pathlib import Path
import re
import subprocess
import sys

LIMIT = 20 * 1024 * 1024


def root():
    base = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
    result = base / "myarchlinux/clipboard"
    result.mkdir(parents=True, exist_ok=True, mode=0o700)
    if result.is_symlink() or result.stat().st_uid != os.getuid():
        raise ValueError("Diretório de histórico inválido.")
    os.chmod(result, 0o700)
    return result


def command(*args, data=None):
    directory = root()
    lock_fd = os.open(directory / "history.lock", os.O_CREAT | os.O_RDWR | os.O_CLOEXEC, 0o600)
    with os.fdopen(lock_fd, "r+") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        return subprocess.run(["cliphist", "-db-path", str(directory / "history.db"),
                               "-max-items", "500", "-max-dedupe-search", "500", *args],
                              input=data, umask=0o077, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                              timeout=10, check=True).stdout


def history():
    try:
        result = command("list").decode("utf-8", "replace")
    except subprocess.CalledProcessError:
        if not (root() / "history.db").exists():
            return []
        raise
    items = []
    for line in result.splitlines()[:500]:
        identifier, separator, preview = line.partition("\t")
        if separator and identifier.isdecimal():
            image = preview.startswith("[[ binary data ")
            items.append({"id": identifier, "title": "Imagem" if image else preview[:180],
                          "detail": "Imagem" if image else "Texto",
                          "glyph": "\ue3f4" if image else "\ue873",
                          "text": "" if image else preview})
    return items


def watch():
    import gi
    from gi.repository import Gio, GLib

    directory = Gio.File.new_for_path(str(root()))
    monitor = directory.monitor_directory(Gio.FileMonitorFlags.NONE, None)
    loop = GLib.MainLoop()
    pending = None

    def publish():
        nonlocal pending
        pending = None
        try:
            print(json.dumps(history(), ensure_ascii=False), flush=True)
        except (OSError, ValueError, subprocess.SubprocessError):
            print(json.dumps({"error": True}), flush=True)
        return False

    def schedule(*_):
        nonlocal pending
        if pending:
            GLib.source_remove(pending)
        pending = GLib.timeout_add(150, publish)

    def changed(_monitor, item, other, _event):
        if item.get_basename() == "history.db" or (other and other.get_basename() == "history.db"):
            schedule()

    def request(stream, condition):
        if condition & GLib.IO_HUP:
            loop.quit()
            return False
        if stream.readline():
            schedule()
            return True
        loop.quit()
        return False

    monitor.connect("changed", changed)
    GLib.io_add_watch(sys.stdin, GLib.IO_IN | GLib.IO_HUP, request)
    publish()
    loop.run()


def main():
    try:
        action = sys.argv[1]
        if action == "store":
            if os.environ.get("CLIPBOARD_STATE", "data") != "data":
                return 0
            data = sys.stdin.buffer.read(LIMIT + 1)
            if data and len(data) <= LIMIT:
                command("store", data=data)
        elif action == "list":
            print(json.dumps(history(), ensure_ascii=False))
        elif action == "watch":
            watch()
        elif action == "clear":
            if (root() / "history.db").exists():
                command("wipe")
        elif action in ("copy", "delete", "preview"):
            identifier = sys.argv[2]
            if not re.fullmatch(r"[0-9]{1,20}", identifier):
                raise ValueError("Identificador inválido.")
            token = (identifier + "\t\n").encode()
            if action == "delete":
                command("delete", data=token)
            else:
                data = command("decode", data=token)
                image = data.startswith(b"\x89PNG\r\n\x1a\n")
                if action == "preview":
                    if image:
                        result = {"id": identifier, "image": "data:image/png;base64," + base64.b64encode(data).decode()}
                    else:
                        result = {"id": identifier, "text": data.decode("utf-8", "replace")[:100000]}
                    print(json.dumps(result, ensure_ascii=False))
                else:
                    mime = "image/png" if image else "text/plain;charset=utf-8"
                    subprocess.run(["wl-copy", "--type", mime], input=data, stdout=subprocess.DEVNULL,
                                   stderr=subprocess.DEVNULL, timeout=5, check=True)
        else:
            raise ValueError("Ação desconhecida.")
    except (OSError, IndexError, ImportError, ValueError, subprocess.SubprocessError):
        print("Histórico da área de transferência indisponível.", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
