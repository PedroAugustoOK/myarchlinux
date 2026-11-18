#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
scale=${AUDIT_SCALE_FACTOR:-1}
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/experiments/visual/preview/references"
cd "$tmp"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_SCALE_FACTOR="$scale" /usr/lib/qt6/bin/qmltestrunner -input "$here/audit32" -import "$here/imports"
python3 - "$tmp/experiments/visual/preview/references/stage32-wallpaper-compact.png" <<'PY'
import pathlib, struct, sys
b=pathlib.Path(sys.argv[1]).read_bytes()
if b[:8]!=b'\x89PNG\r\n\x1a\n' or struct.unpack('>II',b[16:24])!=(320,720):
    raise SystemExit('invalid capture')
PY
if [ "$scale" = 1 ]; then
    cp "$tmp/experiments/visual/preview/references/stage32-wallpaper-compact.png" "$here/references/"
fi
