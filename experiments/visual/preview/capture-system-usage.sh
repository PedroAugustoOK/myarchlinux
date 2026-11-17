#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/experiments/visual/preview/references"
cd "$tmp"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_SCALE_FACTOR=1 /usr/lib/qt6/bin/qmltestrunner -input "$here/capture-system-usage" -import "$here/imports"
python3 - "$tmp/experiments/visual/preview/references" <<'PY'
import pathlib,struct,sys
p=pathlib.Path(sys.argv[1])
for name in ('balanced','low','high','no-gpu','single','record-full-icon','storage-selector','gpu-selector'):
 b=(p/('usage-'+name+'.png')).read_bytes()
 if b[:8]!=b'\x89PNG\r\n\x1a\n' or struct.unpack('>II',b[16:24])!=(1280,720): raise SystemExit('invalid '+name)
for level in (0,25,50,60,75,100):
 b=(p/('detail-usage-'+str(level)+'.png')).read_bytes()
 if b[:8]!=b'\x89PNG\r\n\x1a\n' or struct.unpack('>II',b[16:24])!=(106,106): raise SystemExit('invalid detail '+str(level))
PY
cp "$tmp/experiments/visual/preview/references/"*.png "$here/references/"
