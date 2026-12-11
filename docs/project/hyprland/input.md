# Keyboard, pointer and touchpad

[System module](../../../experiments/visual/hyprland/defaults/input.lua) · Personal file `~/.config/hypr/input.lua`

The base keyboard layout is US with no model, variant, options or rules
specified. Focus follows the pointer at mode 1, sensitivity is neutral and
touchpad natural scrolling is off. To use a Brazilian layout and reverse
touchpad scrolling, set only those fields.

```lua
hl.config({ input = { kb_layout = "br", touchpad = { natural_scroll = true } } })
```

Check `hyprctl devices` and `hyprctl getoption input:kb_layout`. Confirm the
new layout still types the characters needed to edit the file and use
[shortcuts](bindings.md). The three-finger gesture lives in [workspaces](workspaces.md).
