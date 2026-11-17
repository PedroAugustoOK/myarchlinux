#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/experiments/visual/preview/references"
cd "$tmp"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_SCALE_FACTOR=1 /usr/lib/qt6/bin/qmltestrunner -input "$here/capture-launcher" -import "$here/imports"
python3 - "$tmp/experiments/visual/preview/references" <<'PY'
import pathlib,struct,sys
p=pathlib.Path(sys.argv[1])
for name in ('default','search','empty','actions','command','web','calculator','single'):
 b=(p/('launcher-'+name+'.png')).read_bytes()
 if b[:8]!=b'\x89PNG\r\n\x1a\n' or struct.unpack('>II',b[16:24])!=(1280,720): raise SystemExit('invalid '+name)
for name in ('default','actions','empty'):
 b=(p/('detail-launcher-'+name+'.png')).read_bytes(); w,h=struct.unpack('>II',b[16:24])
 if b[:8]!=b'\x89PNG\r\n\x1a\n' or w!=688 or not 250<=h<=700: raise SystemExit('invalid detail '+name)
PY
cp "$tmp/experiments/visual/preview/references/"*.png "$here/references/"
