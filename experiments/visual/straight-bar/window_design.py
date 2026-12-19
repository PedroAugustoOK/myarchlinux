#!/usr/bin/env python3
"""Read Hyprland window geometry and apply an optional corner preference."""
import argparse
import json
import subprocess
import sys


def hyprctl(*args):
    return subprocess.check_output(["/usr/bin/hyprctl", *args],
                                   stderr=subprocess.DEVNULL, timeout=3, text=True)


def read_geometry():
    raw = hyprctl("-j", "--batch", "getoption decoration:rounding; getoption general:border_size").lstrip()
    decoder = json.JSONDecoder()
    first, end = decoder.raw_decode(raw)
    remainder = raw[end:].lstrip()
    second, end = decoder.raw_decode(remainder)
    radius, border = first["int"], second["int"]
    if (remainder[end:].strip() or type(radius) is not int or type(border) is not int
            or not 0 <= radius <= 100 or not 0 <= border <= 20):
        raise ValueError("invalid geometry")
    return {"radius": radius, "border": border}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("radius", nargs="?", type=int)
    requested = parser.parse_args().radius
    if requested is not None and not 0 <= requested <= 100:
        parser.error("radius must be between 0 and 100")
    try:
        geometry = read_geometry()
        if requested is not None and geometry["radius"] != requested:
            reply = hyprctl("eval", f"hl.config({{ decoration = {{ rounding = {requested} }} }})")
            if reply.strip() != "ok":
                raise ValueError("compositor rejected rounding")
            geometry = read_geometry()
            if geometry["radius"] != requested:
                raise ValueError("compositor did not apply rounding")
        print(json.dumps(geometry))
    except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError):
        print("Window geometry unavailable", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
