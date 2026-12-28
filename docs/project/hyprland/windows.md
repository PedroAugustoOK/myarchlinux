# Window rules

[System module](../../../experiments/visual/hyprland/defaults/windows.lua) · Personal file `~/.config/hypr/windows.lua`

| Handle under `MyArch.windows` | Effect |
| --- | --- |
| `suppress_maximize` | Ignore application requests to maximize. |
| `xwayland_drags` | Prevent matching anonymous floating XWayland drag windows from taking focus. |
| `hyprland_run` | Float and position the hyprland-run utility window. |
| `omaview` | Float and center new Omaview windows on their opening output. |
| `btop` | Float and center the dedicated `myarch-btop` Foot window on its opening output, capped at 880 × 500 logical pixels. |
| `file_chooser` | Float and center [GTK portal file dialogs](file-chooser.md), capped at 800 × 560 logical pixels. |

Omaview opens at 78% of the output width and height in logical pixels, up to
1600 × 1000, centered within the usable area. On the 1920 × 1080 notebook this
is 1498 × 842. To use the application's original opening behavior, add
`MyArch.windows.omaview:set_enabled(false)` to the personal window module.

Rules can accumulate. To allow application maximize requests, disable the
specific existing rule by its handle.

```lua
MyArch.windows.suppress_maximize:set_enabled(false)
```

To target another application, inspect `hyprctl clients` privately for its class,
add a named [window rule](https://wiki.hypr.land/configuring/core/rules/window-rules/)
and open a new client to check initial placement. A class match does not choose
which application runs for a [role](applications.md).
