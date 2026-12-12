# Active development round

- **Round** `circular-workspace-shortcuts`
- **Status** Authorized; implementation pending.
- **Comparison base** `e724badae2d39cb6ed0a7cc3812356e249531180`
- **Previous round** [File manager and window pop](https://github.com/PedroAugustoOK/myarchlinux/blob/e724bad/docs/project/current-task.md).

> Agora implemente o seguinte código:
>
> ```lua
> -- Circular workspace navigation (1-10)
> local function cycle_workspace(direction)
>     local monitor = hl.get_active_monitor()
>     if not monitor or not monitor.active_workspace then
>         return
>     end
>
>     local current = monitor.active_workspace.id
>     local target = ((current - 1 + direction) % 10) + 1
>
>     hl.dispatch(o.workspaces.focus(target))
> end
>
> o.bind("SUPER + Page_Up", "Previous workspace", function()
>     cycle_workspace(-1)
> end)
>
> o.bind("SUPER + Page_Down", "Next workspace", function()
>     cycle_workspace(1)
> end)
> ```
>
> Ele permite circular entre as workspaces com super pgup ou pgdn

The owner authorizes adapting and deploying the supplied 1–10 circular
navigation to the MyArch Hyprland configuration. The active session has no
Super+Page Up/Down conflicts. Use project `hl.bind` and `hl.dsp.focus` rather
than an Omarchy runtime dependency; preserve the supplied modular arithmetic.

## Plan and acceptance

Add the two bindings with descriptions and a testable function, preserving
existing workspace and wheel bindings. Test boundaries 1→10 and 10→1,
intermediate cases and missing monitor/workspace. Verify registration and
transitions with the actual configuration in an isolated Hyprland compositor,
then back up the installed module, deploy directly, reload and verify binding
counts, config errors and monitor geometry. Record physical input and recovery.

## Delivery and verification

Added Super+Page Up and Super+Page Down using the supplied modulo arithmetic
and the project's `hl` dispatcher and binding helpers. The function reads the
active monitor's regular workspace, does nothing without a monitor or active
workspace, and cycles 1–10. The supplied formula also maps numbers outside
1–10 into that range; Super+mouse wheel and existing workspace controls remain
unchanged. `MyArch.cycle_workspace` exposes the same callback for isolated
verification and personal configuration.

The installed Hyprland Lua stubs identify `hl.get_active_monitor()` and
`active_workspace`. `luac -p` passed. An isolated Lua test exercised missing
monitor/workspace, 1 → 10, 10 → 1, intermediate values and the supplied modulo
behavior for 11. The private nested Hyprland test loaded the real MyArch
configuration, registered one binding for each Page key, and invoked the actual
callback through 1 → 10 → 1 → 2 → 1. The private test also checked the existing
bindings, clipboard, window pop, layout and reload. As recorded in the previous
round, this private virtual-keyboard setup did not activate an independent
Super-key control, so the callback and registration do not prove physical key
input.

The installed binding module matched the comparison base and was byte-copied
to `~/.local/state/myarchlinux/backups/circular-workspace-before-mAqexF9u/`.
Codex directly installed the reviewed module and reloaded the active compositor.
The installed file matches the source; Hyprland reported no configuration
errors, 71 bindings, exactly the two new Page-key bindings with descriptions,
unchanged previous key/modifier/flag shapes, and unchanged monitor geometry and
scale. Panel, audio and launcher IPC remained available. No physical key was
injected into the live session.

For recovery, compare the current binding module and preserve later changes,
then stage the saved `bindings.lua` in the installed defaults directory with
mode 0644 and rename it over the installed module. Reload Hyprland and verify
`hyprctl configerrors`, bindings and monitor scale. The backup remains intact.

The Hyprland application/config suite passed nine cases, and the new isolated
Lua test passed. The complete `python -m unittest discover -s tests -v` ran
92 tests in 119.614 s with three failures, two errors and three skips. It
reproduced the previously recorded missing `magick`, Island compact-focus and
notification geometry failures; the circular-workspace test passed.
`git diff --check` passed.

**Review:** No conflict or blocking issue was found in the implementation,
private callback transitions or live registration. Physical Page-key input was
not established by the isolated test.

**Status:** Deployed; physical input acceptance pending. **Next action:** the
owner checks Super+Page Up and Super+Page Down, including the 1/10 wrap; Codex
investigates any discrepancy while preserving the saved module.
