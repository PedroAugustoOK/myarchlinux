# Active development round

- **Round** `straight-bar-live-workspace-state`
- **Roadmap item** [V32-04 runtime host validation](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** The owner reviews the workspace evidence. The next proposed round is live local date and time in the isolated host, including both clock formats.
- **Comparison base** `57311d05d1c5386027e9c88ded701634ebdf1774`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue the proposed round with read-only Hyprland workspace state in the disposable single-output host. [Previous host evidence](../audits/2026-12-04-straight-bar-wayland-host.md).

> Vamos continuar

## Plan and acceptance

- Bind the experimental bar to the private Hyprland session's active and occupied numeric workspaces. Keep the standalone Qt preview synthetic and the host read-only.
- In an isolated session, verify initial state, active empty and inactive occupied workspaces above 5, individual window movement and closure, and the first five numbers. Check that bar geometry and input behavior still pass.
- Publish the observed results and scope limits. Preserve earlier captures and the functional desktop.


## Result and verification

The [workspace audit](../audits/2026-12-04-straight-bar-wayland-host.md#read-only-workspace-state)
records three isolated sessions with real workspace updates. The bar kept the
first five numbers visible and matched Hyprland's active and occupied states
when switching workspaces, moving the only window and closing it. The 26-unit
reservation and focus checks passed again, as did all eight offscreen preview
checks. `git diff --check` passed. Remote main held the plan at
`d70eb3852b122a038aab3f39a8d5a7f7fdc2d282` before implementation.
