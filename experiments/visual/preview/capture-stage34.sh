#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/experiments/visual/preview/references"
cd "$tmp"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_SCALE_FACTOR=1 /usr/lib/qt6/bin/qmltestrunner -input "$here/capture-stage34" -import "$here/imports"
python3 - "$tmp/experiments/visual/preview/references" <<'PY'
import pathlib,struct,sys
p=pathlib.Path(sys.argv[1]); imgs=[]
for name,width in [('dashboard-320',320),('dashboard-scroll-320',320),('dashboard-640',640),('music-320',320),('music-playing-320',320),('usage-320',320),('usage-single-320',320),('notification-320',320),('control-scroll-320',320),('osd-320',320),('usage-640',640),('music-single-320',320),('notification-short-320',320)]:
 data=(p/('stage34-'+name+'.png')).read_bytes()
 if data[:8]!=b'\x89PNG\r\n\x1a\n' or struct.unpack('>II',data[16:24])!=(width,720): raise SystemExit('invalid '+name)
 imgs.append(data)
if imgs[0]==imgs[1] or imgs[3]==imgs[4]: raise SystemExit('states not distinct')
PY
cp "$tmp/experiments/visual/preview/references/"*.png "$here/references/"
