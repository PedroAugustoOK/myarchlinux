# Active development round

- **Round** `straight-bar-live-workspace-state`
- **Roadmap item** [V32-04 runtime host validation](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex connects and verifies workspace state in the isolated host.
- **Comparison base** `57311d05d1c5386027e9c88ded701634ebdf1774`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue the proposed round with read-only Hyprland workspace state in the disposable single-output host. [Previous host evidence](../audits/2026-12-04-straight-bar-wayland-host.md).

> Vamos continuar

## Plan and acceptance

- Bind the experimental bar to the private Hyprland session's active and occupied numeric workspaces. Keep the standalone Qt preview synthetic and the host read-only.
- In an isolated session, verify initial state, active empty and inactive occupied workspaces above 5, individual window movement and closure, and the first five numbers. Check that bar geometry and input behavior still pass.
- Publish the observed results and scope limits. Preserve earlier captures and the functional desktop.
