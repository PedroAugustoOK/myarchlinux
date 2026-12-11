# Look and feel

[System module](../../../experiments/visual/hyprland/defaults/looknfeel.lua) · Personal file `~/.config/hypr/looknfeel.lua`

Dwindle preserves splits. Inner gaps start at 5 and outer gaps at 20.
Border resizing and tearing are off. Master starts new windows as master
and Scrolling uses fullscreen for a single column when those layouts are used.

```lua
hl.config({ general = { gaps_in = 8, gaps_out = 12, resize_on_border = true } })
```

Check `hyprctl getoption general:gaps_in` and `hyprctl getoption general:layout`.
Super+J depends on the Dwindle split action. Review layout-specific shortcuts
when switching layouts. For corner radius and shadows, see [Design](design.md).
