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
reports a configuration reload. With an explicit **Aparência → Cantos**
choice, the shell sets `decoration:rounding` to 0 for Sharp or 12 for Rounded
and verifies it before saving a new choice. The saved choice takes precedence
over the configured global radius while the shell runs, including after
reloads. Personal configuration files, border widths, rounding power and
per-window rules retain their roles. Until the first choice, the shell
inherits the configured geometry. A direct runtime `hyprctl eval` has no
configuration-reload event, so the shell will pick up inherited changes at
the next reload. If the update fails, the menu shows an error and keeps the
saved choice.

Colors follow the theme and can have different active, inactive and bar roles.
The theme adapter disables Hyprland window shadows for light palettes and
enables the existing shadow on dark palettes. The mode is restored when the
compositor configuration reloads. A personal design module can override that
reload setting. Blur and opacity remain configured in the design module.
Hyprland draws application window corners. Quickshell draws the bar, panels
and their controls. GTK, Qt and browser widgets inside applications are
drawn by the application or toolkit. See the upstream
[Hyprland decoration options](https://wiki.hypr.land/0.57.0/configuring/core/config-options/#decoration)
and [Qt Rectangle reference](https://doc.qt.io/qt-6/qml-qtquick-rectangle.html).
