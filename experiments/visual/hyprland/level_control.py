#!/usr/bin/env python3
"""Use the shell's level controls, retaining multimedia keys if it is absent."""
import os
import socket
import sys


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


def socket_request(action):
    runtime = os.environ.get("XDG_RUNTIME_DIR")
    display = os.path.basename(os.environ.get("WAYLAND_DISPLAY", ""))
    if not runtime or not display:
        return None
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as client:
        client.settimeout(3)
        try:
            client.connect(os.path.join(runtime, f"myarch-level-{display}.sock"))
        except OSError:
            return None  # No request was sent. Try the original IPC.
        client.sendall(action.encode("ascii") + b"\n")
        with client.makefile("rb") as reply:
            result = reply.readline(7)
        if result not in (b"true\n", b"false\n"):
            raise OSError("invalid or missing level response")
        return result == b"true\n"


def perform(action):
    ipc, fallback = ACTIONS[action]
    try:
        accepted = socket_request(action)
    except OSError:
        # A lost reply does not mean the shell discarded the request.
        print("MyArch level request failed; state is unknown", file=sys.stderr)
        return 1
    if accepted is True:
        return 0

    import subprocess

    if accepted is None:
        hypr_dir = os.path.dirname(os.path.realpath(__file__))
        shell = os.path.join(os.path.dirname(hypr_dir), "straight-bar", "shell.qml")
        try:
            result = subprocess.run(["quickshell", "ipc", "-p", shell, "call", *ipc],
                                    capture_output=True, text=True, timeout=3)
            if result.returncode == 0 and result.stdout.strip() == "true":
                return 0
        except subprocess.TimeoutExpired:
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
    if len(sys.argv) == 2 and sys.argv[1] in ACTIONS:
        return perform(sys.argv[1])
    help_requested = sys.argv[1:] in (["--help"], ["-h"])
    print(f"Usage: {sys.argv[0]} ACTION\nActions: {', '.join(ACTIONS)}",
          file=sys.stdout if help_requested else sys.stderr)
    return 0 if help_requested else 2


if __name__ == "__main__":
    sys.exit(main())
