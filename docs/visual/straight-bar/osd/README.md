# Volume and brightness OSD

A square, lower-center indicator shows an icon, level bar and percentage.
Mute uses a dimmed bar and the label **Mudo**. A new adjustment replaces the
current reading and restarts the 1.6-second display timer. The surface
accepts no keyboard focus and uses a click-through region in Quickshell.
[Owner's sketch](../README.md#volume-and-brightness-osd-and-clipboard).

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

[LevelOsd.qml](../../../../experiments/visual/straight-bar/LevelOsd.qml)
contains the layout and dismissal timer. The brightness glyph adds
`light_mode` to the existing Material Symbols Rounded subset.
[Pinned font](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf) ·
[Bundled Apache 2.0 license](../../../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt).
