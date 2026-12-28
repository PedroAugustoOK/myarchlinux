# Window rules

[System module](../../../experiments/visual/hyprland/defaults/windows.lua) · Personal file `~/.config/hypr/windows.lua`

| Handle under `MyArch.windows` | Effect |
| --- | --- |
| `suppress_maximize` | Ignore application requests to maximize. |
| `xwayland_drags` | Prevent matching anonymous floating XWayland drag windows from taking focus. |
| `hyprland_run` | Float and center the hyprland-run utility window. |
| `omaview` | Float and center new Omaview windows on their opening output. |
| `btop` | Float and center the dedicated `myarch-btop` Foot window on its opening output, capped at 880 × 500 logical pixels. |
| `file_chooser` | Float and center [GTK portal file dialogs](file-chooser.md), capped at 800 × 560 logical pixels. |

Omaview opens at 78% of the output width and height in logical pixels, up to
1600 × 1000, centered within the usable area. To use the application's original opening behavior, add
`MyArch.windows.omaview:set_enabled(false)` to the personal window module.

On opening, crossing outputs or changing the monitor layout, fitted
system windows are checked against the output's reserved edges and an
8 px gap. They retain their size when it fits. An oversized floating
window is reduced and centered. The fitting check also applies to the
package terminal and windows tagged by [Super+O](window-pop.md).
[Hyprland window rules](https://wiki.hypr.land/0.57.0/configuring/core/rules/window-rules/)

Rules can accumulate. To allow application maximize requests, disable the
specific existing rule by its handle.

```lua
MyArch.windows.suppress_maximize:set_enabled(false)
```

To target another application, inspect `hyprctl clients` privately for its class,
add a named [window rule](https://wiki.hypr.land/configuring/core/rules/window-rules/)
and open a new client to check initial placement. A class match does not choose
which application runs for a [role](applications.md).
