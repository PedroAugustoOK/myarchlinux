#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root=$(CDPATH= cd -- "$here/../../.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/experiments/visual/preview/references"
cd "$tmp"
env -i HOME="$tmp" PATH=/usr/bin:/bin LANG=C XDG_RUNTIME_DIR="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_SCALE_FACTOR=1 /usr/lib/qt6/bin/qmltestrunner -input "$here/capture" -import "$here/imports"
python3 - "$tmp/experiments/visual/preview/references" <<'PYCODE'
import pathlib, struct, sys
root = pathlib.Path(sys.argv[1])
for name in ('idle','half','expanded','compact','workspaces','seconds','date','twelve-hour','media-paused','media-playing','tray','right-expanded','center-expanded','center-half','center-compact','workspace-alternate','single-idle','single-paused','single-playing','single-seconds','single-date','single-twelve','single-expanded','single-compact'):
    data = (root / (name + '.png')).read_bytes()
    if data[:8] != b'\x89PNG\r\n\x1a\n' or data[12:16] != b'IHDR':
        raise SystemExit('Invalid PNG: ' + name)
    if struct.unpack('>II', data[16:24]) != ((320 if name in ('compact', 'center-compact', 'single-compact') else 640), 200):
        raise SystemExit('Unexpected PNG dimensions: ' + name)
PYCODE
cp "$tmp/experiments/visual/preview/references/"*.png "$root/experiments/visual/preview/references/"
