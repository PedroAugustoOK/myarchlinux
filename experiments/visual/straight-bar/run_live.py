#!/usr/bin/env python3
"""Start the experimental MyArch bar in the current local Hyprland session."""

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys


SHELL = Path(__file__).resolve().with_name("shell.qml")
ADAPTERS = {
    "MYARCH_AUDIO": "pipewire",
    "MYARCH_WIFI": "networkmanager",
    "MYARCH_BLUETOOTH": "bluez",
    "MYARCH_MONITORS": "hyprland",
    "MYARCH_TRAY": "status-notifier",
    "MYARCH_LAUNCHER": "session",
    "MYARCH_LAUNCHER_TEST_PROFILE": "",
    "QT_QPA_PLATFORM": "wayland",
}


def query(*command):
    result = subprocess.run(command, text=True, capture_output=True, timeout=4, check=True)
    return result.stdout.strip()


def check_session():
    runtime = os.environ.get("XDG_RUNTIME_DIR")
    display = os.environ.get("WAYLAND_DISPLAY")
    instance = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE")
    if not runtime or not display or not instance or not Path(runtime, display).is_socket():
        raise RuntimeError("Run this command from a local terminal in your Hyprland session.")
    missing = [program for program in ("quickshell", "hyprctl", "busctl") if shutil.which(program) is None]
    if missing:
        raise RuntimeError("Missing programs: " + ", ".join(missing))
    if not json.loads(query("hyprctl", "-j", "monitors")):
        raise RuntimeError("Hyprland reported no active outputs.")
    try:
        import gi

        gi.require_version("GioUnix", "2.0")
    except (ImportError, ValueError) as error:
        raise RuntimeError("The live launcher needs Python PyGObject and GioUnix 2.0.") from error


def notification_available():
    result = query("busctl", "--user", "call", "org.freedesktop.DBus", "/org/freedesktop/DBus",
                   "org.freedesktop.DBus", "NameHasOwner", "s", "org.freedesktop.Notifications")
    if result not in ("b true", "b false"):
        raise RuntimeError("Could not check the notification service on the session bus.")
    return result == "b false"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="check the session without opening the bar")
    parser.add_argument("--notifications", action="store_true", help="receive notifications when the D-Bus name is free")
    options = parser.parse_args()
    check_session()
    available = notification_available()
    if options.notifications and not available:
        raise RuntimeError("This session already has a notification service. Start without --notifications to use it.")
    backlight = bool(shutil.which("brightnessctl"))
    if options.check:
        print("MyArch live preflight passed.")
        print("Notifications:", "name available" if available else "another service is running")
        print("Backlight tool:", "available" if backlight else "brightnessctl unavailable")
        return
    environment = {
        **os.environ, **ADAPTERS,
        "MYARCH_BACKLIGHT": "brightnessctl" if backlight else "",
        "MYARCH_NOTIFICATIONS": "native" if options.notifications else "disabled",
    }
    os.execvpe("quickshell", ["quickshell", "-n", "-p", str(SHELL)], environment)


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, ValueError, subprocess.SubprocessError) as error:
        print(f"MyArch live: {error}", file=sys.stderr)
        sys.exit(1)
