#!/usr/bin/env python3
"""Repeat existing isolated capture pipelines without touching tracked references."""
import argparse
from collections import Counter
import hashlib
import json
import math
from pathlib import Path
import re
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
PRIORITY = {'music': 'PanelsCapture::test_music_empty', 'tray': 'TrayMenuCapture::test_second',
            'wallpaper': 'WallpaperCapture::test_empty', 'calendar': 'CalendarCapture::test_three'}


def snapshot_differences(a, b, path=''):
    """Compare JSON values exactly; no rounding or tolerance is applied."""
    if type(a) is not type(b):
        return [{'path': path, 'a': a, 'b': b}]
    if isinstance(a, dict):
        out = []
        for key in sorted(a.keys() | b.keys()):
            child = path + '/' + key
            if key not in a or key not in b:
                out.append({'path': child, 'a': a.get(key), 'b': b.get(key), 'missing': True})
            else:
                out.extend(snapshot_differences(a[key], b[key], child))
        return out
    if isinstance(a, list):
        if len(a) != len(b):
            return [{'path': path + '/length', 'a': len(a), 'b': len(b)}]
        return [v for i, (x, y) in enumerate(zip(a, b))
                for v in snapshot_differences(x, y, path + '/' + str(i))]
    return [] if a == b else [{'path': path, 'a': a, 'b': b}]


def snapshot_for_capture(snapshots, filename, phase):
    label = Path(filename).stem
    if label not in snapshots or phase not in snapshots[label]:
        raise ValueError('missing snapshot for '+label+' ('+phase+')')
    return snapshots[label][phase]


