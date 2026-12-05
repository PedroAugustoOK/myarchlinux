# Active development round

- **Round** `straight-bar-host-run-guide`
- **Roadmap item** [V32-04 runtime host](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex runs a private control for the Volume panel when PipeWire is requested and its Quickshell adapter cannot load.
- **Comparison base** `058fe683cbea789a38c5e2a08a8105aa5d33241d`
- **Work branch** `main`
- **Delivery** `37de7c32a4e6363e5d101cbda7f9deed6709080f`
- **Authorization** Continue the experimental straight-bar work and document its existing launch, control and recovery commands.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Document running and stopping the experimental Hyprland bar by config
   path. Include launcher and status panel commands and identify which data
   and actions the reader will see by default.
2. List each existing opt-in adapter with its scope and evidence. Link to
   the paired Dashboard visual review from the project entry point.
3. Exercise the documented commands with Quickshell 0.3.2 in the private
   nested compositor and check the reservation and overlay lifecycle.
   Verify local links and record results.

## Last completed round

The compact synthetic notification groups gained keyboard expansion in
`52e9f05`. The standard regression and review were published in `058fe68`.

## Result

The [README](../../README.md#try-the-experimental-bar-in-hyprland) covers
launch, config-path IPC, Escape, shutdown and six opt-in settings.
The [command probe](../audits/2026-12-04-straight-bar-wayland-host.md#run-guide-command-validation)
passed in two isolated sessions, including reservation cleanup and an
explicit NetworkManager relaunch. All 18 local README links and the six
settings were checked against their destinations and QML declarations.

## Review

The published delivery matched remote `main`. The guide describes the
26-unit reservation, the workspace action and distinct fixture and opt-in
behaviors. The links resolve to the stated evidence, including the paired
Dashboard capture. `git diff --check` passed against the comparison base.
The preceding full regression is recorded in `058fe68`. This documentation
round used focused command probes.
