# Project State — Current Handoff

The [active round](docs/project/current-task.md) on published `main` records
the exact checkpoint and next action. The [repository guide](docs/README.md)
maps the design, tests and evidence.

## Current phase

- **Straight-bar design.** The [26 px top bar](experiments/visual/straight-bar/preview-26px.png),
  centered launcher and independent panels are the current Quickshell design
  track. Use the [MyArch visual references](docs/visual/straight-bar/README.md)
  and the [Qt preview](README.md#run-the-straight-bar-preview).
- **Wireless design review.** The refined Wi-Fi and Bluetooth designs have a
  shorter Wi-Fi overview, inline Bluetooth retry and restored keyboard focus
  when returning from details. Review the [wireless captures](docs/visual/straight-bar/wireless/README.md)
  or try the keyboard flows in the Qt preview. Volume is the proposed next
  independent panel.
- **Island learning material.** The Minflair reference remains pinned to
  `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. The [Island preview](experiments/visual/preview/README.md),
  [visual findings](docs/visual/island-visual-v1-audit.md) and the
  [review gate](docs/visual/island-visual-quality-gate.md) remain available.
  The compact Wallpaper renderer comparison stays deferred.
- **Runtime pilots.** The [pilot run guide](docs/visual/straight-bar/runtime-pilots.md)
  and the [Wayland audit](docs/audits/2026-12-04-straight-bar-wayland-host.md)
  cover the launcher, workspaces, overlays and opt-in service adapters.
  Deployment and the Omarchy workstation remain outside the design round.
  [Scope decision](docs/decisions/0003-straight-bar-design-scope.md).

## Validation and history

Run the [straight-bar suite](docs/project/CHATGPT.md#validation-environments)
with `python -m unittest discover -s tests -p 'test_straight_bar_preview.py' -v`.
The complete suite runs with `python -m unittest discover -s tests -v`.
The [organization audit](docs/audits/repository-organization.md) records
the latest repository-wide review and its verification.

The [previous detailed handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/e1d2bcd42dc60a9391b3835f758511128b898eca/PROJECT_STATE.md)
preserves the full Island defect and capture summary, runtime pilot history
and machine tooling notes. Earlier milestones are in the
[chronological archive](docs/history/stages-01-45.md).
