#!/usr/bin/env python3
"""Publish MyArch terminal colors and apply the active Hyprland border."""
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile


def main():
    palette = json.loads(sys.argv[1])
    keys = ("foreground", "frame", "accent", "border")
    if any(not re.fullmatch(r"#[0-9a-fA-F]{6}", palette.get(key, "")) for key in keys):
        raise ValueError("Invalid theme color")

    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "myarchlinux"
    config.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", dir=config, delete=False) as file:
        json.dump({key: palette[key] for key in keys}, file)
        file.flush()
        os.fsync(file.fileno())
        temporary = Path(file.name)
    temporary.replace(config / "terminal-colors.json")

    expression = (
        'hl.config({ general = { col = { active_border = "rgb('
        + palette["accent"][1:] + ')", inactive_border = "rgb('
        + palette["border"][1:] + ')" } } })'
    )
    result = subprocess.run(["hyprctl", "eval", expression], capture_output=True, text=True, timeout=5)
    if result.returncode or result.stdout.strip() != "ok":
        raise RuntimeError(result.stderr.strip() or result.stdout.strip() or "Hyprland rejected the theme")


if __name__ == "__main__":
    try:
        main()
    except (IndexError, ValueError, OSError, RuntimeError, subprocess.TimeoutExpired) as error:
        print(f"Theme: {error}", file=sys.stderr)
        sys.exit(1)
