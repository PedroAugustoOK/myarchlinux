# Clipboard history design

The centered square panel has a searchable list and a preview of the
selected image, text or link. The search starts at the top, and a thin divider
separates the two panes. A lavender edge marks the selected entry. On a compact
window, **Prévia** and **Voltar** switch between the list and the selected item.
[Owner's sketch](../README.md#volume-and-brightness-osd-and-clipboard).

| Preview | Details |
| --- | --- |
| [Image](image.png) | Sample history and the selected image |
| [Filtered text](filtered.png) | Matching entry and simulation feedback |
| [Compact history](compact.png) | List and buttons in a 320 × 220 window |
| [Compact preview](compact-preview.png) | Selected text in the compact view |

[Compare with the first clipboard design](https://github.com/PedroAugustoOK/myarchlinux/blob/76aeb00fc86e08974095791d3b10069390fdde15/docs/visual/straight-bar/clipboard/README.md).

Run `./experiments/visual/straight-bar/run.sh` and press `F3`. Start typing
to filter the list, use `↑` and `↓` to select, and press `Enter` for simulated
copy. `Tab` reaches the footer actions. **Remover** deletes the selected
entry from the in-memory sample history. `Esc` closes the panel.

The Qt preview and the Quickshell IPC surface use fixture data. Copying
shows feedback in the panel. System clipboard integration follows the
design phase. [Experimental host commands](../runtime-pilots.md#try-the-experimental-bar-in-hyprland).

[ClipboardPanel.qml](../../../../experiments/visual/straight-bar/ClipboardPanel.qml)
contains the fixtures and layout. The included sample image copies the
project-created GPLv3 wallpaper fixture byte for byte at revision
`88412f54d252d615029fd49f10a07681892bba4b`.
[Original fixture](../../../../experiments/visual/preview/wallpapers/synthetic-4.png) ·
[Asset provenance](../../visual-assets-and-licenses.md).

The Material Symbols Rounded subset adds `image`, `link` and
`description` from the [pinned font](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf).
[Bundled Apache 2.0 license](../../../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt).
