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
    for key, option in (("foreground", "foreground"), ("frame", "background"), ("accent", "selection-background")):
        value = colors[key]
        if not re.fullmatch(r"#[0-9a-fA-F]{6}", value):
            raise ValueError("Invalid color")
        for section in ("colors-dark", "colors-light"):
            options.extend(["-o", f"{section}.{option}={value[1:]}"])
except (OSError, ValueError, KeyError, TypeError):
    options = []
os.execvp("foot", ["foot", *options, *sys.argv[1:]])
