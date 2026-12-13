#!/usr/bin/env python3
"""Permit the shell to own the notification name only if free or already its own."""
import os
import shlex
import subprocess
import sys

BUS = 'org.freedesktop.DBus'
PATH = '/org/freedesktop/DBus'
NAME = 'org.freedesktop.Notifications'


def call(method, *args):
    result = subprocess.run(['/usr/bin/busctl', '--user', 'call', BUS, PATH, BUS, method, *args],
                            capture_output=True, text=True, check=True, timeout=3)
    return shlex.split(result.stdout)


def can_enable():
    owned = call('NameHasOwner', 's', NAME)
    if owned == ['b', 'false']:
        return True
    if owned != ['b', 'true']:
        return False
    owner = call('GetNameOwner', 's', NAME)
    if len(owner) != 2 or owner[0] != 's':
        return False
    pid = call('GetConnectionUnixProcessID', 's', owner[1])
    return len(pid) == 2 and pid[0] == 'u' and int(pid[1]) == os.getppid()


if __name__ == '__main__':
    try:
        print('yes' if can_enable() else 'no')
    except (OSError, ValueError, subprocess.SubprocessError):
        print('no')
        sys.exit(1)
