#!/usr/bin/env bash
set -eu
export OMASNAP_SCREENSHOT_DIR="${OMASNAP_SCREENSHOT_DIR:-$HOME/Pictures/Screenshots}"
exec omasnap "$@"
