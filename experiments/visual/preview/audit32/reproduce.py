"""Rerun existing capture scripts in a disposable copy; report changed PNG hashes."""
from pathlib import Path
import hashlib
import shutil
import subprocess
import tempfile

source = Path(__file__).resolve().parents[2]
scripts = [
    'capture.sh', 'capture-dashboard.sh', 'capture-calendar.sh', 'capture-panels.sh',
    'capture-notification-center.sh', 'capture-launcher.sh', 'capture-clipboard.sh',
    'capture-action-menus.sh', 'capture-system-usage.sh', 'capture-tray-menu.sh',
    'capture-wallpaper.sh', 'capture-transient.sh',
]


def hashes(directory):
    return {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in directory.glob('*.png')}


with tempfile.TemporaryDirectory(prefix='myarch32-recapture-') as tmp:
    lab = Path(tmp) / 'experiments' / 'visual'
    lab.parent.mkdir(parents=True)
    shutil.copytree(source, lab)
    references = lab / 'preview' / 'references'
    failed = False
    for script in scripts:
        before = hashes(references)
        try:
            run = subprocess.run([str(lab / 'preview' / script)], cwd=lab, text=True,
                                 stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=50)
            after = hashes(references)
            changed = sorted(name for name in after if before.get(name) != after[name])
            totals = [line for line in run.stdout.splitlines() if 'Totals:' in line or 'FAIL!' in line or 'QWARN' in line]
            print(script, 'exit', run.returncode, 'changed', len(changed), *totals, 'FILES=' + ','.join(changed), flush=True)
            failed |= run.returncode != 0
        except subprocess.TimeoutExpired:
            print(script, 'TIMEOUT', flush=True)
            failed = True
    if failed:
        raise SystemExit(1)
