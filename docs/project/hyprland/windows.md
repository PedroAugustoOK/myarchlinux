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

## Title bar buttons

MyArch defaults to an empty desktop button layout. GTK applications and
programs that follow the desktop setting omit the minimize, maximize and
close buttons from their title bars. A file chooser still has its Open or
Save action and Cancel. Apps with custom controls can choose their own layout.
**Super+W** closes the focused window, **Super+F** toggles fullscreen and
**Super+left mouse drag** moves it. [Keyboard shortcuts](../hyprland-keybindings.md)

Omarchy v4.6.3 sets `org.gnome.desktop.wm.preferences button-layout` to `:`
at first run. A migration applies this to existing stock layouts. Its
floating titlebars come from a separate Hyprland plugin. Omarchy also sets
new and unconfigured Chromium-family profiles to request a system titlebar
for that floating window behavior. MyArch uses the shared preference,
which Nautilus changes live and Chromium and Helium read when they launch.
[Omarchy first-run setting](https://github.com/omacom/omarchy/blob/470ba00c2fc246eaa5903863d9a81c48225687e1/install/user/first-run/gtk-window-buttons.sh) ·
[Omarchy migration](https://github.com/omacom/omarchy/blob/470ba00c2fc246eaa5903863d9a81c48225687e1/migrations/1795967957.sh) ·
[Omarchy Chromium setup](https://github.com/omacom/omarchy/blob/470ba00c2fc246eaa5903863d9a81c48225687e1/bin/omarchy-install-chromium-system-title-bar) ·
[Omarchy floating window titlebars](https://github.com/omacom/omarchy/blob/470ba00c2fc246eaa5903863d9a81c48225687e1/default/hypr/workspace-modes.lua#L480-L546) ·
[GTK title button layout](https://docs.gtk.org/gtk4/property.Settings.gtk-decoration-layout.html)

MyArch initializes the preference at session startup when the user has no
saved layout and the current default is `appmenu:close`. To restore the
stock close button as a personal choice, run the following in your session.
An explicit value survives future logins. Apps that cache it use the value
after reopening.

```sh
gsettings set org.gnome.desktop.wm.preferences button-layout 'appmenu:close'
```

To target another application, inspect `hyprctl clients` privately for its class,
add a named [window rule](https://wiki.hypr.land/configuring/core/rules/window-rules/)
and open a new client to check initial placement. A class match does not choose
which application runs for a [role](applications.md).