def mapped_region(snapshot):
    n = snapshot['chain'][0]
    if n['basisX'] != [1, 0] or n['basisY'] != [0, 1]:
        raise ValueError('panel crop requires axis-aligned unit transform')
    x, y = map(math.floor, n['origin'])
    return [x, y, math.ceil(n['origin'][0] + n['width']) - x,
            math.ceil(n['origin'][1] + n['height']) - y]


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
        result.update(pixels_equal=False, different_pixels=None, bbox=None, max_channel_delta=None,
                      channel_delta_histogram=None, pixel_max_delta_histogram=None)
        return result
    xs, ys = [], []
    max_delta = 0
    channels = [Counter() for _ in range(4)]
    maxima = Counter()
    for row in range(h):
        start = row * w * 4
        if x[start:start+w*4] == y[start:start+w*4]:
            continue
        for col in range(w):
            i = start + col * 4
            if x[i:i+4] != y[i:i+4]:
                xs.append(col); ys.append(row)
                deltas = [abs(a-b) for a, b in zip(x[i:i+4], y[i:i+4])]
                for index, delta in enumerate(deltas):
                    if delta:
                        channels[index][delta] += 1
                pixel_max = max(deltas)
                maxima[pixel_max] += 1
                max_delta = max(max_delta, pixel_max)
    result.update(pixels_equal=not xs, different_pixels=len(xs),
                  bbox=[min(xs), min(ys), max(xs)+1, max(ys)+1] if xs else None,
                  max_channel_delta=max_delta,
                  channel_delta_histogram={name: dict(sorted(channel.items())) for name, channel in zip('RGBA',channels)},
                  pixel_max_delta_histogram=dict(sorted(maxima.items())))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--groups', nargs='+', choices=GROUPS, default=list(GROUPS))
    parser.add_argument('--runs', type=int, default=5)
    parser.add_argument('--settle-loader', action='store_true', help='require Loader opacity 1 before capture')
    parser.add_argument('--snapshot', action='store_true', help='record selected visual hierarchy properties before each grab')
    parser.add_argument('--snapshot-extra', action='store_true', help='take an additional diagnostic snapshot before the first')
    parser.add_argument('--sync-render', action='store_true', help='probe documented polish and rendering waits before grab')
    parser.add_argument('--request-frame', action='store_true', help='request a QQuickWindow update before waiting for rendering')
    parser.add_argument('--probe-opacity', action='store_true', help='probe a temporary item-opacity change and restore before grab')
    parser.add_argument('--priority', action='store_true', help='run only the priority fixture case for each group')
    parser.add_argument('--sample-pixels', action='store_true', help='log selected QImage pixels before PNG encoding for priority music/wallpaper')
    parser.add_argument('--probe-flat-artwork', action='store_true', help='replace Music artwork gradient stops in the disposable copy only')
    parser.add_argument('--original', action='store_true', help='run original fixture without instrumentation or second grab')
    parser.add_argument('--region', action='store_true', help='compare the mapped panel region cropped from each scene capture')
    parser.add_argument('--output', type=Path, required=True, help='new output directory for captured evidence')
    args = parser.parse_args()
    if args.runs < 2:
        parser.error('at least two runs are needed')
    if args.original and (args.snapshot or args.snapshot_extra or args.sync_render or args.settle_loader or args.region or args.probe_opacity or args.request_frame or args.sample_pixels or args.probe_flat_artwork):
        parser.error('--original cannot be combined with instrumentation')
    if args.snapshot_extra and not args.snapshot:
        parser.error('--snapshot-extra requires --snapshot')
    if args.region and not args.snapshot:
        parser.error('--region requires --snapshot')
    if args.request_frame and not args.sync_render:
        parser.error('--request-frame requires --sync-render')
    if args.sample_pixels and (not args.priority or any(g not in ('music','wallpaper') for g in args.groups)):
        parser.error('--sample-pixels requires --priority and music/wallpaper groups')
    if args.probe_flat_artwork and (not args.priority or args.groups != ['music']):
        parser.error('--probe-flat-artwork requires --priority --groups music')
    out = args.output.resolve()
    if SOURCE.resolve() == out or SOURCE.resolve() in out.parents:
        parser.error('output must be outside the visual laboratory')
    out.mkdir(parents=True, exist_ok=False)
    manifest = {
        'revision': subprocess.check_output(['git', '-C', str(SOURCE), 'rev-parse', 'HEAD'], text=True).strip(),
        'working_tree_dirty': bool(subprocess.check_output(['git', '-C', str(SOURCE), 'status', '--porcelain'], text=True)),
        'python': sys.version.split()[0],
        'imagemagick': subprocess.check_output(['magick', '-version'], text=True).splitlines()[0],
        'groups': args.groups, 'runs': args.runs, 'settle_loader': args.settle_loader, 'snapshot': args.snapshot,
        'priority': args.priority, 'original': args.original, 'sync_render': args.sync_render,
        'request_frame': args.request_frame, 'probe_opacity': args.probe_opacity,
        'snapshot_extra': args.snapshot_extra, 'region': args.region, 'sample_pixels': args.sample_pixels,
        'probe_flat_artwork': args.probe_flat_artwork, 'fixture_sha256': {},
        'environment': 'capture scripts: isolated HOME/XDG, inaccessible D-Bus, C locale, offscreen/software, scale 1',
    }
    (out/'manifest.json').write_text(json.dumps(manifest, indent=2)+'\n')
    records = []
    with tempfile.TemporaryDirectory(prefix='myarch36-lab-') as tmp:
        lab = Path(tmp) / 'experiments' / 'visual'
        lab.parent.mkdir(parents=True)
        shutil.copytree(SOURCE, lab)
        preview = lab / 'preview'
        if args.probe_flat_artwork:
            music = preview/'panels/Music.qml'
            source = music.read_text()
            manifest['probe_music_sha256_before'] = hashlib.sha256(source.encode()).hexdigest()
            for color in ('#765091', '#30243e'):
                if source.count(color) != 1:
                    raise ValueError('unexpected Music gradient fixture')
                source = source.replace(color, '#54406a')
            music.write_text(source)
            manifest['probe_music_sha256_after'] = hashlib.sha256(source.encode()).hexdigest()
            (out/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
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
            if args.sync_render:
                polish_target = scene+'.Window.window' if args.request_frame else scene
                state += ('let auditPolished=waitForPolish('+polish_target+',2000); console.log("AUDIT37_POLISH",auditPolished); '
                          'verify(auditPolished); ')
                if args.request_frame:
                    state += scene+'.Window.window.update(); '
                state += ('let auditRendered=waitForRendering('+scene+',2000); '
                          'console.log("AUDIT37_RENDERED",auditRendered); verify(auditRendered);\n        ')
            if args.probe_opacity:
                state += ('let auditOldOpacity=auditItem.opacity; auditItem.opacity=0.5; '
                          'auditItem.opacity=auditOldOpacity; verify(auditItem.opacity===auditOldOpacity);\n        ')
            if args.snapshot:
                if args.snapshot_extra:
                    state += ('console.log("AUDIT37_EXTRA "+JSON.stringify(audit37State('+expression+
                              ',"extra",auditItem,'+scene+',auditPill)));\n        ')
                state += ('console.log("AUDIT37_SNAPSHOT "+JSON.stringify(audit37State('+expression+
                          ',"first",auditItem,'+scene+',auditPill)));\n        ')
                extra = extra.replace('grabImage('+scene+')',
                    'console.log("AUDIT37_SNAPSHOT "+JSON.stringify(audit37State('+expression+
                    ',"repeat",auditItem,'+scene+',auditPill))); grabImage('+scene+')')
            marker = GRAB[group]
            if original.count(marker) != 1:
                raise ValueError('grab statement must match exactly once: '+str(fixture))
            prepared = original.replace(needle, needle + extra).replace(marker, state + marker)
            if args.sample_pixels:
                image_var = 'img' if group == 'music' else 'image'
                points = [(447,28),(646,35)] if group == 'music' else [(142,30),(216,45)]
                sample = ''.join('console.log("AUDIT38_PIXEL",'+expression+','+str(x)+','+str(y)+','+
                                 ','.join(image_var+'.'+c+'('+str(x)+','+str(y)+')' for c in ('red','green','blue','alpha'))+');\n        '
                                 for x,y in points)
                prepared = prepared.replace(needle, sample+needle, 1)
            if args.request_frame:
                prepared = prepared.replace('import QtTest\n', 'import QtTest\nimport QtQuick.Window\n', 1)
            if args.snapshot:
                method = '    function capture(' if group == 'calendar' else '    function save('
                if prepared.count(method) != 1:
                    raise ValueError('cannot insert snapshot helper: '+str(fixture))
                prepared = prepared.replace(method, (SOURCE/'preview/audit36/snapshot.qmlinc').read_text()+'\n'+method)
            fixture.write_text(original if args.original else prepared)
            for run in range(args.runs):
                ref = preview / 'references'
                for p in ref.glob(prefix+'*.png'):
                    p.unlink()
                if args.priority:
                    with tempfile.TemporaryDirectory(prefix='myarch37-case-') as home:
                        case_root = Path(home)
                        capture_root = case_root/'experiments/visual/preview/references'
                        capture_root.mkdir(parents=True)
                        env = {'HOME': home, 'PATH': '/usr/bin:/bin', 'LANG': 'C', 'XDG_RUNTIME_DIR': home,
                               'XDG_CONFIG_HOME': home+'/config', 'XDG_CACHE_HOME': home+'/cache',
                               'DBUS_SESSION_BUS_ADDRESS': 'unix:path=/nonexistent', 'QT_QPA_PLATFORM': 'offscreen',
                               'QT_QUICK_BACKEND': 'software', 'QT_SCALE_FACTOR': '1'}
                        process = subprocess.run(['/usr/lib/qt6/bin/qmltestrunner', '-input', str(preview/folder),
                                                  '-import', str(preview/'imports'), PRIORITY[group]], cwd=home, env=env,
                                                 text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=50)
                        for p in capture_root.glob(prefix+'*.png'):
                            shutil.copy2(p, ref/p.name)
                else:
                    process = subprocess.run([str(preview/(folder+'.sh'))], cwd=lab, text=True,
                                             stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=50)
                if process.returncode:
                    raise RuntimeError(group+' run '+str(run)+' failed:\n'+process.stdout)
                run_dir = out / group / str(run)
                run_dir.mkdir(parents=True)
                (run_dir/'capture.log').write_text(process.stdout)
                if args.snapshot:
                    snapshots = {}
                    for line in process.stdout.splitlines():
                        match = re.search(r'AUDIT37_(?:SNAPSHOT|EXTRA) (\{.*\})$', line)
                        if match:
                            value = json.loads(match.group(1))
                            label, phase = value.pop('label'), value.pop('phase')
                            snapshots.setdefault(label, {})[phase] = value
                    (run_dir/'snapshots.json').write_text(json.dumps(snapshots, sort_keys=True, indent=2)+'\n')
                for p in ref.glob(prefix+'*.png'):
                    shutil.copy2(p, run_dir/p.name)
                if args.sample_pixels:
                    samples = []
                    for line in process.stdout.splitlines():
                        match = re.search(r'AUDIT38_PIXEL (\S+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)$', line)
                        if not match:
                            continue
                        label = match.group(1)
                        x, y, red, green, blue, alpha = map(int, match.groups()[1:])
                        width, height, decoded = pixels(run_dir/(label+'.png'))
                        if not (0 <= x < width and 0 <= y < height):
                            raise ValueError('pixel sample outside capture')
                        offset = 4*(y*width+x)
                        saved = list(decoded[offset:offset+4])
                        sample = {'label':label, 'x':x, 'y':y,
                                  'before_png':[red,green,blue,alpha], 'decoded_png':saved}
                        samples.append(sample)
                        if sample['before_png'] != saved:
                            raise ValueError('sample differs before and after PNG encoding: '+label)
                    if len(samples) != 2:
                        raise ValueError('expected two pre-PNG samples for '+group)
                    (run_dir/'pixel-samples.json').write_text(json.dumps(samples,indent=2)+'\n')
                print(group, 'run', run+1, 'captured', flush=True)
            fixture.write_text(original)
            root = out/group
            captured = sorted((root/'0').glob(prefix+'*.png'))
            if not captured:
                raise RuntimeError('no captures found for '+group)
            for first in captured:
                if first.stem.endswith('-repeat'):
                    continue
                for run in range(args.runs):
                    current = root/str(run)/first.name
                    repeated = current.with_name(current.stem+'-repeat.png')
                    pairs = ([] if args.original else [('same-process', current, repeated)])
                    if run:
                        pairs.append(('between-processes', first, current))
                    for kind, left, right in pairs:
                        if not right.exists():
                            raise RuntimeError('missing capture '+str(right))
                        record = {'group':group, 'file':first.name, 'run':run, 'experiment':kind}
                        record.update(compare(left,right))
                        if args.snapshot:
                            before = json.loads((root/('0' if kind != 'same-process' else str(run))/'snapshots.json').read_text())
                            after = json.loads((root/str(run)/'snapshots.json').read_text())
                            record['snapshot_differences'] = snapshot_differences(
                                snapshot_for_capture(before, first.name, 'first'),
                                snapshot_for_capture(after, first.name, 'repeat' if kind == 'same-process' else 'first'))
                            if args.region:
                                crops=[]
                                for png, snapshot, phase in [(left,before,'first'),
                                        (right,after,'repeat' if kind == 'same-process' else 'first')]:
                                    x,y,width,height=mapped_region(snapshot_for_capture(snapshot,first.name,phase))
                                    dest=out/'regions'/group/str(run)/(kind+'-'+str(len(crops))+'-'+first.name)
                                    dest.parent.mkdir(parents=True,exist_ok=True)
                                    subprocess.run(['magick',str(png),'-crop',f'{width}x{height}+{x}+{y}',
                                                    '+repage',str(dest)],check=True)
                                    crops.append(dest)
                                record['region'] = compare(*crops)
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
            if args.snapshot and selected:
                for pixel_changed in (False, True):
                    for state_changed in (False, True):
                        count = sum((not r['pixels_equal']) == pixel_changed and
                                    bool(r['snapshot_differences']) == state_changed for r in selected)
                        print(' ', 'pixel_changed', pixel_changed, 'snapshot_changed', state_changed, 'pairs', count, flush=True)


if __name__ == '__main__':
    main()
