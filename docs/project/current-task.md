# Current task — Theme-specific wallpaper choices

- **Round** `theme-wallpaper-collections`
- **Status** Deployed; physical review pending
- **Comparison base** `8b542c6` on `main`
- **Next actor** Owner: review theme collections when images are available

## Owner instruction and authorization

> Como os temas funcionam? Quero que cada tema tenha suas opções de wallpapers, assim como o Omarchy faz.
> Não precisa gerar nenhum tema ou wallpaper por enquanto.

Explain the existing palettes, integrations and per-theme remembered choice.
Implement per-theme wallpaper collections inspired by Omarchy, without adding
or generating themes or wallpaper images. Preserve existing saved wallpaper
choices and folder browsing, handle empty or absent collections gracefully,
and support personal themes. Inspect the current implementation and the
upstream reference without copying code or images. Test switching, discovery,
empty states and prior settings in private fixtures. Publish the bounded plan,
then deploy reversibly, document use and recovery, commit, push and verify.

The [previous window-dismissal round](https://github.com/PedroAugustoOK/myarchlinux/blob/8b542c6/docs/project/current-task.md)
remains deployed pending physical acceptance.

## Implementation and verification

The live picker now discovers packaged and personal images for the active
validated theme ID; it retains arbitrary-image browsing and includes the
current selection when it is outside the collection. It does not create,
copy or generate images. Missing and empty collections show an empty state;
opening the picker again refreshes a directory created after startup. The
existing persisted per-theme wallpaper behavior is unchanged, including the
background-color fallback when no selection exists. The standalone design
preview keeps its six synthetic examples. Details and the owner-facing path are
in the [theme guide](../visual/straight-bar/themes/theme-system.md#per-theme-wallpaper-collections).

The upstream [Omarchy manual](https://github.com/omacom/omarchy/blob/quattro/manual/39-backgrounds.md)
was consulted for the directory-per-theme concept; no upstream code or images
were imported. Plan checkpoint `dcb73a2`, comparison base `8b542c6`.

- Isolated Qt Quick tests passed (5 cases): discovery from a fixture folder,
  changing to a missing theme, existing current image, invalid ID, and existing
  wallpaper picker behavior at wide and compact sizes.
- `python -m unittest discover -s tests -p test_straight_bar_theme.py -v`:
  12 passed. The private Wayland fixture passed Escape/outside click for 17
  panels, geometry at four scales and a rotated second output. It used private
  desktop state and did not apply a real theme or manipulate personal images.
- The two original installed files matched the comparison base and were saved
  at `~/.local/state/myarchlinux/backups/theme-wallpapers-4tgIFVzd/`. The
  installed files match source; the running shell reloaded and notification
  and theme IPC responded. Physical theme switching and adding images to actual
  theme folders remain to be checked by the owner.
- Full suite not repeated; the previous Wi-Fi round records existing unrelated
  failures. This round ran the focused checks above.

## Recovery and next action

To recover, compare the two snapshot files with current installed files,
preserve subsequent work and restore them under
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/`, updating
`shell.qml` last to reload. Do not delete personal images or saved theme choices.
Next, the owner may add existing images to a theme folder and review the picker
and theme switch on the physical desktop; no new wallpaper is needed now.
