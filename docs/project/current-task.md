# Active development round

- **Round** `straight-top-bar-typography-and-controls`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex implements and validates the updated visual preview.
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
