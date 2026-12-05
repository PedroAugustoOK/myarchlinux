# Active development round

- **Round** `straight-bar-private-output-recovery-probe`
- **Roadmap item** [V32-04 runtime host, layer-shell and multi-output](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex publishes a bounded plan for keyboard-driven status panel access in the experimental host.
- **Comparison base** `6bc9d89c513f7e3e70939b967a3c15662acfe20e`
- **Work branch** `main`
- **Delivery** `46dd94d39838cff48cd5b18db84cb51f265d3a32` on `origin/main`.
- **Authorization** Continued maintenance of the isolated straight-bar experiment.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Turn the key launcher-recovery checks from the
   [private output audit](../audits/2026-12-04-straight-bar-wayland-host.md#launcher-command-across-output-replacement)
   into an opt-in repository probe. Use a headless Labwc parent and nested
   Hyprland, with private runtime, configuration, IPC and disabled D-Bus
   in a namespace. Accept an installed Labwc or a caller-supplied extracted
   Labwc dependency tree.
2. Check reservation and the launcher command before and after removing
   the output hosting the bar while the launcher is open. Assert that
   the new output hosts one bar and the command still works after turnover.
   Detect the duplicate-handler warning and verify reservation cleanup.
3. Run the probe against current source and as a negative control against
   the commit immediately before the launcher fix. Keep this opt-in check
   outside ordinary unit-test discovery. Leave the richer fullscreen, input
   and physical display matrix to its separate audit.

## Last completed round

Standard test discovery for the straight-bar Qt suite was published in
`327c9cf` and reviewed in `6bc9d89`.

## Result

The [repository probe](../../tests/wayland/straight_bar_output_recovery.py)
passed three times and detected the duplicate IPC registration in an archived
copy of the pre-fix revision `21cfcc5`. The probe rejected a non-render device
before compositor startup. The [audit](../audits/2026-12-04-straight-bar-wayland-host.md#repeat-the-output-recovery-check)
records both controls and the environment. The standard unit-test loader
still discovers 24 Python tests.

## Review

Compared the published commit with `6bc9d89`. The probe clears the inherited
environment, mounts its own runtime and configuration storage, and uses
only its private display and IPC sockets. The render device argument is
validated before launch. The repeated control with deliberately invalid
inherited Wayland and Hyprland values passed on the delivery revision.
The pre-fix snapshot failed the stated assertion, and the standard test
loader count remained 24. `git diff --check` passed.
