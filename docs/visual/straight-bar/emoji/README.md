# Emoji picker design

[Categories and compact search](refinement.png)

The refreshed preview uses a framed search field, a category selection
marker and a separate outline when the grid has keyboard focus. The footer
keeps the selected emoji name visible. The emoji catalog and copy simulation
use the existing preview data.

The centered picker adapts the [owner's sketch](../README.md#emoji-picker)
to the straight-bar design. It uses a square graphite frame, an icon rail
for categories, and a lavender edge on the selected emoji. The footer
identifies the selected emoji by name.

| Capture | What it shows |
| --- | --- |
| [Default](default.png) | Focused search and the Faces grid |
| [Search](search.png) | Accent-insensitive results across categories and simulated copy feedback |
| [Recents](recent.png) | Two choices in most-recent-first order |
| [Empty search](no-results.png) | The message shown when no sample matches |
| [Compact](compact.png) | The 320 × 220 preview with fewer columns |

Run `./experiments/visual/straight-bar/run.sh` and press `F6`.
Search by Portuguese name or a common alias. Up and Down move by grid row
from the search field. Tab moves into the grid for four-way navigation.
Page Up and Page Down switch categories. Enter simulates copy and adds the
choice to Recents. Escape closes the picker.

The local sample contains 76 emojis. Recents keeps up to 16 distinct choices
in preview memory. The desktop clipboard and data outside the preview are
outside this design. Emoji glyphs use Noto Color Emoji when installed and Qt
font fallback otherwise.

[QML component](../../../../experiments/visual/straight-bar/EmojiPanel.qml) ·
[Sample catalog](../../../../experiments/visual/straight-bar/fixtures/EmojiSamples.js)

The bundled Material Symbols Rounded subset retains the previous 39
codepoints and adds `schedule`, `mood`, `eco`, `restaurant`,
`directions_car`, `lightbulb`, `favorite`, `flag` and `search`. The
upstream copyright and license metadata are preserved.
[Pinned upstream font](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf) ·
[Bundled Apache 2.0 license](../../../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt)
