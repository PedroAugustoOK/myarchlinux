#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$#" -ne 2 ] || [ "$1" != "--output" ] || [ -z "$2" ]; then
    echo "Usage: $0 --output NEW_DIRECTORY" >&2
    exit 2
fi
out=$(python3 - "$2" "$here/references" <<'PYOUT'
import os, pathlib, sys
dest = pathlib.Path(sys.argv[1]).resolve()
history = pathlib.Path(sys.argv[2]).resolve()
if dest == history or history in dest.parents:
    raise SystemExit("Refusing a destination inside historical references")
try:
    os.mkdir(dest)
except OSError as exc:
    raise SystemExit("Cannot create new output directory: " + str(exc))
print(dest)
PYOUT
)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/experiments/visual/preview/references"
cd "$tmp"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_SCALE_FACTOR=1 /usr/lib/qt6/bin/qmltestrunner -input "$here/capture-stage40" -import "$here/imports"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" python3 - "$tmp/experiments/visual/preview/references" "$out" <<'PY'
import pathlib,struct,subprocess,sys
source,dest=map(pathlib.Path,sys.argv[1:])
names = ['stage40-'+name for name in ('play','pause','hover','disabled')] + ['stage41-'+name for name in ('off','shuffle','loop','both','no-media')]
crops = {}
for name in names:
    image=source/(name+'.png')
    b=image.read_bytes()
    if b[:8]!=b'\x89PNG\r\n\x1a\n' or struct.unpack('>II',b[16:24])!=(1280,720):
        raise SystemExit('invalid capture '+name)
    target=source/('crop-'+name+'.png')
    subprocess.run(['magick',str(image),'-crop','230x52+875+128','+repage',str(target)],check=True)
    data=target.read_bytes()
    if struct.unpack('>II',data[16:24])!=(230,52): raise SystemExit('invalid crop '+name)
    crops[name] = data
if crops['stage40-play']==crops['stage40-pause']:
    raise SystemExit('play and pause captures must differ')
for name, data in crops.items():
    with (dest/(name+'.png')).open('xb') as output:
        output.write(data)
PY
