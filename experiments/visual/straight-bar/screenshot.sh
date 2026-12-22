#!/usr/bin/env bash
set -eu
if [[ -z ${OMASNAP_SCREENSHOT_DIR:-} ]]; then
    pictures_dir=$(xdg-user-dir PICTURES 2>/dev/null) || pictures_dir=
    if [[ $pictures_dir != /* || ${pictures_dir%/} == "${HOME%/}" ]]; then
        pictures_dir=$HOME/Pictures
    fi
    OMASNAP_SCREENSHOT_DIR="${pictures_dir%/}/Screenshots"
fi
export OMASNAP_SCREENSHOT_DIR
exec omasnap "$@"
