#!/bin/sh
# Opens one short-lived normal window. It does not capture the desktop.
set -u
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
cd "$tmp" || exit 1
QSG_INFO=1 timeout 8 /usr/lib/qt6/bin/qmlscene -I "$here/imports" "$here/graphics-probe.qml"
status=$?
case "$status" in
  11) echo 'Qt Quick GraphicsInfo: OpenGL' ;;
  12) echo 'Qt Quick GraphicsInfo: software' ;;
  13) echo 'Qt Quick GraphicsInfo: another or unknown API' ;;
  *) echo "Graphics probe failed: $status" >&2; exit 1 ;;
esac
python3 - <<'PY'
from pathlib import Path
import struct
p=Path('opengl-window.png'); b=p.read_bytes()
if b[:8] != b'\x89PNG\r\n\x1a\n' or b[12:16] != b'IHDR': raise SystemExit('invalid capture')
print('Capture size:', *struct.unpack('>II',b[16:24]))
PY
cp opengl-window.png "$here/references/graphics-window.png"
