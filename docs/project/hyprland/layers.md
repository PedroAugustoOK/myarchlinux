# Layer surfaces and fallback background

[System module](../../../experiments/visual/hyprland/defaults/layers.lua) · Personal file `~/.config/hypr/layers.lua`

The compositor permits newly mapped top layers above fullscreen windows.
The fallback wallpaper selector is -1 and the Hyprland logo is enabled.
To suppress the fallback logo, use

```lua
hl.config({ misc = { disable_hyprland_logo = true } })
```

Inspect `hyprctl layers` for the actual surface namespace before adding a
layer rule. Test launcher access over a fullscreen client if changing stacking.
The desktop wallpaper chosen in the MyArch menu is a separate shell surface.

The tray drawer and application context menu use a short `popin 94%`
transition. The named rule is exposed as `MyArch.layers.tray_menu_motion`;
a personal `layers.lua` may disable it with
`MyArch.layers.tray_menu_motion:set_enabled(false)`. The global animation
switch also disables the transition.
