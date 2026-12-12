# Active development round

- **Round** `keypad-circular-workspaces`
- **Status** Deployed; physical input acceptance pending.
- **Comparison base** `5b3ccbab5fd7aa3909c795366a6655c634151810`
- **Previous round** [Circular workspace shortcuts](https://github.com/PedroAugustoOK/myarchlinux/blob/5b3ccb/docs/project/current-task.md).

> Não está funcionando. Será que tem a ver com num lock

The owner confirmed the keys used:

> Teclado numérico

The owner also specified:

> Deixe as duas opções ativadas, tanto para pg up normal quanto para o teclado numérico

The owner authorizes correcting and deploying the existing circular workspace
shortcuts. The active keyboard reports Num Lock enabled; the local XKB keypad
mapping assigns KP_Prior/KP_Next with Num Lock off and KP_9/KP_3 with it on.
The previous round verified callbacks and registration, but did not establish
physical key input. This makes the separate keypad symbols a supported
explanation, not yet a physical-input observation.

## Plan and acceptance

Determine the appropriate Hyprland bindings for both keypad states without
interfering with dedicated Page keys or existing shortcuts. Exercise their
callbacks and registration, and investigate whether isolated input can verify
actual dispatch. Back up the installed binding module, apply the reviewed change
directly, reload and inspect config errors, binding conflicts and monitor
geometry. Record verification limits, recovery and the next physical check.

## Delivery and verification

Kept the dedicated Page Up/Down bindings and added Super with the keypad 9 and
3 positions using XKB keycodes 81 and 89. The local XKB evdev and keypad files
identify these positions and their separate Num Lock symbols. In Hyprland
0.57.2, [`Manager.cpp`](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/keybinds/Manager.cpp#L206-L208) adds eight to the evdev keycode,
[`Key.cpp`](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/keybinds/Key.cpp) matches a `code:` binding against that XKB code, and
[`IKeyboard.cpp`](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/devices/IKeyboard.cpp#L360-L362) derives bind modifiers from depressed and latched states. Using a
physical code keeps the keypad binding independent of the selected keypad
symbol. Dedicated Page keys remain separate. No global Num Lock setting changed.

The Lua syntax and callback test passed, including 1 → 10 and 10 → 1 for
the added bindings; the Hyprland application/config suite passed nine cases.
The isolated nested compositor loaded the actual configuration with 73
shortcuts, registered each keypad code once, preserved previous bindings and
passed its configuration, reload and workspace callback checks. As in the
previous round, these checks do not establish a physical key press or both
Num Lock states.

The installed module matched the comparison base; it was byte-copied to
`~/.local/state/myarchlinux/backups/keypad-workspaces-before-rw2tjy4v/bindings.lua`.
Codex installed the new module and reloaded the active Hyprland. The installed
module matches the source, configuration errors are empty, both keypad codes
and both dedicated Page keys are registered once, all previous key/modifier
and flag shapes and monitor geometry are unchanged, and Quickshell IPC exposes
panel, audio and launcher targets. No input was injected in the live session.

For recovery, compare the installed module and preserve later changes; stage
the saved file with mode 0644 in the installed defaults directory, rename it
over `bindings.lua`, reload Hyprland, and verify configuration errors, binding
registration and monitor geometry. The original backup remains intact.

The complete `python3 -m unittest discover -s tests -v` ran 92 tests in
119.655 s, with three failures, two errors and three skips. It reproduced the
previously recorded missing `magick`, Island compact-focus and notification
geometry failures; the circular-workspace test passed. `git diff --check`
passed.

**Review:** The keycodes match the local XKB evdev mapping and the installed
Hyprland version's event handling. Each dedicated and keypad combination is
registered once, with no changes to prior binding shapes. Neither private
callback execution nor live registration establishes physical key delivery.

**Next action:** The owner tests both dedicated Page keys and keypad 9/3 with
Num Lock on and off, including the 1/10 wrap; investigate any discrepancy
without discarding the backup.
