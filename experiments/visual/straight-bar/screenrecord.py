#!/usr/bin/env python3
"""Run one MyArch screen recording and finalize it on request."""
import datetime
import fcntl
import json
import os
from pathlib import Path
import select
import shutil
import signal
import socket
import subprocess
import sys
import time


def notify(message):
    if shutil.which("quickshell"):
        shell = str(Path(__file__).with_name("shell.qml"))
        subprocess.Popen(["quickshell", "ipc", "-p", shell, "call", "recording", "feedback", message],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def paths():
    runtime = Path(os.environ["XDG_RUNTIME_DIR"]) / "myarchlinux"
    runtime.mkdir(mode=0o700, parents=True, exist_ok=True)
    return runtime / "screenrecord.sock", runtime / "screenrecord.lock"


def request(command):
    socket_path, _ = paths()
    with socket.socket(socket.AF_UNIX) as client:
        client.settimeout(1)
        try:
            client.connect(str(socket_path))
            client.sendall(command)
            return client.recv(16)
        except (OSError, TimeoutError):
            return b""


def stop():
    return request(b"stop") == b"ok"


def status():
    result = request(b"status")
    return result.decode("ascii") if result in (b"recording", b"selecting") else "idle"


def watch_status():
    previous = None
    while True:
        current = status()
        if current != previous:
            print(current, flush=True)
            previous = current
        time.sleep(1)


def visible_rectangles(clients, monitors):
    """Return bounded geometry only; window titles never enter selector input."""
    visible_workspaces = set()
    for monitor in monitors:
        for key in ("activeWorkspace", "specialWorkspace"):
            workspace = monitor.get(key) or {}
            if isinstance(workspace.get("id"), int) and workspace["id"] != 0:
                visible_workspaces.add(workspace["id"])
    rectangles = []
    for client in clients:
        if not client.get("mapped") or client.get("hidden"):
            continue
        if "visible" in client:
            visible = client["visible"]
        else:
            visible = client.get("pinned") or (client.get("workspace") or {}).get("id") in visible_workspaces
        position, size = client.get("at"), client.get("size")
        if not visible or not isinstance(position, list) or not isinstance(size, list):
            continue
        if len(position) != 2 or len(size) != 2 or not all(type(n) is int for n in position + size):
            continue
        x, y = position
        width, height = size
        if width <= 0 or height <= 0:
            continue
        rectangles.append(f"{x},{y} {width}x{height}\n")
        if len(rectangles) >= 256:
            break
    return "".join(rectangles).encode()


def run(mode, audio):
    socket_path, lock_path = paths()
    with lock_path.open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return
        socket_path.unlink(missing_ok=True)
        with socket.socket(socket.AF_UNIX) as server:
            server.bind(str(socket_path))
            os.chmod(socket_path, 0o600)
            server.listen(2)
            child = None
            cancelled = False

            def request_stop(*_):
                nonlocal cancelled
                if cancelled:
                    return
                cancelled = True
                if child and child.poll() is None:
                    try:
                        child.send_signal(signal.SIGINT)
                    except ProcessLookupError:
                        pass

            signal.signal(signal.SIGTERM, request_stop)
            signal.signal(signal.SIGINT, request_stop)

            def await_child(output=None):
                announced = False
                while child.poll() is None:
                    if output and not announced and output.exists():
                        notify("Gravação iniciada. Use Alt+Print para parar.")
                        announced = True
                    readable, _, _ = select.select([server], [], [], 0.2)
                    if readable:
                        with server.accept()[0] as client:
                            client.settimeout(1)
                            command = client.recv(16)
                            if command == b"stop":
                                request_stop()
                                client.sendall(b"ok")
                            elif command == b"status":
                                active = output is not None and output.exists() and not cancelled
                                client.sendall(b"recording" if active else b"selecting")
                return child.wait()

            try:
                if mode in ("region", "smart"):
                    selector = ["slurp", "-f", "%wx%h+%x+%y"]
                    selector_input = None
                    if mode == "smart":
                        monitors = json.loads(subprocess.check_output(["hyprctl", "-j", "monitors"], timeout=5))
                        clients = json.loads(subprocess.check_output(["hyprctl", "-j", "clients"], timeout=5))
                        selector_input = visible_rectangles(clients, monitors)
                        selector.append("-o")
                    child = subprocess.Popen(selector, stdin=subprocess.PIPE if selector_input is not None else subprocess.DEVNULL,
                                             stdout=subprocess.PIPE)
                    if selector_input is not None:
                        try:
                            child.stdin.write(selector_input)
                            child.stdin.close()
                        except BrokenPipeError:
                            pass
                    if await_child() != 0 or cancelled:
                        return
                    region = child.stdout.read().decode().strip()
                    if not region:
                        return
                    target = ["-w", "region", "-region", region]
                else:
                    monitor = json.loads(subprocess.check_output(["hyprctl", "-j", "monitors"], timeout=5))
                    focused = next((item["name"] for item in monitor if item.get("focused")), None)
                    if not focused:
                        raise RuntimeError("Nenhum monitor em foco")
                    target = ["-w", focused]

                directory = Path.home() / "Videos/Screenrecordings"
                directory.mkdir(parents=True, exist_ok=True)
                name = datetime.datetime.now().strftime("screenrecording-%Y-%m-%d_%H-%M-%S-%f.mp4")
                output = directory / name
                command = ["gpu-screen-recorder", *target, "-k", "auto", "-f", "60", "-fm", "cfr",
                           "-fallback-cpu-encoding", "yes", "-o", str(output)]
                sources = {"audio": "default_output", "system": "default_output",
                           "microphone": "default_input", "both": "default_output|default_input"}
                if audio in sources:
                    command += ["-a", sources[audio], "-ac", "aac"]
                child = subprocess.Popen(command)
                result = await_child(output)
                if result and not cancelled:
                    raise RuntimeError("A gravação não pôde ser iniciada ou finalizada")
                if not output.is_file() or output.stat().st_size == 0:
                    raise RuntimeError("A gravação não produziu um vídeo")
                notify("Vídeo salvo em " + str(output))
            finally:
                socket_path.unlink(missing_ok=True)


if __name__ == "__main__":
    try:
        if sys.argv[1:] == ["toggle"]:
            print("stopping" if stop() else "idle")
        elif sys.argv[1:] == ["status"]:
            print(status())
        elif sys.argv[1:] == ["status", "--watch"]:
            watch_status()
        elif (len(sys.argv) == 4 and sys.argv[1] == "start" and
              sys.argv[2] in ("region", "monitor", "smart") and
              sys.argv[3] in ("audio", "silent", "system", "microphone", "both")):
            run(sys.argv[2], sys.argv[3])
        else:
            raise ValueError("Invalid screen recording command")
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError, KeyError) as error:
        print(str(error), file=sys.stderr)
        notify(str(error))
        sys.exit(1)
