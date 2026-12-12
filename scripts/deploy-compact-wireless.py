#!/usr/bin/env python3
"""Stage and atomically exchange the reviewed wireless shell snapshot."""
import argparse
import ctypes
import hashlib
import os
from pathlib import Path
import shutil
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'experiments/visual/straight-bar'
EXPECTED = {
    'BluetoothPanel.qml': 'dbe985a95afbb887609209d077949a69dba11c510ba582e54e15c8d63cda7f12',
    'RadioDetails.qml': '650eb0a76c7976e77f055630e793ce3be80ad178500cc14eb96fd387f522fa8c',
    'RadioPanel.qml': '464653d804f32bd56f39b22be9cf9d960b850ac425ee1d4b45f1c87e6f6a8648',
    'WifiPanel.qml': 'a46b63346066f373bd7aa69e9c547973cafb194349968b5ce2797f8059455ba5',
    'shell.qml': '1dbf588640b68b6758e641b4e0ca2f5174b7c954702def081b00e860dbf2848c',
}

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base', type=Path, default=Path('/usr/local/share/myarchlinux'),
                        help='installation root; override only for an isolated test')
    base = parser.parse_args().base.resolve()
    live = base / 'experiments/visual/straight-bar'
    if not live.is_dir():
        raise SystemExit('Installed shell directory is missing')
    for name, expected in EXPECTED.items():
        if digest(live / name) != expected:
            raise SystemExit(f'Installed {name} has changed; reconcile before deployment')
        if not (SOURCE / name).is_file():
            raise SystemExit(f'Updated {name} is missing')
    backups = base / 'wireless-backups'
    backups.mkdir(exist_ok=True)
    snapshot = Path(tempfile.mkdtemp(prefix='compact-', dir=backups))
    staged = snapshot / 'straight-bar'
    shutil.copytree(live, staged, symlinks=True)
    for name in EXPECTED:
        shutil.copy2(SOURCE / name, staged / name)
    rename = ctypes.CDLL(None, use_errno=True).renameat2
    rename.argtypes = [ctypes.c_int, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p, ctypes.c_uint]
    rename.restype = ctypes.c_int
    if rename(-100, os.fsencode(live), -100, os.fsencode(staged), 2):
        raise OSError(ctypes.get_errno(), 'Atomic snapshot exchange failed')
    print(f'Previous complete shell snapshot: {staged}', flush=True)
    # The watcher tracks the old inode, now in the backup directory.
    os.utime(staged / 'shell.qml', None)
    for name in EXPECTED:
        if digest(live / name) != digest(SOURCE / name):
            raise SystemExit(f'Installed {name} failed verification; retain snapshot and investigate')
    print('Files installed and verified; check shell logs and actual panel interaction.')

if __name__ == '__main__':
    main()
