# Active development round

- **Round** `straight-bar-notebook-local-pilot`
- **Roadmap item** [Isolated Quickshell runtime pilots](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `0c80303ebf149a2c91942fa98737526deccc0a4f`
- **Work branch** `main`
- **Delivery** The commit publishing this entry corrects pilot startup and records the [local notebook result](../audits/2026-12-04-straight-bar-wayland-host.md#local-notebook-pilot).
- **Next actor and action** The Omarchy workstation still needs its own local preflight. On the next continuation from the notebook, Codex can select a separate isolated integration check.
- **Authorization** The owner asked to continue directly from the notebook. This round uses the existing reversible pilot.

> Estou na faculdade, diretamente do notebook. Vamos continuar.

## Plan

- Run the preflight using the current local Wayland connection.
- Start the existing nested pilot in a separate window. Drive the Arch
  menu and the disposable demonstration entry inside the nested session.
- Close the pilot, verify cleanup, and record whether the notebook and
  Omarchy workstation have each been verified.

## Result and verification

- The local Wayland preflight passed. The first run timed out when querying
  Hyprland while the child compositor was still initializing. The runner now
  waits for an active nested output before starting Quickshell and retries
  timed-out compositor queries within its startup deadline.
- The notebook pilot then opened a 940 × 1016 nested output. A click opened
  the Arch menu, **Aplicativos** handed keyboard focus to the launcher,
  search found and opened **MyArch Demo**, and the sample field displayed
  typed text. Inputs targeted the nested socket.
- SIGINT ended the owned pilot process group. The nested compositor exited
  and the original Wayland socket retained its identity. The changes were
  checked by the straight-bar suite and Python syntax validation.
