# Active development round

- **Round** `straight-bar-agent-actions`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `705b87def4e80256a6c23219234fcfd0c4ce30d4`
- **Work branch** `main`
- **Delivery** Two keyboard-accessible IA action previews and updated captures.
- **Next actor and action** The owner can review both button destinations and the compact panel.
- **Authorization** The owner specified the Codex working directory and both button intents. The current design phase covers simulated actions.

> No painel de IA adicione dois botões:
> 1- Iniciar o agente na pasta padrão (Cada IA tera uma pasta em Documents/IAs/Codex)

> O segundo será para editar o agents.md

## Plan

- Add Start Codex and Edit AGENTS.md to the IA panel, using
  `~/Documents/IAs/Codex` as the displayed directory and placing
  `AGENTS.md` inside it.
- Simulate the two actions within the design scope. Validate keyboard
  activation, feedback and compact layout, then update the panel captures.

## Result and review

- Added **Iniciar Codex** and **Editar AGENTS.md** to the footer. They
  preview actions targeting `~/Documents/IAs/Codex` and
  `~/Documents/IAs/Codex/AGENTS.md`, respectively. Activation only changes
  the feedback text.
- Reviewed [three updated captures](../visual/straight-bar/agent/README.md).
  Both buttons stayed visible at 320 × 220, and the long file path wraps
  under the buttons.
- `qmllint` passed and the straight-bar suite passed all five Python tests
  and 28 Qt cases, including keyboard activation of both buttons and the
  resulting destination text.
- A private nested Hyprland check verified the updated 384 × 221 panel,
  Escape dismissal, IPC reopening, and switching to Wi-Fi.
- All 24 Python tests passed across two runs after discovery was interrupted.
  The nested Qt suites reported 387 passes and the existing offscreen skip
  for the Island shadow raster.
