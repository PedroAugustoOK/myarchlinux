#!/usr/bin/env python3
"""Read a bounded, command-free snapshot of registered Hyprland shortcuts."""
import json
import os
import re
import selectors
import subprocess
import sys
import time
import unicodedata

MAX_BYTES = 2 * 1024 * 1024
MAX_ENTRIES = 2000
TIMEOUT = 3.0
MODIFIERS = ((64, "SUPER"), (4, "CTRL"), (8, "ALT"), (1, "SHIFT"),
             (2, "CAPS"), (16, "MOD2"), (32, "MOD3"), (128, "MOD5"))
KEY_LABELS = {"RETURN": "ENTER", "SPACE": "ESPAÇO", "ESCAPE": "ESC",
              "LEFT": "←", "RIGHT": "→", "UP": "↑", "DOWN": "↓",
              "MOUSE_DOWN": "RODA ↓", "MOUSE_UP": "RODA ↑",
              "MOUSE:272": "MOUSE ESQUERDO", "MOUSE:273": "MOUSE DIREITO",
              "XF86AUDIORAISEVOLUME": "VOLUME +", "XF86AUDIOLOWERVOLUME": "VOLUME −",
              "XF86AUDIOMUTE": "MUDO", "XF86AUDIOMICMUTE": "MUDO MICROFONE",
              "XF86MONBRIGHTNESSUP": "BRILHO +", "XF86MONBRIGHTNESSDOWN": "BRILHO −",
              "XF86AUDIONEXT": "PRÓXIMA FAIXA", "XF86AUDIOPREV": "FAIXA ANTERIOR",
              "XF86AUDIOPLAY": "REPRODUZIR", "XF86AUDIOPAUSE": "PAUSAR"}


def clean(value, limit=160):
    if not isinstance(value, str):
        return ""
    return "".join(char for char in value if unicodedata.category(char)[0] != "C")[:limit].strip()


def convert(raw):
    if not isinstance(raw, list) or len(raw) > MAX_ENTRIES:
        raise ValueError("invalid inventory")
    result = []
    for item in raw:
        if not isinstance(item, dict):
            raise ValueError("invalid binding")
        mask = item.get("modmask")
        if isinstance(mask, bool) or not isinstance(mask, int) or mask < 0 or mask > 255:
            raise ValueError("invalid modifier mask")
        key = clean(item.get("key"), 80).upper()
        keycode = item.get("keycode", 0)
        if not key and isinstance(keycode, int) and not isinstance(keycode, bool) and 0 < keycode < 65536:
            key = "CÓDIGO " + str(keycode)
        if not key:
            key = "TECLA NÃO IDENTIFICADA"
        parts = [label for bit, label in MODIFIERS if mask & bit]
        parts.append(KEY_LABELS.get(key, key))
        keys = " + ".join(parts)
        submap = clean(item.get("submap"), 80)
        description = clean(item.get("description")) if item.get("has_description") else ""
        result.append({"keys": keys, "description": description or "Atalho sem descrição",
                       "submap": submap})
    def order(entry):
        description = entry["description"]
        groups = (
            ("Abrir terminal", "Abrir navegador", "Abrir gerenciador", "Abrir editor", "Abrir aplicativo", "Abrir menu", "Mostrar atalhos", "Escolher ", "Capturar", "Iniciar ou parar"),
            ("Fechar janela", "Alternar janela", "Alternar tela", "Focar janela", "Trocar janela", "Arrastar janela", "Redimensionar", "Alternar divisão", "Alternar pseudo"),
            ("Ir para área", "Mover janela para área", "Alternar área", "Próxima área", "Área de trabalho anterior"),
            ("Aumentar volume", "Diminuir volume", "Alternar mudo", "Aumentar brilho", "Diminuir brilho", "Próxima faixa", "Faixa anterior", "Reproduzir"),
            ("Sair da sessão",),
        )
        for group, prefixes in enumerate(groups):
            for position, prefix in enumerate(prefixes):
                if description.startswith(prefix):
                    number = re.search(r"([0-9]+)$", description)
                    return (group, position, int(number.group()) if number else 0, description, entry["keys"], entry["submap"])
        return (len(groups), 0, 0, description.casefold(), entry["keys"], entry["submap"])
    return sorted(result, key=order)


def read_hyprctl():
    process = subprocess.Popen(["/usr/bin/hyprctl", "-j", "binds"], stdout=subprocess.PIPE,
                               stderr=subprocess.DEVNULL, stdin=subprocess.DEVNULL)
    data = bytearray()
    try:
        deadline = time.monotonic() + TIMEOUT
        with selectors.DefaultSelector() as selector:
            selector.register(process.stdout, selectors.EVENT_READ)
            while True:
                remaining = deadline - time.monotonic()
                if remaining <= 0 or not selector.select(remaining):
                    raise TimeoutError("inventory timeout")
                chunk = os.read(process.stdout.fileno(), 65536)
                if not chunk:
                    break
                data.extend(chunk)
                if len(data) > MAX_BYTES:
                    raise ValueError("inventory too large")
        if process.wait(timeout=max(0.01, deadline - time.monotonic())) != 0:
            raise ValueError("inventory unavailable")
        return convert(json.loads(data))
    finally:
        if process.poll() is None:
            process.kill()
        process.wait()
        process.stdout.close()


def main():
    try:
        payload = {"entries": read_hyprctl()}
    except (OSError, ValueError, TimeoutError, subprocess.SubprocessError):
        payload = {"error": "Atalhos indisponíveis"}
    print(json.dumps(payload, ensure_ascii=False))


if __name__ == "__main__":
    main()
