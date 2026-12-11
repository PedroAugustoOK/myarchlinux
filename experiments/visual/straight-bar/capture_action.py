#!/usr/bin/env python3
"""Capture a color or recognize selected text without persisting screen data."""
import fcntl
import os
from pathlib import Path
import re
import subprocess
import sys

GEOMETRY = re.compile(r"^-?\d+,-?\d+ [1-9]\d*x[1-9]\d*$")
COLOR = re.compile(rb"^#[0-9a-fA-F]{6}$")


def run(args, **kwargs):
    # Interactive Wayland selectors read optional data from stdin until EOF.
    # Quickshell owns an open pipe, so explicitly close stdin when unused.
    if "input" not in kwargs and "stdin" not in kwargs:
        kwargs["stdin"] = subprocess.DEVNULL
    return subprocess.run(args, stderr=subprocess.DEVNULL, check=False, **kwargs)


def notify(message):
    try:
        run(["notify-send", "Captura", message], timeout=3)
    except (OSError, subprocess.SubprocessError):
        pass


def perform(action):
    if action == "color":
        result = run(["hyprpicker", "-f", "hex", "-b"], stdout=subprocess.PIPE)
        color = result.stdout.strip()
        if result.returncode != 0 or not color:
            return
        if not COLOR.fullmatch(color):
            raise ValueError("Não foi possível identificar a cor.")
        if run(["wl-copy"], input=color, timeout=5).returncode:
            raise ValueError("Não foi possível copiar a cor.")
        notify("Cor copiada para a área de transferência.")
        return
    if action != "text":
        raise ValueError("Ação de captura desconhecida.")
    # A single selector owns input. A second full-screen picker can intercept
    # the selection and leave Slurp waiting behind it indefinitely.
    selection = run(["slurp"], stdout=subprocess.PIPE, text=True, timeout=120)
    if selection.returncode != 0 or not selection.stdout.strip():
        return
    geometry = selection.stdout.strip()
    if not GEOMETRY.fullmatch(geometry):
        raise ValueError("A área selecionada é inválida.")
    image = run(["grim", "-g", geometry, "-"], stdout=subprocess.PIPE, timeout=15)
    if image.returncode or not image.stdout or len(image.stdout) > 50 * 1024 * 1024:
        raise ValueError("Não foi possível capturar a área selecionada.")
    langs = os.environ.get("MYARCH_OCR_LANGS", "por+eng")
    if not re.fullmatch(r"[a-zA-Z0-9_+]+", langs) or len(langs) > 80:
        raise ValueError("Idioma de reconhecimento inválido.")
    text = run(["tesseract", "stdin", "stdout", "--oem", "1", "--psm", "6",
                "-l", langs, "--dpi", "300", "-c", "preserve_interword_spaces=1"],
               input=image.stdout, stdout=subprocess.PIPE, timeout=30)
    if text.returncode:
        raise ValueError("Não foi possível reconhecer o texto. Verifique os idiomas do Tesseract.")
    if not text.stdout.strip():
        raise ValueError("Nenhum texto foi reconhecido.")
    if len(text.stdout) > 2 * 1024 * 1024:
        raise ValueError("O texto reconhecido é muito grande.")
    if run(["wl-copy"], input=text.stdout, timeout=5).returncode:
        raise ValueError("Não foi possível copiar o texto.")
    notify("Texto copiado para a área de transferência.")


def main():
    try:
        if len(sys.argv) != 2 or sys.argv[1] not in ("text", "color"):
            raise ValueError("Ação de captura desconhecida.")
        runtime = Path(os.environ["XDG_RUNTIME_DIR"]) / "myarchlinux"
        runtime.mkdir(mode=0o700, exist_ok=True)
        with (runtime / "capture.lock").open("a") as lock:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                raise ValueError("Uma captura já está em andamento.")
            perform(sys.argv[1])
    except subprocess.TimeoutExpired:
        print("A seleção ou captura demorou demais e foi encerrada.", file=sys.stderr)
        return 1
    except (OSError, KeyError, ValueError, subprocess.SubprocessError) as error:
        print(str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
