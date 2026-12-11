# MyArch Hyprland keybindings

These are the project defaults in [bindings.lua](../../experiments/visual/hyprland/myarch/bindings.lua).
Super is the Windows/logo key. The user-owned `~/.config/hypr/myarch.lua`
loads last and can change these bindings. The guide describes the repository
version; the [active-session audit](../audits/2026-12-11-hyprland-bindings-regression.md)
records intended bindings currently missing from the running compositor. See
the [configuration guide](hyprland-configuration.md) for overrides and recovery.

## Applications and shell

| Shortcut | Action |
| --- | --- |
| Super+Enter | Open the default terminal. |
| Super+Shift+F | Open the default file manager. |
| Super+Shift+B | Open the default browser. |
| Super+Shift+M | Open the default music application. |
| Super+Shift+N | Open the default editor. |
| Super+Space | Toggle the application launcher. |
| Super+Alt+Space | Toggle the central menu. |
| Super+Ctrl+T | Toggle the theme selector. |
| Super+Ctrl+Space | Toggle the wallpaper selector. |
| Print | Open screenshot capture. |
| Alt+Print | Open recording options, or stop an active recording. |

Application shortcuts use the configured [default application roles](hyprland-configuration.md#replaceable-applications).
The music role needs a configured compatible application. The launcher and
panels require the MyArch Quickshell session; screenshot and recording depend
on their [capture tools](../visual/straight-bar/capture.md).

## Windows and workspaces

| Shortcut | Action |
| --- | --- |
| Super+W | Close the focused window. |
| Super+F | Toggle fullscreen for the focused window. |
| Super+T | Toggle floating for the focused window. |
| Super+arrow keys | Move focus in the chosen direction. |
| Super+1 through Super+9 | Switch to workspace 1 through 9. |
| Super+0 | Switch to workspace 10. |
| Super+Shift+1 through Super+Shift+9 | Move the focused window to workspace 1 through 9. |
| Super+Shift+0 | Move the focused window to workspace 10. |
| Super+left mouse drag | Move a window. |
| Super+right mouse drag | Resize a window. |
| Super+Shift+Escape | Exit the Hyprland session immediately. |

## Hardware keys

| Key | Action |
| --- | --- |
| Volume up / down | Raise / lower output volume by 5%, with OSD when the shell is available. |
| Mute | Toggle output mute, with OSD when available. |
| Microphone mute | Toggle default microphone mute. |
| Brightness up / down | Raise / lower screen brightness by 5%, with OSD when available. |
| Play or Pause | Toggle media playback. |
| Next / Previous | Skip to the next / previous media track. |

The volume and microphone controls require PipeWire's `wpctl`; brightness
requires `brightnessctl`, and media playback keys require `playerctl` and a
compatible player. Actual keys and devices vary by hardware. The volume and
brightness helper has a documented fallback if the shell is unavailable.

The example's redundant Super+Q/C/E/V/R/M aliases were removed; use the MyArch
shortcuts above. The example scratchpad, pseudo-tiling, split toggle and mouse
wheel workspace bindings were also removed from the basic set. They can be
added deliberately in the user override without changing the project defaults.
