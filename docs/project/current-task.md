# Active development round

- **Round** `straight-bar-installer-and-menu-revision`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `ba0b72fedbbac693a15a55b399a57de67675f027`
- **Work branch** `main`
- **Delivery** The commit publishing this entry includes [three independent installer windows and the centered Arch menu](../visual/straight-bar/installer-menu/README.md). Appearance pickers are retired from the active preview.
- **Next actor and action** The owner can review the revised installer layout and menu navigation in the fresh captures and preview.
- **Authorization** The owner requested the corrections quoted below.

> Pontos de atenção:
>
> O instalador de pacotes não deve conter uma opção apra Pacotes, Aur e Flatpal. Cada um terá suas janela própria. Além disso o isntalador não está NEM PERTO do Design proposto.
>
> A logo do do arch deve levar para um menu de janela, assim como as outras, coloquei uma print de como o Omarhcy faz na pasta de Downloads.
>
> Vamos abandonar o design do Seletor de wallpapers e temas. Ambos péssimos por agora.

## Plan

- Replace the source filter with independent Official Packages, AUR and
  Flatpak windows. Follow the reference structure with one search header,
  marked rows, a dense key-value pane, warnings and keyboard hints.
- Rework the Arch surface as a centered command window with icon-led
  categories, a level of navigation and keyboard focus. Use the owner's
  local screenshot as an interaction reference.
- Remove the Theme and Wallpaper Picker entry points and appearance state
  from the active preview. Preserve the prior designs in Git and retain
  the original sketches.
- Verify all three installer windows and menu transitions in wide and
  compact previews, and publish fresh evidence.

## Result and review

- Official Packages, AUR and Flatpak have independent catalogs and windows,
  with entry points on F8, F9 and F10 and through the Arch menu. The revised
  installer uses a monospace search header, marked results, a ruled
  key-value detail pane, and footer shortcuts. The AUR example includes
  the warning and a read-only sample of PKGBUILD metadata.
- The Arch mark opens a centered MyArch window with icon-led categories.
  The local Omarchy screenshot supplied the interaction reference and
  remained outside the repository.
- Theme and wallpaper picker shortcuts, state and components are removed
  from the active preview. The prior designs and original sketches remain
  available through the [archived review links](../visual/straight-bar/completion/README.md#retired-designs).
- Reviewed seven new wide and compact captures, including the AUR warning
  and the Install submenu.

## Verification

- `qmllint`, Markdown link checks and `git diff --check` passed.
- All 24 Python tests and 399 nested Qt checks passed across the batches
  and targeted rerun, with the existing Island shadow raster skip. The
  straight-bar cases verify centered menu navigation, three independent
  catalogs, marking, simulated installation, metadata scrolling, and removal
  of the two retired surfaces.
- The isolated Hyprland host opened its 11 existing surfaces and passed
  keyboard dismissal, panel switching, OSD timeout and bar cleanup.
