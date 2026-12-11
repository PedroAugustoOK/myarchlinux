#!/usr/bin/env python3
"""Use the shell's level controls, retaining multimedia keys if it is absent."""
import argparse
from pathlib import Path
import subprocess
import sys


SHELL = Path(__file__).resolve().parent.parent / "straight-bar/shell.qml"
ACTIONS = {
    "volume-up": (("audio", "adjustOutput", "5"),
                  ("wpctl", "set-volume", "-l", "1", "@DEFAULT_AUDIO_SINK@", "5%+")),
    "volume-down": (("audio", "adjustOutput", "-5"),
                    ("wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%-")),
    "volume-mute": (("audio", "toggleOutputMute"),
                    ("wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle")),
    "brightness-up": (("brightness", "adjust", "5"),
                      ("brightnessctl", "-e4", "-n2", "set", "5%+")),
    "brightness-down": (("brightness", "adjust", "-5"),
                        ("brightnessctl", "-e4", "-n2", "set", "5%-")),
}


def perform(action):
    ipc, fallback = ACTIONS[action]
    try:
        result = subprocess.run(["quickshell", "ipc", "-p", str(SHELL), "call", *ipc],
                                capture_output=True, text=True, timeout=3)
        if result.returncode == 0 and result.stdout.strip() == "true":
            return 0
    except subprocess.TimeoutExpired:
        # The request might already have been applied: do not change it twice.
        print("MyArch level control timed out; state is unknown", file=sys.stderr)
        return 1
    except OSError:
        pass
    try:
        return subprocess.run(fallback, timeout=5).returncode
    except (OSError, subprocess.SubprocessError) as error:
        print(f"MyArch level control failed: {error}", file=sys.stderr)
        return 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=ACTIONS)
    return perform(parser.parse_args().action)


if __name__ == "__main__":
    sys.exit(main())
