# Active development round

- **Round** `straight-top-bar-typography-and-controls`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** The owner reviews the [updated capture](../../experiments/visual/straight-bar/preview-typography.png) or runs the preview to inspect both clock formats, the tray movement and the workspace colors. Codex resumes with requested visual changes or a separately approved panel design.
- **Comparison base** `bdd0b7b14ea323491bd0c62f51737fb145dd28f1`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Apply the owner's typography, workspace, clock and status design to the straight-bar lab. The [Island review](../visual/minflair-visual-specification.md#measured-differences-for-owner-review) remains pending. Host, services and system-wide font configuration remain separate work.

> Vamos fazer assim
> Fontes: BM Plex Sans para o shell e uso geral.
> Para o terminal vamos usar JetBrains Mono Nerd Font.
> Não pensei em uma fonte para os ícones mas acho que será JetBrains Mono Nerd Font.
>
> Eu gostaria que na direita tivesse a logo do Arch linux, futuramente será um botão para abrir um menu
> Os Workpaces podem ser apenas os números com um destaque na cor da workspace ativa no momento. Devem mostrar somente as 5 primeiras, com um cor opaca quando vazia e uma cor um pouco mais chamativa quando com um software. As outras workspaces devem aparecer somente quando tiverem ativas ou com softwares nelas.
>
> O relógio ficará no centro e deve seguir a seguinte ordem, data na direita (qui. 3 dez) e hora na esquerda (23:27). Deve ter um opção para relógio de 12 horas com AM e PM.
>
> Os itens da direita estão atualmente nesta ordem:
> System tray, Wifi, Bluetooth, Volume, Monitor, IA.
>
> Quero na seguinte ordem:
> System tray, IA,  Wifi, Bluetooth, Volume, Monitor.
>
> Além disso o botão do system tray deve ser apenas um "<". Que vai para esquerda ao passar o mouse por cima.
> Os ícones devem ser aqueles usados pelo Material Shell ou os mesmos ícones usados pelo illogical-impulse.

> Me confundi para a fonte de ícones deve ser a Material Symbols Rounded.

## Plan and acceptance

- Use IBM Plex Sans for the bar, JetBrains Mono Nerd Font for the simulated terminal and Material Symbols Rounded for the system glyphs. Inspect and record asset licenses. Keep the Arch mark at the far right as the fixed slot for a future menu.
- Add separate empty, occupied and active workspace colors and test the visibility rule for IDs beyond 5. Keep the fixture clock centered and format Portuguese day and date after the time. Provide a reversible 12/24-hour option.
- Apply the requested status order and an independently animated leftward tray glyph on hover. Validate assets, input and layout at compact and wide widths. Keep earlier captures and publish a new review capture and handoff.

## Result and review

Run `experiments/visual/straight-bar/run.sh` in a graphical session. The bar is
36 logical units high. The first five workspace numbers are always in the model.
An additional workspace appears in numeric order when active or occupied.
The sample distinguishes empty, occupied and active numbers by color. The clock
is centered and displays `23:27` before `qui. 3 dez`. Click the clock or press
`T` to switch between 24-hour time and 12-hour time with uppercase AM or PM.

The order is tray, AI, Wi-Fi, Bluetooth, volume, monitor and Arch at the far
right. The tray displays a literal `<`, which moves three logical units left
on hover within its fixed slot. The tray and status controls are visual fixtures.
The Arch glyph occupies the future menu slot. It falls back to the label `Arch`
if the installed Nerd Font is unavailable. The initial capture and both local
conversation sketches were preserved.

### Typography and asset provenance

- The requested UI and general-use type direction is IBM Plex Sans. The lab
  loads unmodified Regular and Medium TTFs from [IBM Plex revision `ba3013d`](https://github.com/IBM/plex/tree/ba3013d72a8419a22c758cc51c44e04ac7ea565b/packages/plex-sans/fonts/complete/ttf)
  with the accompanying [SIL OFL 1.1 notice](../../experiments/visual/straight-bar/fonts/OFL-IBM-Plex.txt).
- JetBrains Mono Nerd Font Mono is selected for the terminal fixture when
  installed. The Arch mark uses the installed font's `linux-archlinux` glyph
  at U+F303. The prototype uses the mark to refer to Arch Linux within the
  MyArchLinux preview. [Nerd Fonts glyph registry](https://github.com/ryanoasis/nerd-fonts/blob/adbd16ab7ca911eaca7ce3b0f2b7994207c7ecae/glyphnames.json),
  [Arch Linux artwork and mark policy](https://archlinux.org/art/).
- The system icons use a local five-glyph subset of Google's uninstantiated
  [Material Symbols Rounded variable font at `10ecc14`](https://github.com/google/material-design-icons/tree/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont).
  FontTools 4.61.0 generated the subset with `--unicodes=U+E65F,U+E63E,U+E1A7,U+E050,U+EF5B`
  and `--name-IDs='*'`. These are `auto_awesome`, `wifi`, `bluetooth`,
  `volume_up` and `monitor`, respectively. The subset retains the upstream
  family and copyright metadata and ships with its [Apache 2.0 license](../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt).
  The [illogical-impulse component at `21733c3`](https://github.com/end-4/dots-hyprland/blob/21733c3ca7f4edc20faafedea844dc96002c6f7f/dots/.config/quickshell/ii/modules/common/widgets/MaterialSymbol.qml)
  confirms the font family. Its source was inspected for reference.

### Verification

Qt 6.12.1 offscreen/software at scale 1 reported four passes with zero failures
or skips for the [focused preview tests](../../experiments/visual/straight-bar/tests/tst_preview.qml)
at 320 and 1100 logical units, including setup and teardown. The checks cover
workspace visibility and color, glyph font and order, tray hover and reset, and
clock toggling by pointer and keyboard. The settled 12-hour case initially
overlapped the status group at 320 units. Narrower compact slots corrected it,
and the regression check now waits for the clock row to settle. Both output
sizes were inspected. The launcher stayed up to the expected two-second isolated
timeout. `qmllint --max-warnings 0`, `sh -n` and `git diff --check` passed.
Remote main held the original plan at `f2292a5` and the font correction at
`5f31e9a` before implementation. The earlier Island baseline was outside this run.
