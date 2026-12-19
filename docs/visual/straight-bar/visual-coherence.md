# Visual coherence across the straight bar and shell surfaces

The first pass covers the straight bar, central and session menus, capture,
launcher, wireless, volume, monitors, notifications, resources and shortcuts.
The [straight-bar references](README.md) establish the Arch mark, bar order,
square frame and IBM Plex Sans. The revised surfaces use the same theme
palette and preserve their keyboard actions.

[Before and after in Veredas Light](visual-coherence-comparison.png) ·
[Oráculo Dark preview](visual-coherence-dark.png)

## Rounded control preview

Open the Arch menu and choose **Aparência → Cantos**. The row shows the
current style. Click it or press Enter or Space to switch in place. Sharp
uses square corners. Rounded uses a 12-pixel radius on shell panels and
Hyprland application windows, 8 px on the bar and up to 6 px on shared
controls. Picker lists and appearance thumbnails leave space for the
inner curve so their contents do not paint over the frame.
The floating bar's corners show the desktop through its transparent surface.
Workspace and status highlights follow the same corner style, as do the
tracks and thumbs of the Wi-Fi and Bluetooth switches and the power controls.

The preview starts in Sharp and supports `--rounded` as its starting style.
The native MyArch session saves an explicit choice in the `cornerStyle`
entry of `$XDG_CONFIG_HOME/myarchlinux/desktop.ini`, with
`~/.config/myarchlinux/desktop.ini` as the default path. Until a choice is
saved, it uses Hyprland's effective radius, with a cap of 8 px on the bar.
An explicit choice updates Hyprland's radius for the session and is reapplied
after a configuration reload. Switching palettes preserves the style.
To return to the configured compositor radius, stop the MyArch shell,
remove the `cornerStyle` entry, then reload Hyprland and start the shell.
Application-specific Hyprland window rules and toolkit-owned controls retain
their own geometry.

[The corner control in both styles](appearance-corners.png) ·
[The installed notebook selector](appearance-corners-notebook.png)

The archived paired dark captures show the launcher, volume and brightness OSD
before the desktop-wide update.
The compact light pair shows the launcher and OSD at 320 × 220.
The left image in each pair is sharp and the right image is rounded.
The sharp dark captures matched the baseline pixel for pixel.

[Dark comparison](rounded-controls.png) · [Compact light comparison](rounded-controls-compact.png)

## Findings and changes

| Observed at `813b895` | Refinement |
| --- | --- |
| The bar and menu mixed an outlined Material family with heavier Nerd glyphs. Themes, wallpapers and capture shared one pictogram. Suspend and hibernate also looked identical. | System icons use the rounded Material subset. Related controls share glyph definitions, while distinct actions get distinct symbols. The Arch mark, tray chevron, signal-aware Wi-Fi, battery meter and launcher application icons retain their roles. |
| The resource monitor appeared next to the clock on the bar and below the monitor settings in the central menu. | Configuration follows the bar's order for resources, Wi-Fi, Bluetooth, volume, monitors and battery. Keyboard shortcuts follow a divider. |
| The central and session menu titles, row icons and shortcuts used different visual sizes. Several window headers started without the icon used for their bar action. | System menus use the same rows, icon columns and separators. Wireless, volume, monitor, notification and resource headings use the shared title layout. Search and selection controls use the same body scale and align text with their own content. |
| Fixed-width labels cropped ordinary monitor names inside the display diagram. | Monitor names use Plex Sans captions with two lines available. Longer names can still elide at the edge of a tile. |
| The bar used its dense arrangement only below 560 logical pixels. The resource button and right group could compete for space when the battery was present. | The compact arrangement begins at 660 logical pixels. The clock stays centered when it fits and shifts just enough to clear the resource button and right group when needed. |

The [shared metrics](../../../experiments/visual/straight-bar/appearance/ShellStyle.qml)
set 17 px titles, 14 px body text, 12 px captions, 18 px symbols and an
8 px icon-to-label gap. Standard menus use 36 px rows and compact menus
use 29 px rows. The window inset is normally 16 px and drops to 12 px
where space is limited. These are logical QML dimensions. The shell
continues to use its existing compositor scale and theme colors.

## Monospaced type preview

[Light comparison](plex-mono-light.png) · [Dark comparison](plex-mono-dark.png)

Run `./experiments/visual/straight-bar/run.sh` to use the installed IBM Plex
Mono in the standalone preview. Pass `--sans` to open IBM Plex Sans. The
comparison captures use identical font sizes, content, geometry and icons.
The window title identifies Mono mode and reports when the family is
unavailable. See the [installed font stack](../../project/typography.md).

The wider text is visible in the Wi-Fi panel. At 14 logical px, **Wi-Fi
institucional** measures approximately 113 px in Sans and 159 px in Mono, with
123 px available in the 320 px panel. The renders show that original elision
and the original connected-row caption, using sample networks and the Oráculo
palettes. The current preview uses **Institucional** and keeps the signal and
band in a shorter connection summary that fits at compact widths.
[Current compact Wi-Fi in light and dark](wireless/wifi-mono-compact.png)

## Icon font provenance

The revised `MaterialSymbolsRounded-Bar.ttf` is a subset of the same upstream
Material Symbols Rounded font, version 2.978 at revision
`10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7`. It retains the 48 code points
from the previous subset and adds 21 referenced by
[ShellIcons.js](../../../experiments/visual/straight-bar/ShellIcons.js).
The font was regenerated with FontTools 4.60.1 by subsetting the pinned
variable font to the union of those sets, with its four axes and default
settings preserved. The repository's adjacent Apache 2.0 license matches
the upstream license. The font retains Google's copyright record.
The launcher round adds `folder` (`U+E2C7`), `calculate` (`U+EA5F`),
`terminal` (`U+EB8E`) and `text_snippet` (`U+F1C6`) from that pinned revision,
using FontTools 4.60.1 again on the union of the previous character map and
these four code points. Verification compared all 69 previous glyphs and
advances at the default axes and one non-default axis combination.
[Pinned font](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf) ·
[Pinned license](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/LICENSE)

## Review

The captures show the same synthetic data in the offscreen Qt preview.
The before image uses the recorded comparison base, and the after image
uses this round's source. The isolated Wayland check exercises the real
layer-shell surfaces, keyboard dismissal and confirmations with disposable
services. Review light and dark surfaces in the preview before any live
installation. The next design pass can apply the same rules to the appearance
pickers, package installer, clipboard and other independent windows.
