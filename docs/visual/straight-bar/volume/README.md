# Volume panel design

The independent square panel follows the supplied [Volume sketches](../README.md#volume-and-monitors).
Output and microphone each have a device picker and a level with the
percentage next to the slider. The mute buttons preserve the previous level
and show a muted icon and status. Application levels are grouped under the
collapsed **Aplicativos** section.

[Redesigned volume panel with compact and expanded states](redesign.png)

The redesign aligns the output and microphone controls, keeps the last level
visible during mute, and gives longer app names a full caption above the
slider. The device in use keeps its check and theme selection fill while a
neutral outline follows the keyboard cursor. Pointer hover uses a quiet fill.
Escape closes the picker with the same applied device. The panel initially focuses
the output slider when available, with input and device-picker fallbacks.
The fixed header and focus-aware scroll area keep controls usable on a
compact viewport.

| Preview | Details |
| --- | --- |
| [Overview](overview.png) | Output and microphone with the output slider focused |
| [Application levels](apps.png) | Expanded sample application controls |
| [Microphone muted](muted.png) | Muted icon, preserved level and muted status |
| [Compact window](compact.png) | The fixed header stays visible as focus moves to the microphone |
| [Audio unavailable](unavailable.png) | Message shown if the opt-in audio backend fails to load |

Run `./experiments/visual/straight-bar/run.sh` from the repository root.
Open **Volume**, then use the arrow keys on the focused slider for 1-point
steps. Use `Tab` or `Shift+Tab` to move between controls, `Space` to toggle
mute or expand applications, and `Esc` to close. For device selection, open
the picker with `Space`, move with the arrow keys, and confirm with `Enter`.

The default preview uses sample devices and levels. Expand **Aplicativos**
to mute each sample independently or adjust its level. Unmuting restores
the displayed level. A running stream keeps its focused control when
the inventory reloads or moves. When that stream ends, keyboard focus
returns to **Aplicativos**. [Synthetic application mute](application-mute.png) The existing PipeWire
adapter exposes device selection, independent input and output level and mute,
and level and mute for ready playback streams. The bar's secondary activation
and the volume OSD retain their existing routes.
[Pilot guide](../runtime-pilots.md).

## Where to edit

- [VolumePanel.qml](../../../../experiments/visual/straight-bar/VolumePanel.qml)
  contains the sample audio state, layout and section styling.
- [PanelLevel.qml](../../../../experiments/visual/straight-bar/PanelLevel.qml)
  defines the slider and its focus outline. The
  [shared picker](../../../../experiments/visual/straight-bar/PanelPicker.qml)
  styles the device selector. [PanelScroll.qml](../../../../experiments/visual/straight-bar/PanelScroll.qml)
  keeps focused controls visible.

## Icons

The bundled Material Symbols Rounded font is a FontTools 4.61.1 subset.
The Volume design retained the 14 existing glyphs and added microphone,
microphone off, volume off, globe, music note and chat. The subset retains
the upstream copyright and font metadata.
[Pinned upstream font](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf) ·
[Bundled Apache 2.0 license](../../../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt).
