# IA panel design

The IA button opens a square panel with the agent and subscription status.
The default view shows a disconnected agent and an unlinked account. In the
standalone Qt preview, **Exemplo** shows an illustrative running agent and
plan, including used percentages and renewal labels for the five-hour and
weekly windows. The native Quickshell host displays the disconnected view.

In the standalone preview, two icons sit at the right of the IA heading.
The play icon, **Iniciar Codex**,
previews launching in `~/Documents/IAs/Codex`. The pencil,
**Editar AGENTS.md**, previews opening `~/Documents/IAs/Codex/AGENTS.md`.
The controls have hover tooltips and accessible names. Both show local
simulation feedback below the panel content. The native view shows the
connection and account statuses without simulated controls or a fixture path.
Both states keep their primary status text above any secondary usage labels.

[Redesigned compact example and disconnected states](refinement.png)

| Preview | Details |
| --- | --- |
| [Disconnected](disconnected.png) | Default view with agent and subscription status |
| [Example](example.png) | A sample agent, plan and two usage windows |
| [Compact keyboard view](compact.png) | Both actions stay visible, including the file path shown by Edit |

Run `./experiments/visual/straight-bar/run.sh` and open **IA**. Focus starts
on the play icon. Use `Tab` to move to the pencil, the scrolling content and
the **Exemplo** toggle. `Space` activates the focused button, `↑` or `↓`
scrolls the content, and `Esc` closes the panel.

[AgentPanel.qml](../../../../experiments/visual/straight-bar/AgentPanel.qml)
contains the layout and local sample values.

The Material Symbols Rounded subset adds `play_arrow` and `edit` from the
same pinned font revision. [Font source](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf) ·
[Bundled Apache 2.0 license](../../../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt).
