#!/usr/bin/env python3
"""Copy a numeric verification code privately and clear it only if unchanged."""
import os
import re
import subprocess
import sys
import time

CODE = re.compile(r'^[0-9]{4,10}$')


def copy(code):
    subprocess.run(['wl-copy', '--sensitive'], input=code, text=True, check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=4)


def clear_if_unchanged(code):
    try:
        current = subprocess.run(['wl-paste', '--no-newline'], capture_output=True,
                                 text=True, check=True, timeout=3).stdout
        if current == code:
            subprocess.run(['wl-copy', '--clear'], stdout=subprocess.DEVNULL,
                           stderr=subprocess.DEVNULL, check=True, timeout=3)
    except (OSError, subprocess.SubprocessError):
        pass


def main():
    code = sys.stdin.read(32).strip()
    if not CODE.fullmatch(code):
        return 1
    if sys.argv[1:] == ['--wait']:
        time.sleep(60)
        clear_if_unchanged(code)
        return 0
    if sys.argv[1:]:
        return 1
    try:
        copy(code)
        child = subprocess.Popen([sys.executable, os.path.abspath(__file__), '--wait'],
                                 stdin=subprocess.PIPE, stdout=subprocess.DEVNULL,
                                 stderr=subprocess.DEVNULL, start_new_session=True, text=True)
        child.stdin.write(code)
        child.stdin.close()
    except (OSError, subprocess.SubprocessError):
        clear_if_unchanged(code)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
