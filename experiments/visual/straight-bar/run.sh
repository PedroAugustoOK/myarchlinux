#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec /usr/lib/qt6/bin/qml "$here/main.qml" -- "$@"
