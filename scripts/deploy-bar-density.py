#!/usr/bin/env python3
"""Stage and atomically exchange the reviewed bar density shell snapshot."""
import argparse
import ctypes
import hashlib
import os
from pathlib import Path
import shutil
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'experiments/visual/straight-bar'
EXPECTED = {'shell.qml': '3c230d7ebf4fe3b40d2317a727f191c7bdf7f7a5695416ad4a9045d9501ce0c0', 'VolumePanel.qml': 'f7e78110eeedeeed88ac081ee306ba476d78f9d7faf1e319bb90f1d43b73c483', 'MonitorPanel.qml': 'eb054b7b818f2b976bbe4f4b1286e210e55126dd933e439bd8f7d55aa7c57cfc', 'NotificationsPanel.qml': '05748c816b8d8402815b01e678b70c02ef9093adbb3faa5c4557abaddafcc519', 'AgentPanel.qml': '0d6d240c2760aa4c658b99a23af1cf64dac6983bde462a620ef441aedbbfaa80', 'TrayPanel.qml': '1baceec28a29e3e859c87935ad411d1a232427c81fcb0c80d0de8888bc1f0502', 'AppearanceGallery.qml': '03e0c5b04322a93ed12718b94973bc44c0d7a6fb1953730bb338920a72ec49e1', 'ScreenRecordPanel.qml': '5aef44a052cef77e8650d213ae504343e7e6f49d472e10ee91b4e04f174eb6f9'}

# Preserve the installed process-selection implementation; apply only reviewed
# font-size substitutions to that file, whose original digest is checked below.
RESOURCE_CHANGES = (
    ('font.pixelSize: panel.compact ? 16 : 19', 'font.pixelSize: panel.compact ? 16 : 17', 1),
    ('font.pixelSize: panel.compact ? 13 : 17', 'font.pixelSize: panel.compact ? 13 : 14', 1),
    ('font.pixelSize: panel.compact ? 13 : 26', 'font.pixelSize: panel.compact ? 13 : 22', 1),
    ('font.pixelSize: 17', 'font.pixelSize: 15', 2),
)

def resource_density(data):
    for old, new, count in RESOURCE_CHANGES:
        if data.count(old) != count:
            raise SystemExit('Resource panel content changed; reconcile before deployment')
        data = data.replace(old, new)
    return data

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
    resource = live / 'ResourcePanel.qml'
    if digest(resource) != '57213e33dc428992f620f847762a00b16069ce199e223b1d6132ba05491265ac':
        raise SystemExit('Installed ResourcePanel.qml has changed; reconcile before deployment')
    updated_resource = resource_density(resource.read_text())
    backups = base / 'bar-density-backups'
    backups.mkdir(exist_ok=True)
    snapshot = Path(tempfile.mkdtemp(prefix='density-', dir=backups))
    staged = snapshot / 'straight-bar'
    shutil.copytree(live, staged, symlinks=True)
    for name in EXPECTED:
        shutil.copy2(SOURCE / name, staged / name)
    (staged / 'ResourcePanel.qml').write_text(updated_resource)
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
    if (live / 'ResourcePanel.qml').read_text() != updated_resource:
        raise SystemExit('Installed ResourcePanel.qml failed verification; retain snapshot and investigate')
    print('Files installed and verified; check shell logs and actual panel interaction.')

if __name__ == '__main__':
    main()
