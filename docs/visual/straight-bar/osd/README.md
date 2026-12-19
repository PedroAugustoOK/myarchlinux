# Volume and brightness OSD

The 320 × 54 logical-pixel sharp variant of the owner’s reference appears at
the lower center with a foreground icon, percentage and the same square slider
style as the Volume and Monitors panels: a six-pixel track and a twelve-pixel
outlined handle. The surface uses the active theme’s frame, border and accent.
Mute uses a dimmed bar and the label **Mudo**. A new adjustment replaces the
current reading and restarts the 1.1-second timer. Text-only confirmations
and errors stay readable for 1.6 seconds. The OSD layer opens and closes
directly in Hyprland. The surface
accepts no keyboard focus and uses a click-through region in Quickshell.
[Owner's sketch](../README.md#volume-and-brightness-osd-and-clipboard).

## Level feedback refinement

Errors and playback mute confirmations wrap their full text at compact
widths. Unavailable controls use the theme's warning color on the icon.
Numeric readings keep the existing track and outlined handle. The next
successful reading clears the warning style and starts a fresh timeout.
The first reading and the switch between volume and brightness draw at
the applied position. Further changes update the number immediately and
move the track fill and handle together over 64 ms. This follows
**Aparência → Animações** and retargets from the current position on
repeated or reversed adjustments.
[Compact reading and failed-adjustment feedback](feedback-refinement.png)

| Preview | Details |
| --- | --- |
| [Volume](volume.png) | An example output level |
| [Mute](mute.png) | The muted icon and retained output level |
| [Brightness](brightness.png) | An example brightness level |
| [Compact window](compact.png) | The lower-center OSD in a 320 × 220 Qt window |

Run `./experiments/visual/straight-bar/run.sh` and try the shortcuts with
the desktop preview focused and its panels closed.

- `Alt+↑` or `Alt+↓` changes the sample output volume by five points.
- `Alt+M` toggles output mute. An explicit level adjustment unmutes.
- `Alt+Shift+↑` or `Alt+Shift+↓` changes the sample brightness by five points.

Volume uses the same sample state as the Volume panel. The brightness OSD has
its own sample value. The Quickshell host exposes explicit IPC commands for
the same presentation. [Experimental host commands](../runtime-pilots.md#try-the-experimental-bar-in-hyprland).

## Live multimedia keys

The MyArch Hyprland layer routes volume up/down/mute and brightness up/down
through `level_control.py`. The session socket carries these five actions
to the same Quickshell controls used by the regular IPC handlers. The
client uses regular IPC if the socket is absent. Holding the mute key
issues one toggle. The four volume and display-brightness adjustment keys
start repeating after 240 ms on Hyprland with Lua pressed-key tracking.
A shorter session delay takes precedence. Repeats use the session rate
and stop when the compositor clears the held key. Hyprland versions without
the needed Lua API use native shortcut repeat.
[Hyprland input settings](https://wiki.hypr.land/0.57.0/configuring/core/config-options/#input) ·
[Lua utilities](https://wiki.hypr.land/0.57.0/configuring/core/advanced-configuration/lua-utilities/)

Each successful adjustment explicitly shows the OSD, including an unchanged maximum
or minimum. The brightness service keeps its helper ready and serializes
requests, reading the applied hardware level after adjustment. It keeps
its existing minimum of one raw hardware unit; the displayed rounded percentage
can therefore be zero even though the backlight is not switched off. A missing
output or brightness device shows an unavailable message. The original `wpctl`
and `brightnessctl` actions remain a fallback when the shell cannot accept a
request; when the shell itself is unavailable no OSD can be displayed. An IPC
timeout does not repeat the action because its result is unknown. Microphone
mute and media playback shortcuts are untouched.

The previous OSD file before the slider styling update is saved at
`/usr/local/share/myarchlinux/osd-backups/slider-20261211-1vo7udgv/LevelOsd.qml`.
Compare current and saved files before restoring it, and preserve later edits.

The earlier local runtime update is backed up under
`/usr/local/share/myarchlinux/osd-backups/osd-20261211-hnns1fla/` with prior
`straight-bar` and `hyprland` directories. Compare and preserve subsequent edits
before recovering. The atomic directory-exchange procedure in the
[theme recovery guide](../themes/theme-system.md#validation-and-recovery) can be
adapted for these two directory names and this backup path, then Hyprland must be
reloaded and checked for configuration errors. A Quickshell watcher may still
observe an older exchanged inode: inspect its `/proc/<pid>/fdinfo` inotify
inode against the available `shell.qml` files before notifying it and verify
an actual `Reloading configuration` / `Configuration Loaded` log entry. Do not
assume touching the latest backup caused a reload. The owner should review the
physical shortcuts, actual volume and brightness levels, icon alignment and
contrast on the notebook.

[LevelOsd.qml](../../../../experiments/visual/straight-bar/LevelOsd.qml)
contains the layout and dismissal timer. The brightness glyph adds
`light_mode` to the existing Material Symbols Rounded subset.
[Pinned font](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf) ·
[Bundled Apache 2.0 license](../../../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt).
