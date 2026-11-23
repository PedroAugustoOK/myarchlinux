#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/experiments/visual/preview/references"
cd "$tmp"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_SCALE_FACTOR=1 /usr/lib/qt6/bin/qmltestrunner -input "$here/capture-stage40" -import "$here/imports"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" python3 - "$tmp/experiments/visual/preview/references" "$here/references" <<'PY'
import pathlib,struct,subprocess,sys
source,dest=map(pathlib.Path,sys.argv[1:])
for name in ('play','pause','hover','disabled'):
    image=source/('stage40-'+name+'.png')
    b=image.read_bytes()
    if b[:8]!=b'\x89PNG\r\n\x1a\n' or struct.unpack('>II',b[16:24])!=(1280,720):
        raise SystemExit('invalid capture '+name)
    target=source/('crop-'+name+'.png')
    subprocess.run(['magick',str(image),'-crop','230x52+875+128','+repage',str(target)],check=True)
    data=target.read_bytes()
    if struct.unpack('>II',data[16:24])!=(230,52): raise SystemExit('invalid crop '+name)
    (dest/('stage40-'+name+'.png')).write_bytes(data)
if (dest/'stage40-play.png').read_bytes()==(dest/'stage40-pause.png').read_bytes():
    raise SystemExit('play and pause captures must differ')
PY
