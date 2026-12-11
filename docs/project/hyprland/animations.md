# Animations

[System module](../../../experiments/visual/hyprland/defaults/animations.lua) · Personal file `~/.config/hypr/animations.lua`

The system enables animations, registers five Bézier curves and one spring,
and configures window, border, layer, workspace, fade and zoom effects.
To disable compositor animations while keeping the curves available, use

```lua
hl.config({ animations = { enabled = false } })
```

Check `hyprctl getoption animations:enabled`. For individual leaves, see
[Hyprland animations](https://wiki.hypr.land/configuring/core/animations/).
Quickshell transitions are separate.
