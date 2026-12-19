# Keyboard, pointer and touchpad

[System module](../../../experiments/visual/hyprland/defaults/input.lua) · Personal file `~/.config/hypr/input.lua`

The base keyboard layout is US with no model, variant, options or rules
specified. Focus follows the pointer at mode 1, sensitivity is neutral and
touchpad natural scrolling is off. For Brazilian ABNT2, set the personal
keyboard layout without changing the touchpad:

```lua
hl.config({ input = { kb_layout = "br" } })
```

Touchpad tapping is enabled with the `lrm` mapping. A one-finger tap is
left-click, two fingers are right-click, and three fingers are middle-click.
Two-finger scrolling uses a `0.75` touchpad scroll factor to give small
movements more control. Hyprland delivers the scroll deltas to applications,
whose toolkits decide how to render scrolling and momentum. The mouse wheel
uses the separate `input:scroll_factor` option.
[Hyprland touchpad options](https://wiki.hypr.land/0.57.0/configuring/core/config-options/#touchpad)

The installed XKB symbols identify the default `br` layout as ABNT2, with
dead keys. To also reverse touchpad scrolling, set both fields instead:

```lua
hl.config({ input = { kb_layout = "br", touchpad = { natural_scroll = true } } })
```

To tune the touchpad for a personal preference, add `scroll_factor` under
`input.touchpad` in the personal input module. Use
`hyprctl getoption input:touchpad:scroll_factor` to verify the value.

Check `hyprctl devices` and `hyprctl getoption input:kb_layout`. Confirm the
new layout still types the characters needed to edit the file and use
[shortcuts](bindings.md). To return to the system layout, remove the personal
keyboard override (or the file if it contains only that override) and run
`hyprctl reload`. The three-finger gesture lives in [workspaces](workspaces.md).
