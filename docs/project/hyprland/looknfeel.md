# Look and feel

[System module](../../../experiments/visual/hyprland/defaults/looknfeel.lua) · Personal file `~/.config/hypr/looknfeel.lua`

Dwindle preserves splits. Inner gaps start at 5 per adjacent window and outer gaps at 10. For two tiled windows, their borders are 10 logical pixels apart, matching the space from the screen edges and the reserved bar area.
Border resizing and tearing are off. Master starts new windows as master
and Scrolling uses fullscreen for a single column when those layouts are used.

```lua
hl.config({ general = { gaps_in = 8, gaps_out = 12, resize_on_border = true } })
```

Check `hyprctl getoption general:gaps_in` and `hyprctl getoption general:layout`.
Super+J depends on the Dwindle split action. Review layout-specific shortcuts
when switching layouts. For corner radius and shadows, see [Design](design.md).
