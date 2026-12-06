# Notifications panel design

The bell between IA and Wi-Fi opens a separate square panel. Compact rows show
the app or event, a message, and a timestamp. Select a row to read the full
message and reach its actions. The header and footer remain visible as the
list scrolls. [Owner's sketch](../README.md#notifications-calendar-and-clock).

| Preview | Details |
| --- | --- |
| [Recent notifications](recent.png) | Focus starts on the newest notice |
| [Expanded actions](details.png) | An expanded sample download shows its actions and Archive |
| [History and Do Not Disturb](history.png) | Archived notices keep their original order |
| [Empty recent list](empty.png) | Archive All moves recent notices into History |
| [Compact keyboard view](compact.png) | The focused action is visible in a 320 × 220 window |

Run `./experiments/visual/straight-bar/run.sh` and select the bell. Use `Tab`
or `Shift+Tab` to move between controls, `Space` to expand a focused notice or
activate an action, and `Esc` to close the panel. **Arquivar** and **Arquivar
todas** move sample notices into **Histórico**. **Não perturbe** changes the
bell and toggle state for the preview session.

Both the Qt preview and the experimental Quickshell surface use sample
notifications. Sample actions display feedback, and archive and mute states
live in memory. Desktop notification delivery and suppression belong to
runtime integration. [Experimental host commands](../runtime-pilots.md#try-the-experimental-bar-in-hyprland).

## Where to edit

- [NotificationsPanel.qml](../../../../experiments/visual/straight-bar/NotificationsPanel.qml)
  contains sample notices, expanded actions, and archive and mute states.
- [TopBar.qml](../../../../experiments/visual/straight-bar/TopBar.qml)
  defines the bell, including its muted icon.

The Material Symbols Rounded subset adds notifications, notifications off,
event and download to the 20 existing glyphs. The subset was rebuilt with
FontTools 4.61.1 from the same source revision and retains the font metadata.
[Pinned upstream font](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf) ·
[Bundled Apache 2.0 license](../../../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt).
