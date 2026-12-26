# MyArch Hyprland keybindings

These are the project defaults in [bindings.lua](../../experiments/visual/hyprland/defaults/bindings.lua).
Super is the Windows/logo key. Use [personal bindings](hyprland/bindings.md) in
`~/.config/hypr/bindings.lua`. The optional `myarch.lua` loads last. The guide describes the repository
version; the [active round](current-task.md) records deployment and active-session
verification. See the [configuration guide](hyprland-configuration.md) for
overrides and recovery. The [shortcuts window](../visual/straight-bar/shortcuts/README.md)
reads the running compositor and updates while open; this guide describes the
project defaults and can differ from user overrides.

## Applications and shell

| Shortcut | Action |
| --- | --- |
| Super+Enter | Open the default terminal. |
| Super+Shift+F | Open a new window of the selected file manager when its desktop entry supports it. |
| Super+Shift+B | Open the default browser. |
| Super+Shift+M | Open the default music application. |
| Super+Shift+N | Open the default editor. |
| Super+Shift+T | Open [btop](../visual/straight-bar/resources/README.md#detailed-monitor-with-btop) in a centered floating window. |
| Super+Space | Toggle the application launcher. |
| Super+Alt+Space | Toggle the central menu. |
| Super+Escape | Toggle the system session menu. |
| Super+C / Super+V | Copy / paste, using terminal-specific shortcuts where recognized. |
| Super+X / Super+A | Cut / select all, using the application's Ctrl shortcuts. |
| Super+Ctrl+P | Open [notebook power controls](notebook-power.md). |
| Super+Ctrl+L | Lock the session with swaylock. |
| Super+Ctrl+I | Toggle stay awake for the automatic saver and lock. |
| Super+Ctrl+Alt+Comma | Toggle Do Not Disturb. A muted bell by the clock marks the active state. |
| Super+Ctrl+V | Open clipboard history. |
| Super+Ctrl+C | Toggle the capture menu. |
| Super+Ctrl+K | Toggle the keyboard shortcuts window. |
| Super+Ctrl+T | Toggle the theme selector. |
| Super+Ctrl+Space | Toggle the wallpaper selector. |
| Print | Open screenshot capture. |
| Alt+Print | Open recording options, or stop an active recording. |

Application shortcuts use the configured [default application roles](hyprland-configuration.md#replaceable-applications).
Use **Configuração → Aplicativos padrão** in the central menu to change them.
The music role needs a configured compatible application. The launcher and
panels require the MyArch Quickshell session; screenshot and recording depend
on their [capture tools](../visual/straight-bar/capture.md).

## Windows and workspaces

| Shortcut | Action |
| --- | --- |
| Super+O | Toggle the focused window’s pop/pin state. |
| Super+W | Close the focused window. |
| Super+F | Toggle fullscreen for the focused window. |
| Super+T | Toggle floating for the focused window. |
| Super+arrow keys | Move focus in the chosen direction. |
| Super+Shift+arrow keys | Swap the focused tiled window with the window in that direction. |
| Super+1 through Super+9 | Switch to workspace 1 through 9. |
| Super+0 | Switch to workspace 10. |
| Super+Shift+1 through Super+Shift+9 | Move the focused window to workspace 1 through 9. |
| Super+Shift+0 | Move the focused window to workspace 10. |
| Super+S | Toggle the special workspace named `magic`. |
| Super+Shift+S | Move the focused window to the special workspace. |
| Super+Page Up / Page Down | Cycle backward / forward through numbered workspaces 1–10, wrapping at the ends; dedicated keys and keypad 9/3 work, with Num Lock on or off. |
| Super+mouse wheel | Switch to the previous or next existing workspace. |
| Super+J | Toggle the Dwindle split direction. |
| Super+P | Toggle pseudo-tiling for the focused window. |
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
shortcuts above. The distinct scratchpad, pseudo-tiling, split toggle and mouse
wheel actions were restored after the regression review.
