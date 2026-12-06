# IA panel design

The IA button opens a square panel with the agent and subscription status.
The default view shows a disconnected agent and an unlinked account. In the
standalone Qt preview, **Exemplo** shows an illustrative running agent and
plan, including used percentages and renewal labels for the five-hour and
weekly windows. These values are sample data, and the experimental Quickshell
host displays the disconnected view.

**Iniciar Codex** previews launching in `~/Documents/IAs/Codex`.
**Editar AGENTS.md** previews opening `~/Documents/IAs/Codex/AGENTS.md`
in an editor. Both buttons display local simulation feedback. The folder and
file paths are design targets.

| Preview | Details |
| --- | --- |
| [Disconnected](disconnected.png) | Default view with agent and subscription status |
| [Example](example.png) | A sample agent, plan and two usage windows |
| [Compact keyboard view](compact.png) | Both actions stay visible, including the file path shown by Edit |

Run `./experiments/visual/straight-bar/run.sh` and open **IA**. Press `Space`
on **Exemplo** to switch to the sample values. Use `Tab` to focus the content
and `↑` or `↓` to scroll it, then `Esc` to close.
Use `Tab` to reach the two footer actions and `Space` to activate them.

[AgentPanel.qml](../../../../experiments/visual/straight-bar/AgentPanel.qml)
contains the layout and local sample values.
