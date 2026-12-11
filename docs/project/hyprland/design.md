# Window design

[System module](../../../experiments/visual/hyprland/defaults/design.lua) · Personal file `~/.config/hypr/design.lua`

The system uses two-pixel borders, rounding 10 with power 2, full opacity,
shadow and one blur pass. The fallback border colors apply until the
[theme](theme.md) supplies its palette.

```lua
hl.config({
    general = { border_size = 1 },
    decoration = { rounding = 0, shadow = { enabled = false } },
})
```

Verify with `hyprctl getoption decoration:rounding`. These values affect
Hyprland window decoration. Quickshell draws its own panels.
