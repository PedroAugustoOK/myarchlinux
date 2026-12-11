# Window design

[System module](../../../experiments/visual/hyprland/defaults/design.lua) · Personal file `~/.config/hypr/design.lua`

The Sharp system default uses two-pixel borders, rounding 0 with power 2, full opacity,
shadow and one blur pass. The fallback border colors apply until the
[theme](theme.md) supplies its palette.

```lua
hl.config({
    general = { border_size = 1 },
    decoration = { rounding = 0, shadow = { enabled = false } },
})
```

Verify with `hyprctl getoption decoration:rounding`. Hyprland loads this module before personal modules. The Quickshell reads the
effective border size and corner radius on startup and after the compositor
reports a configuration reload. Its bar and common panel frames update shortly
afterward. This is asynchronous, so it is not a single atomic frame update.
A direct runtime `hyprctl eval` has no configuration-reload event and will not
update the shell until the next reload. If the query fails, the shell retains
its last values, or uses the Sharp fallback on startup.

Colors follow the theme and can have different active, inactive and bar roles.
Hyprland shadows, blur and opacity are not synchronized with Quickshell surfaces.
Controls inside a panel can have their own shapes. A complete Rounded preset,
including clipping, shadows and specific visual choices, remains future work.
