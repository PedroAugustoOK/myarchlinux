# Active development round

- **Round** `straight-bar-first-wayland-host`
- **Roadmap item** [V32-04 runtime host validation](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** The owner reviews the first host evidence. The next proposed round is read-only workspace data in the isolated host, pending authorization.
- **Comparison base** `4eb54a9bb4ba017a0eebe413e404584356eb4b3e`
- **Work branch** `main`
- **Delivery** The commit that publishes the evaluation.
- **Authorization** Implement and run the prepared single-output prototype in a disposable Wayland session.

> Deixei o documentos gerado pelo codex em MyArch -> Estudos

> Sim.

## Plan and acceptance

Use one disposable Wayland session and one output at scale 1. Evaluate a
project-owned Quickshell `PanelWindow` around the existing straight bar with
synthetic content. Use a private socket, temporary state and a test client.
Compare the exclusive reservation before startup, while the bar is mapped and
after stopping it. Verify top/left/right placement, exactly one 26-unit top
reservation, and keyboard input retained by the test client after clicking the
bar. Record results, process cleanup and the exact next step.

The [audit summary](../audits/2026-12-04-omarchy-top-bar-host.md) records the
reference evidence. This first round leaves fullscreen, output hotplug,
fractional scale and live services for later validation. Production startup
and changes to the active desktop are outside the proposed experiment.


## Result and verification

The [private Hyprland audit](../audits/2026-12-04-straight-bar-wayland-host.md)
records three isolated runs. Each found exactly one top layer surface at scale
1, a top reservation of 0 → 26 → 0, and an unchanged focused application that
received text before and after a real click on the clock. The existing preview
suite reported eight passes with no failures or skips. The original graphical
preview remains available. The runtime and static tooling warnings are in the
audit. Remote main held the explicit authorization at
`a5dda255a1ebaa59f130a0835c881849176237f4` before implementation.
