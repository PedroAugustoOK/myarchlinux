"""Apply the optional theme policy and refresh an existing Helium session."""
import os
from pathlib import Path
import subprocess

WRITER = Path("/usr/local/libexec/myarch-browser-theme-policy")
HELIUM = Path("/usr/bin/helium-browser")
HELIUM_BINARY = Path("/opt/helium-browser-bin/helium")


def helium_running(proc_root=Path("/proc")):
    for process in proc_root.iterdir():
        if not process.name.isdecimal():
            continue
        try:
            if process.stat().st_uid != os.getuid() or (process / "exe").readlink() != HELIUM_BINARY:
                continue
            args = (process / "cmdline").read_bytes().split(b"\0")[1:]
            if args and not any(arg.startswith((b"--type=", b"--user-data-dir")) for arg in args):
                return True
        except OSError:
            continue
    return False


def apply_helium(accent):
    if not HELIUM.is_file() or not WRITER.is_file():
        return "unavailable"
    try:
        subprocess.run(["/usr/bin/sudo", "-n", str(WRITER), accent[1:].lower()],
                       check=True, timeout=2, stdin=subprocess.DEVNULL,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except (OSError, subprocess.SubprocessError):
        return "failed"

    try:
        if helium_running():
            subprocess.run([str(HELIUM), "--refresh-platform-policy", "--no-startup-window"],
                           check=True, timeout=3, stdin=subprocess.DEVNULL,
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            return "applied"
    except (OSError, subprocess.SubprocessError):
        return "refresh-failed"
    return "saved"
