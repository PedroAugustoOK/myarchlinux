#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/experiments/visual/preview/references"
cd "$tmp"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_SCALE_FACTOR=1 /usr/lib/qt6/bin/qmltestrunner -input "$here/capture-transient" -import "$here/imports"
python3 - "$tmp/experiments/visual/preview/references" <<'PY'
import pathlib, struct, sys
p=pathlib.Path(sys.argv[1])
for name in ('notification-transition','notification-short','notification-long','notification-critical','notification-replacement','notification-hover','notification-single','osd-volume','osd-muted','osd-microphone','osd-brightness','osd-caps','osd-touchpad','osd-single'):
    b=(p/(name+'.png')).read_bytes()
    if b[:8]!=b'\x89PNG\r\n\x1a\n' or b[12:16]!=b'IHDR' or struct.unpack('>II',b[16:24])!=(1280,720):
        raise SystemExit('invalid capture '+name)
PY
python3 - "$tmp/experiments/visual/preview/references" <<'PYDETAIL'
import pathlib, struct, sys
p=pathlib.Path(sys.argv[1])
for name in ('notification-short','notification-long','notification-critical','notification-replacement','osd-volume','osd-caps'):
    b=(p/('detail-'+name+'.png')).read_bytes()
    if b[:8]!=b'\x89PNG\r\n\x1a\n' or b[12:16]!=b'IHDR': raise SystemExit('invalid detail '+name)
    width,height=struct.unpack('>II',b[16:24])
    if width != (396 if name.startswith('notification-') else 276 if name=='osd-volume' else width) or not 52<=height<=216 or not 106<=width<=396: raise SystemExit('unexpected detail size '+name)
PYDETAIL
cp "$tmp/experiments/visual/preview/references/"*.png "$here/references/"
