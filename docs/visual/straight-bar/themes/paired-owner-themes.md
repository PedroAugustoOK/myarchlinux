# Owner theme pairs

The owner selected these three theme families and supplied six source
repositories. The table pins the inspected commits; palette files and MIT
license notices are retained in the corresponding `appearance/themes/`
directories. The imported palette files are unmodified. Preview images and
backgrounds from sources without a separate artwork qualification are retained
alongside them. No upstream scripts or installers are executed.

| Variant | Repository | Commit |
| --- | --- | --- |
| Lula light | [omarchy-lula-light-theme](https://github.com/PedroAugustoOK/omarchy-lula-light-theme) | `14249f3711f8139141ee0787a9f437ed5ef38370` |
| Lula dark | [omarchy-lula-theme](https://github.com/PedroAugustoOK/omarchy-lula-theme) | `69e09154eeafc47c0a0b721636bb45bfb94ae4a5` |
| Oráculo light | [omarchy-oraculo-light-theme](https://github.com/PedroAugustoOK/omarchy-oraculo-light-theme) | `2b69c03d78a66d8ce42838a09213aa550a8c8b73` |
| Oráculo dark | [omarchy-oraculo-theme](https://github.com/PedroAugustoOK/omarchy-oraculo-theme) | `faad1d5349934126d4bc6cc01d49155f0e31ef38` |
| Veredas light | [omarchy-veredas-theme](https://github.com/PedroAugustoOK/omarchy-veredas-theme) | `e0520bf45b5a8ddf07f4b1a1c39f9671e65c5c6c` |
| Veredas dark | [omarchy-veredas-dark-theme](https://github.com/PedroAugustoOK/omarchy-veredas-dark-theme) | `87e621c9bc92618d9cf91a097a73695924d4eb3d` |

The Oráculo dark and Veredas dark READMEs state that wallpapers may have
separate rights. Their images and previews are not redistributed in this
repository. For the owner's local installation, the images from the supplied
repositories are stored in
`${XDG_DATA_HOME:-$HOME/.local/share}/myarchlinux/theme-assets/oraculo-dark/`
and the equivalent `veredas-dark/` directory. Each contains `preview.png`
and `backgrounds/`. The catalog uses these local files if present; without
them it retains the palette, displays a compatibility warning and falls back
to the synthetic preview or a saved wallpaper. To restore them on another
machine, obtain the pinned repositories above and place those two paths in the
matching local asset directories, respecting the upstream notices.

Each variant remembers its own wallpaper. Other personal theme files and old
wallpaper data are preserved, though only these three families are selectable.
The automatic mode control is not provided; the light and dark buttons select
an explicit persistent mode. Folder-only variants use the selected accent and
inherit all other icons from Colloid; see the [Nautilus guide](nautilus.md).

## Palette updates

[Atualizar](../installer-menu/README.md#update-the-system) checks the
default branch of each source above for `colors.toml`. It accepts bounded
palette data with the expected mode, required colors and validated gradients.
Only a complete set can replace the last generation. The installed palettes,
license notices, local artwork, personal templates, mode and wallpaper
selections remain in place. The updater downloads no scripts or artwork.

Changed palettes are stored together in
`${XDG_DATA_HOME:-$HOME/.local/share}/myarchlinux/theme-updates.json`.
The directory catalog falls back to bundled colors if the file is missing
or invalid. The session accepts changes to the current palette after the
theme application succeeds. A busy or unavailable shell can load the new
colors on the next login. To restore the installed colors, move that JSON
file aside, then sign in again. Keep the file to reverse the change.
