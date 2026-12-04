# Active development round

- **Round** `straight-bar-first-wayland-host`
- **Roadmap item** [V32-04 runtime host validation](../../ROADMAP.md#defect-register)
- **Status** `Prepared`
- **Next actor and action** The owner decides whether to authorize the isolated Wayland prototype. With approval, Codex publishes the authorization before implementation.
- **Comparison base** `4eb54a9bb4ba017a0eebe413e404584356eb4b3e`
- **Work branch** `main`
- **Delivery** Pending runtime authorization.
- **Authorization** The owner supplied the desktop study. Runtime implementation and execution require an explicit decision under the [project scope](../decisions/0002-project-principles-and-scope.md#current-scope-and-explicit-non-goals).

> Deixei o documentos gerado pelo codex em MyArch -> Estudos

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
