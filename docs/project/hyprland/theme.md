# Theme and personal border colors

[System module](../../../experiments/visual/hyprland/defaults/theme.lua) · Personal file `~/.config/hypr/theme.lua`

At load time the system reads six-digit accent and border colors from
`$XDG_CONFIG_HOME/myarchlinux/terminal-colors.json` when available. Missing or
invalid pairs leave the [design defaults](design.md) in place. The palette
is data and changing it does not trigger a compositor reload.

```lua
hl.config({ general = { col = { active_border = "rgb(123456)" } } })
MyArch.keep_active_border = true
```

The loader compares each gradient before and after personal modules.
The [live theme adapter](../../../experiments/visual/straight-bar/apply_theme.py)
skips changed borders. The explicit flag also pins a color that happens to equal
the current theme. Use `MyArch.keep_inactive_border` for the inactive border.
After removing a personal color and its flag, reload to resume following the
theme. Verify with `hyprctl getoption general:col:active_border` before and after
switching themes. Direct runtime changes from other tools are outside this policy.
