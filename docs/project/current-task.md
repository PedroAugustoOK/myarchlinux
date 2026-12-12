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
