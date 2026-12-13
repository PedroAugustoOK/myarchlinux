#!/usr/bin/env python3
"""Read only the focused Hyprland window's internal fullscreen state."""
import json
import subprocess


def classify(window):
    if not isinstance(window, dict):
        return None
    if not window:
        return False
    mode = window.get('fullscreen')
    if type(mode) is not int or mode not in (0, 1, 2, 3):
        return None
    return bool(mode & 2)


def main():
    try:
        output = subprocess.check_output(['/usr/bin/hyprctl', '-j', 'activewindow'],
                                         stderr=subprocess.DEVNULL, timeout=3)
        state = classify(json.loads(output))
    except (OSError, ValueError, subprocess.SubprocessError):
        state = None
    print('unknown' if state is None else 'true' if state else 'false')


if __name__ == '__main__':
    main()
