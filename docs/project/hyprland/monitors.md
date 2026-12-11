# Monitors

[System module](../../../experiments/visual/hyprland/defaults/monitors.lua) · Personal file `~/.config/hypr/monitors.lua`

The empty output name supplies a fallback with preferred mode, automatic
placement and automatic scale. Use `hyprctl monitors all` to find the connector
name. Replace the example output below with the name for the intended screen.

```lua
hl.monitor({ output = "DP-1", mode = "preferred", position = "auto", scale = 1 })
```

A specific output rule takes priority over the fallback. The monitor panel
adjusts the current session. Reloading restores the file-defined scale.
Keep a console available while testing changes, especially when disabling an
output. Verify position, mode and scale with `hyprctl monitors`. Remove the
personal rule and reload to return that output to automatic selection.
[Official monitor fields and fallback behavior](https://wiki.hypr.land/configuring/core/monitors/).
