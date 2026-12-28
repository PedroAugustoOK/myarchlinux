"""Resolve the logical work area for native MyArch windows."""

import json
import subprocess
import sys


def monitor_for(monitors, selector):
    return (next((item for item in monitors if item["name"] == selector or item.get("id") == selector), None)
            or next((item for item in monitors if item["focused"]), None)
            or next(iter(monitors), None))


def usable_size(monitor, *, symmetric=False):
    width, height = monitor["width"], monitor["height"]
    if monitor["transform"] % 2:
        width, height = height, width
    left, top, right, bottom = monitor["reserved"]
    reserved_width = 2 * max(left, right) if symmetric else left + right
    reserved_height = 2 * max(top, bottom) if symmetric else top + bottom
    return (int(width / monitor["scale"]) - reserved_width - 16,
            int(height / monitor["scale"]) - reserved_height - 16)


def pop_size(monitor, width, height):
    available_width, available_height = usable_size(monitor)
    requested_width = width or min(1300, round(available_width * 0.8))
    requested_height = height or min(900, round(available_height * 0.8))
    return min(requested_width, available_width), min(requested_height, available_height)


def main():
    try:
        monitor_id, width, height = map(int, sys.argv[1:])
        outputs = json.loads(subprocess.check_output(["hyprctl", "-j", "monitors"], text=True, timeout=4))
        monitor = monitor_for(outputs, monitor_id)
        if monitor is None:
            return 1
        size = pop_size(monitor, width, height)
        if min(size) < 1:
            return 1
        print(*size)
    except (OSError, subprocess.SubprocessError, TypeError, ValueError, KeyError, ZeroDivisionError):
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
