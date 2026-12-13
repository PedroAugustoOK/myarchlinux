# Keyboard, pointer and touchpad

[System module](../../../experiments/visual/hyprland/defaults/input.lua) · Personal file `~/.config/hypr/input.lua`

The base keyboard layout is US with no model, variant, options or rules
specified. Focus follows the pointer at mode 1, sensitivity is neutral and
touchpad natural scrolling is off. For Brazilian ABNT2, set the personal
keyboard layout without changing the touchpad:

```lua
hl.config({ input = { kb_layout = "br" } })
```

The installed XKB symbols identify the default `br` layout as ABNT2, with
dead keys. To also reverse touchpad scrolling, set both fields instead:

```lua
hl.config({ input = { kb_layout = "br", touchpad = { natural_scroll = true } } })
```

Check `hyprctl devices` and `hyprctl getoption input:kb_layout`. Confirm the
new layout still types the characters needed to edit the file and use
[shortcuts](bindings.md). To return to the system layout, remove the personal
keyboard override (or the file if it contains only that override) and run
`hyprctl reload`. The three-finger gesture lives in [workspaces](workspaces.md).
