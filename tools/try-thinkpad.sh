#!/usr/bin/env bash
# Personal first-boot trial from a local console. Keep installed configs intact.
set -euo pipefail
if pgrep -u "$UID" -x Hyprland >/dev/null; then
    echo "Hyprland is already running." >&2
    exit 1
fi
if (( EUID == 0 )) || [[ -n ${WAYLAND_DISPLAY:-} || -n ${DISPLAY:-} ]] ||
   [[ $(loginctl show-session self -p Type --value) != tty ||
      $(loginctl show-session self -p Active --value) != yes ]]; then
    echo "Start from the active local console as a regular user." >&2
    exit 1
fi
cd -- "$(dirname -- "$(realpath -- "$0")")/.."
trial=$(mktemp -d "${XDG_RUNTIME_DIR:?}/myarch-first.XXXXXXXX")
# Resolve the checkout as data, including when it has quotes or spaces.
export MYARCH_TRIAL_ROOT="$PWD"
cat > "$trial/trial.lua" <<'LUA'
require(os.getenv("MYARCH_TRIAL_ROOT") .. "/experiments/visual/hyprland/hyprland")
hl.config({ input = { kb_layout = "br" } })
MyArch.trial_terminal = hl.on("hyprland.start", function()
    hl.exec_cmd("foot")
end)
LUA
if ! Hyprland --verify-config -c "$trial/trial.lua" >"$trial/check" 2>&1 ||
   ! grep -Fxq 'config ok' "$trial/check"; then
    cat "$trial/check" >&2
    exit 1
fi
echo "Super+Shift+Escape exits MyArch. Trial logs in $trial"
exec start-hyprland -- -c "$trial/trial.lua" >"$trial/session.log" 2>&1
