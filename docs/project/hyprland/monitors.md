# Monitors

[System module](../../../experiments/visual/hyprland/defaults/monitors.lua) · Personal file `~/.config/hypr/monitors.lua`

The empty output name supplies a fallback with preferred mode, automatic
placement and automatic scale. Use `hyprctl monitors all` to find the connector
name. Replace the example output below with the name for the intended screen.

```lua
hl.monitor({ output = "DP-1", mode = "preferred", position = "auto", scale = 1 })
```

A specific output rule takes priority over the fallback. **Monitores →
Aplicar** remembers the scale per connector once Hyprland confirms it.
The monitor module reads `${XDG_STATE_HOME:-$HOME/.local/state}/myarchlinux/monitor-scales`
on startup and reload. Each row contains a connector and scale separated by
a tab. Personal monitor rules load afterward and keep precedence on the
fields they set. To return to automatic scale, remove the saved row and any
personal scale rule for that connector, then reload. Verify position, mode
and scale with `hyprctl monitors`.
[Official monitor fields and fallback behavior](https://wiki.hypr.land/configuring/core/monitors/).
