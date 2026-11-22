#!/usr/bin/env python3
"""Repeat existing isolated capture pipelines without touching tracked references."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile

SOURCE = Path(__file__).resolve().parents[2]
GROUPS = {
    'music': ('capture-panels', 'music-', 'scene', 'img.save("experiments/visual/preview/references/"+name+".png")', 'name'),
    'tray': ('capture-tray-menu', 'tray-menu-', 's', 'img.save("experiments/visual/preview/references/tray-menu-"+name+".png")', '"tray-menu-"+name'),
    'wallpaper': ('capture-wallpaper', 'wallpaper-', 's', 'image.save("experiments/visual/preview/references/wallpaper-"+name+".png")', '"wallpaper-"+name'),
    'calendar': ('capture-calendar', 'calendar-', 'scene', 'img.save("experiments/visual/preview/references/"+name+".png")', 'name'),
}
GRAB = {'music': 'let img=grabImage(scene);', 'tray': 'let img=grabImage(s),',
        'wallpaper': 'let image=grabImage(s);', 'calendar': 'let img=grabImage(scene);'}


def pixels(path):
    data = path.read_bytes()
    if data[:8] != b'\x89PNG\r\n\x1a\n':
        raise ValueError('not a PNG: ' + str(path))
    if data[24] > 8:
        raise ValueError('comparison only supports PNG samples of at most 8 bits')
    width, height = struct.unpack('>II', data[16:24])
    raw = subprocess.run(['magick', str(path), '-alpha', 'on', '-depth', '8', 'rgba:-'],
                         check=True, stdout=subprocess.PIPE).stdout
    if len(raw) != width * height * 4:
        raise ValueError('unexpected RGBA data size')
    return width, height, raw


def compare(first, second):
    a, b = first.read_bytes(), second.read_bytes()
    w, h, x = pixels(first)
    w2, h2, y = pixels(second)
    result = {'sha256_a': hashlib.sha256(a).hexdigest(), 'sha256_b': hashlib.sha256(b).hexdigest(),
              'dimensions_a': [w, h], 'dimensions_b': [w2, h2], 'bytes_equal': a == b}
    if (w, h) != (w2, h2):
        result.update(pixels_equal=False, different_pixels=None, bbox=None, max_channel_delta=None)
        return result
    xs, ys = [], []
    max_delta = 0
    for row in range(h):
        start = row * w * 4
        if x[start:start+w*4] == y[start:start+w*4]:
            continue
        for col in range(w):
            i = start + col * 4
            if x[i:i+4] != y[i:i+4]:
                xs.append(col); ys.append(row)
                max_delta = max(max_delta, *(abs(a-b) for a, b in zip(x[i:i+4], y[i:i+4])))
    result.update(pixels_equal=not xs, different_pixels=len(xs),
                  bbox=[min(xs), min(ys), max(xs)+1, max(ys)+1] if xs else None,
                  max_channel_delta=max_delta)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--groups', nargs='+', choices=GROUPS, default=list(GROUPS))
    parser.add_argument('--runs', type=int, default=5)
    parser.add_argument('--settle-loader', action='store_true', help='require Loader opacity 1 before capture')
    parser.add_argument('--output', type=Path, required=True, help='new output directory for captured evidence')
    args = parser.parse_args()
    if args.runs < 2:
        parser.error('at least two runs are needed')
    out = args.output.resolve()
    if SOURCE.resolve() == out or SOURCE.resolve() in out.parents:
        parser.error('output must be outside the visual laboratory')
    out.mkdir(parents=True, exist_ok=False)
    manifest = {
        'revision': subprocess.check_output(['git', '-C', str(SOURCE), 'rev-parse', 'HEAD'], text=True).strip(),
        'working_tree_dirty': bool(subprocess.check_output(['git', '-C', str(SOURCE), 'status', '--porcelain'], text=True)),
        'python': sys.version.split()[0],
        'imagemagick': subprocess.check_output(['magick', '-version'], text=True).splitlines()[0],
        'groups': args.groups, 'runs': args.runs, 'settle_loader': args.settle_loader, 'fixture_sha256': {},
        'environment': 'capture scripts: isolated HOME/XDG, inaccessible D-Bus, C locale, offscreen/software, scale 1',
    }
    (out/'manifest.json').write_text(json.dumps(manifest, indent=2)+'\n')
    records = []
    with tempfile.TemporaryDirectory(prefix='myarch36-lab-') as tmp:
        lab = Path(tmp) / 'experiments' / 'visual'
        lab.parent.mkdir(parents=True)
        shutil.copytree(SOURCE, lab)
        preview = lab / 'preview'
        for group in args.groups:
            folder, prefix, scene, needle, expression = GROUPS[group]
            fixture = next((preview / folder).glob('*.qml'))
            original = fixture.read_text()
            manifest['fixture_sha256'][group] = hashlib.sha256(original.encode()).hexdigest()
            (out/'manifest.json').write_text(json.dumps(manifest, indent=2)+'\n')
            if original.count(needle) != 1:
                raise ValueError('capture statement must match exactly once: '+str(fixture))
            # The second sample is taken in the same process and same live scene after 100 ms.
            extra = ('\n        wait(100); console.log("AUDIT36_REPEAT_STATE", '+expression+
                     ', "loaderOpacity", auditLoader.opacity, "inputFocus", '
                     'auditItem.initialFocusItem ? auditItem.initialFocusItem.activeFocus : "n/a", '
                     '"selection", auditItem.selectedIndex, "scroll", auditItem.contentX, '
                     '"menuDepth", auditItem.menuStack ? auditItem.menuStack.length : "n/a", '
                     '"slide", auditItem.contentSlideX); grabImage('+scene+
                     ').save("experiments/visual/preview/references/"+'+expression+'+"-repeat.png")')
            state = ('let auditPill='+scene+'.controller.activeIslandTarget==="right" ? '+scene+'.rightPill : '+scene+'.centerPill; '
                     'let auditItem=auditPill.activeItem, auditLoader=auditItem.parent; '
                     'console.log("AUDIT36_STATE", '+expression+', "panel", '+scene+
                     '.controller.currentPanel, "animations", '+scene+'.animationsEnabled, "sceneFocus", '+scene+
                     '.activeFocus, "requestedFont", "Geist", "resolvedFont", '+scene+'.clock.resolvedFontFamily, '
                     '"loaderOpacity", auditLoader.opacity, "mediaMode", '+scene+'.mediaMode, '
                     '"inputFocus", auditItem.initialFocusItem ? auditItem.initialFocusItem.activeFocus : "n/a", '
                     '"selection", auditItem.selectedIndex, "scroll", auditItem.contentX, '
                     '"menuDepth", auditItem.menuStack ? auditItem.menuStack.length : "n/a", "slide", auditItem.contentSlideX)\n        ')
            if args.settle_loader:
                # Probe an extra frame interval after the observable final value.
                state += 'tryVerify(()=>auditLoader.opacity===1,2000); wait(50);\n        '
            marker = GRAB[group]
            if original.count(marker) != 1:
                raise ValueError('grab statement must match exactly once: '+str(fixture))
            fixture.write_text(original.replace(needle, needle + extra).replace(marker, state + marker))
            for run in range(args.runs):
                ref = preview / 'references'
                for p in ref.glob(prefix+'*.png'):
                    p.unlink()
                process = subprocess.run([str(preview/(folder+'.sh'))], cwd=lab, text=True,
                                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=50)
                if process.returncode:
                    raise RuntimeError(group+' run '+str(run)+' failed:\n'+process.stdout)
                run_dir = out / group / str(run)
                run_dir.mkdir(parents=True)
                (run_dir/'capture.log').write_text(process.stdout)
                for p in ref.glob(prefix+'*.png'):
                    shutil.copy2(p, run_dir/p.name)
                print(group, 'run', run+1, 'captured', flush=True)
            fixture.write_text(original)
            root = out/group
            for first in sorted((root/'0').glob(prefix+'*.png')):
                if first.stem.endswith('-repeat'):
                    continue
                for run in range(args.runs):
                    current = root/str(run)/first.name
                    repeated = current.with_name(current.stem+'-repeat.png')
                    for kind, left, right in [('same-process', current, repeated)] + (
                            [('between-processes', first, current)] if run else []):
                        if not right.exists():
                            raise RuntimeError('missing capture '+str(right))
                        record = {'group':group, 'file':first.name, 'run':run, 'experiment':kind}
                        record.update(compare(left,right))
                        records.append(record)
                        if not record['pixels_equal']:
                            diff = out / 'differences' / group / str(run) / (kind+'-'+first.name)
                            diff.parent.mkdir(parents=True, exist_ok=True)
                            result = subprocess.run(['magick', 'compare', '-compose', 'src', str(left), str(right), str(diff)],
                                                    stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
                            if result.returncode not in (0, 1):
                                raise RuntimeError('failed to produce difference image')
            print(group, 'compared', flush=True)
    (out/'results.json').write_text(json.dumps(records, indent=2)+'\n')
    for group in args.groups:
        for kind in ('same-process', 'between-processes'):
            selected = [r for r in records if r['group']==group and r['experiment']==kind]
            print(group,kind,'pairs',len(selected),'pixel differences',sum(not r['pixels_equal'] for r in selected),
                  'byte-only differences',sum(r['pixels_equal'] and not r['bytes_equal'] for r in selected),flush=True)


if __name__ == '__main__':
    main()
