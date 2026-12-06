# Active development round

- **Round** `straight-bar-installer-and-menu-revision`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `ba0b72fedbbac693a15a55b399a57de67675f027`
- **Work branch** `main`
- **Delivery** Three distinct installer windows, a centered Arch menu window and retirement of the appearance pickers from the active preview.
- **Next actor and action** Codex revises the standalone designs and publishes updated wide and compact captures.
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
