#!/usr/bin/env python3
"""Compare a minimal, synthetic Qt scene using the existing RGBA comparator."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
from repeat import compare

HERE = Path(__file__).resolve().parent

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--runs', type=int, default=5)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    if args.runs < 2:
        parser.error('at least two runs are needed')
    output = args.output.resolve()
    if HERE.parent.resolve() == output or HERE.parent.resolve() in output.parents:
        parser.error('output must be outside the visual laboratory')
    output.mkdir(parents=True, exist_ok=False)
    for i in range(args.runs):
        with tempfile.TemporaryDirectory(prefix='myarch37-primitive-') as home:
            env = {'HOME': home, 'PATH': '/usr/bin:/bin', 'LANG': 'C', 'XDG_RUNTIME_DIR': home,
                   'XDG_CONFIG_HOME': home+'/config', 'XDG_CACHE_HOME': home+'/cache',
                   'DBUS_SESSION_BUS_ADDRESS': 'unix:path=/nonexistent', 'QT_QPA_PLATFORM': 'offscreen',
                   'QT_QUICK_BACKEND': 'software', 'QT_SCALE_FACTOR': '1'}
            run = subprocess.run(['/usr/lib/qt6/bin/qmltestrunner', '-input', str(HERE/'primitives')],
                                 cwd=home, env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=30)
            if run.returncode:
                raise RuntimeError(run.stdout)
            dest = output/str(i); dest.mkdir()
            (dest/'capture.log').write_text(run.stdout)
            for name in ('primitive-0.png','primitive-1.png','composition-0.png','composition-1.png',
                         'composition-2.png','composition-3.png'):
                shutil.copy2(Path(home)/name, dest/name)
    rows=[]
    for name in ('primitive-0.png','primitive-1.png','composition-0.png','composition-1.png',
                 'composition-2.png','composition-3.png'):
        for i in range(1,args.runs):
            row={'file':name,'run':i}; row.update(compare(output/'0'/name,output/str(i)/name)); rows.append(row)
    (output/'results.json').write_text(json.dumps(rows,indent=2)+'\n')
    for row in rows:
        print(row['file'], row['run'], 'changed_pixels',row['different_pixels'],'bbox',row['bbox'])

if __name__ == '__main__':
    main()
