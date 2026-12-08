# Active development round

- **Round** `straight-bar-notebook-local-pilot`
- **Roadmap item** [Isolated Quickshell runtime pilots](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `0c80303ebf149a2c91942fa98737526deccc0a4f`
- **Work branch** `main`
- **Delivery** Live verification of the nested pilot on the notebook's local graphical session and an updated handoff.
- **Next actor and action** Codex runs the disposable pilot on the notebook and verifies launch, keyboard input and cleanup.
- **Authorization** The owner asked to continue directly from the notebook. This round uses the existing reversible pilot.

> Estou na faculdade, diretamente do notebook. Vamos continuar.

## Plan

- Run the preflight using the current local Wayland connection.
- Start the existing nested pilot in a separate window. Drive the Arch
  menu and the disposable demonstration entry inside the nested session.
- Close the pilot, verify cleanup, and record whether the notebook and
  Omarchy workstation have each been verified.
