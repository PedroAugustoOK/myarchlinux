# Window rules

[System module](../../../experiments/visual/hyprland/defaults/windows.lua) · Personal file `~/.config/hypr/windows.lua`

| Handle under `MyArch.windows` | Effect |
| --- | --- |
| `suppress_maximize` | Ignore application requests to maximize. |
| `xwayland_drags` | Prevent matching anonymous floating XWayland drag windows from taking focus. |
| `hyprland_run` | Float and position the hyprland-run utility window. |

Rules can accumulate. To allow application maximize requests, disable the
specific existing rule by its handle.

```lua
MyArch.windows.suppress_maximize:set_enabled(false)
```

To target another application, inspect `hyprctl clients` privately for its class,
add a named [window rule](https://wiki.hypr.land/configuring/core/rules/window-rules/)
and open a new client to check initial placement. A class match does not choose
which application runs for a [role](applications.md).
