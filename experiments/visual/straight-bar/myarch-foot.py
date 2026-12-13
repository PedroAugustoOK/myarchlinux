#!/usr/bin/env python3
"""Start Foot with the selected MyArch colors and its existing configuration."""
import json
import os
from pathlib import Path
import re
import sys

config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "myarchlinux/terminal-colors.json"
options = []
try:
    colors = json.loads(config.read_text())
    for key, option, override in (("foreground", "foreground", "footForeground"), ("frame", "background", "footBackground"), ("accent", "selection-background", "footAccent")):
        value = colors.get(override, colors[key])
        if not re.fullmatch(r"#[0-9a-fA-F]{6}", value):
            raise ValueError("Invalid color")
        for section in ("colors-dark", "colors-light"):
            options.extend(["-o", f"{section}.{option}={value[1:]}"])
    if "footSelectionForeground" in colors:
        value = colors["footSelectionForeground"]
        if not re.fullmatch(r"#[0-9a-fA-F]{6}", value):
            raise ValueError("Invalid selection color")
        for section in ("colors-dark", "colors-light"):
            options.extend(["-o", f"{section}.selection-foreground={value[1:]}"])
    if "footAnsi" in colors:
        ansi = colors["footAnsi"]
        if not isinstance(ansi, list) or len(ansi) != 16 or any(
                not isinstance(value, str) or not re.fullmatch(r"#[0-9a-fA-F]{6}", value) for value in ansi):
            raise ValueError("Invalid ANSI colors")
        for index, value in enumerate(ansi):
            option = f"{'regular' if index < 8 else 'bright'}{index % 8}"
            for section in ("colors-dark", "colors-light"):
                options.extend(["-o", f"{section}.{option}={value[1:]}"])
except (OSError, ValueError, KeyError, TypeError):
    options = []
os.execvp("foot", ["foot", *options, *sys.argv[1:]])
