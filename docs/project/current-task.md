# Active development round

- **Round** `straight-bar-finish-design-previews`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `3b2510b5368e8c7b428d09f7bd14ce5ebba70cfd`
- **Work branch** `main`
- **Delivery** The commit publishing this entry includes the Package Installer, Theme Picker, Wallpaper Picker, Arch menu, and [complete design review](../visual/straight-bar/completion/README.md).
- **Next actor and action** The owner can review the complete standalone design set. Codex resumes when the owner identifies a design adjustment or authorizes a new phase.
- **Authorization** The owner asked to finish all remaining designs. The reference inventory leaves package installation, themes and wallpapers. The previously requested Arch logo menu also needs a preview entry point.

> Finalize todos os designs que faltam.

## Plan

- Adapt the package mockups into a searchable synthetic catalog with
  Official and AUR sources, detail and warning states, a selection basket
  and simulated installation. Keep the controls usable in a compact window.
- Build theme and wallpaper views with searchable square thumbnails and
  apply exclusively to the mock desktop. Reuse project-created synthetic
  artwork for the preview.
- Make the Arch mark open a keyboard-friendly shortcut menu in the preview.
  Reuse existing windows and avoid adding status items or runtime adapters.
- Capture and verify the completed designs and publish a consolidated
  review index with shortcuts for all current surfaces.

## Result and review

- `F8` opens the package fixture catalog with Official and AUR filters,
  detail and warning states, marked items, and simulated installation.
- `F9` and `F10` open distinct theme and wallpaper previews. The selections
  color the mock desktop and sample windows or change the mock backdrop.
  The preview reuses the project's synthetic wallpaper fixtures.
- `F11` or the Arch mark opens the keyboard-navigable shortcut menu in the
  standalone preview. The existing bar layout and status controls remain.
- The completion index maps the bar and all 19 surfaces to their controls
  and captures. Reviewed seven new wide and compact captures.

## Verification

- `qmllint` passed for the new components, TopBar and Qt preview entry point.
- All 24 repository Python tests and 399 nested Qt checks passed in the
  batched suite, with the existing Island shadow raster skip. The new
  wide and compact flows cover package search, filtering, marking and
  simulation, theme and wallpaper selection, and Arch menu routing.
- The isolated Hyprland host still opened its 11 existing windows and
  overlays and passed Escape, panel switching, OSD timeout, and bar
  reservation cleanup checks.
