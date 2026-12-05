# Active development round

- **Round** `straight-bar-launcher-ipc-lifetime`
- **Roadmap item** [V32-04 runtime host, layer-shell and multi-output](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex moves the launcher IPC command to configuration lifetime and verifies output turnover.
- **Comparison base** `21cfcc591e2300077a2c1723379c0149da329564`
- **Work branch** `main`
- **Delivery** Pending implementation.
- **Authorization** Owner-authorized continuation inside the experimental host and private validation setup.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Preserve `launcher toggle` in both Quickshell entry points. Keep the
   window's open and close behavior with its surface. Register one command
   per configuration and have the straight-bar command forward to the current
   output delegate when present.
2. Repeat the [two-output and fullscreen validation](../audits/2026-12-04-straight-bar-wayland-host.md#two-virtual-outputs-and-fullscreen),
   including loss of the bar's output while the launcher is open, and
   confirm that the duplicate registration warning disappears. Verify
   keyboard focus, reservation cleanup and the command on the successor
   output. Verify launcher-only IPC and application activation in a private
   compositor with a disposable XDG catalog.
3. Keep the bar on the first reported output. Production output policy
   and physical display tests are outside this round.

## Last completed round

The two-output private validation and the identified IPC lifetime issue
were recorded and reviewed in `21cfcc5`. The source comparison point for
the probe was `50808d3`.
