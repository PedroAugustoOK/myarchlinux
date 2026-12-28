# Session startup

[System module](../../../experiments/visual/hyprland/defaults/autostart.lua) · Personal file `~/.config/hypr/autostart.lua`

The MyArch bar starts once on the
[hyprland.start event](https://wiki.hypr.land/configuring/core/advanced-configuration/events/).
For example, to also start the selected terminal once per session, use

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/local/share/myarchlinux/experiments/visual/hyprland/launch_default.py terminal")
end)
```

Hooks accumulate. `MyArch.bar_start:remove()` cancels the registered bar
startup if used before the event. Disabling it also removes automatic access
to the central menu and other shell surfaces on next login. A reload neither
starts new login hooks nor stops running applications. Inspect `hyprctl layers`
for `myarch-straight-bar` after login. Keep a console available for recovery.

`MyArch.window_controls_start` initializes the default
[window title buttons](windows.md#title-bar-buttons) through GSettings at startup.
`MyArch.window_controls_start:remove()` opts the personal session out of that
initialization before login. Explicit user layouts take precedence.
