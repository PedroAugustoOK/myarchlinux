#!/usr/bin/env python3
"""Read the effective Hyprland window geometry after configuration reload."""
import json
import subprocess
import sys


def main():
    try:
        raw = subprocess.check_output(
            ["/usr/bin/hyprctl", "-j", "--batch",
             "getoption decoration:rounding; getoption general:border_size"],
            stderr=subprocess.DEVNULL, timeout=3, text=True)
        decoder = json.JSONDecoder()
        first, end = decoder.raw_decode(raw.lstrip())
        remainder = raw.lstrip()[end:].lstrip()
        second, end = decoder.raw_decode(remainder)
        if remainder[end:].strip():
            raise ValueError("unexpected data")
        radius, border = first["int"], second["int"]
        if type(radius) is not int or type(border) is not int or not 0 <= radius <= 100 or not 0 <= border <= 20:
            raise ValueError("invalid geometry")
        print(json.dumps({"radius": radius, "border": border}))
    except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError):
        print("Window geometry unavailable", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
