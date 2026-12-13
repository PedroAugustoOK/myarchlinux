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
                if mode == "region":
                    child = subprocess.Popen(["slurp", "-f", "%wx%h+%x+%y"], stdout=subprocess.PIPE)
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
                if audio:
                    command += ["-a", "default_output", "-ac", "aac"]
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
        elif len(sys.argv) == 4 and sys.argv[1] == "start" and sys.argv[2] in ("region", "monitor") and sys.argv[3] in ("audio", "silent"):
            run(sys.argv[2], sys.argv[3] == "audio")
        else:
            raise ValueError("Invalid screen recording command")
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError, KeyError) as error:
        print(str(error), file=sys.stderr)
        notify(str(error))
        sys.exit(1)
