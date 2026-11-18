"""Compare repeated synthetic QML captures without changing repository references."""
from pathlib import Path
import shutil
import subprocess
import tempfile

source = Path(__file__).resolve().parents[2]
scripts = ['capture-panels.sh', 'capture-tray-menu.sh', 'capture-wallpaper.sh']
with tempfile.TemporaryDirectory(prefix='myarch32-repeat-') as tmp:
    lab = Path(tmp) / 'experiments' / 'visual'
    lab.parent.mkdir(parents=True)
    shutil.copytree(source, lab)
    references = lab / 'preview' / 'references'
    for script in scripts:
        subprocess.run([str(lab / 'preview' / script)], stdout=subprocess.DEVNULL, check=True, timeout=50)
        first = {p.name: p.read_bytes() for p in references.glob('*.png')}
        subprocess.run([str(lab / 'preview' / script)], stdout=subprocess.DEVNULL, check=True, timeout=50)
        changed = [p for p in references.glob('*.png') if p.name in first and p.read_bytes() != first[p.name]]
        print(script, 'changed files:', len(changed), flush=True)
        for path in sorted(changed):
            previous = Path(tmp) / path.name
            previous.write_bytes(first[path.name])
            compare = subprocess.run(['magick', 'compare', '-metric', 'AE', str(previous), str(path), 'null:'],
                                     stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
            if compare.returncode not in (0, 1):
                raise RuntimeError(compare.stderr)
            print(path.name, 'ImageMagick AE:', compare.stderr.strip(), flush=True)
