#!/usr/bin/env python3
"""Read or change the Hyprland animation switch, then verify the result."""
import argparse
import json
import subprocess
import sys

HYPRCTL = "/usr/bin/hyprctl"


def query():
    reply = subprocess.run([HYPRCTL, "-j", "getoption", "animations:enabled"],
                           capture_output=True, text=True, timeout=3, check=True)
    value = json.loads(reply.stdout).get("bool")
    if type(value) is not bool:
        raise ValueError("Hyprland did not return an animation state")
    return value


def apply(value):
    if query() != value:
        expression = "hl.config({ animations = { enabled = %s } })" % ("true" if value else "false")
        result = subprocess.run([HYPRCTL, "eval", expression], capture_output=True,
                                text=True, timeout=3, check=True)
        if result.stdout.strip() != "ok":
            raise ValueError("Hyprland did not accept the animation setting")
    actual = query()
    if actual != value:
        raise ValueError("Hyprland did not retain the animation setting")
    return actual


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("read", "on", "off"))
    args = parser.parse_args()
    try:
        value = query() if args.action == "read" else apply(args.action == "on")
        print(json.dumps({"enabled": value}))
        return 0
    except (OSError, ValueError, json.JSONDecodeError, subprocess.SubprocessError):
        print(json.dumps({"error": "unavailable"}))
        return 1


if __name__ == "__main__":
    sys.exit(main())
