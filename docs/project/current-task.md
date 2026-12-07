# Active development round

- **Round** `straight-bar-arch-menu-launcher-pilot`
- **Roadmap item** [Isolated Quickshell runtime pilots](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `b8235f030c55733ff9ce44fce7bfab05559cb630`
- **Work branch** `main`
- **Delivery** Arch menu and launcher handoff in the experimental Quickshell host, with isolated runtime evidence.
- **Authorization** The owner accepted the proposed first integration milestone. This authorizes the menu and launcher pilot in private Hyprland, using a disposable desktop-entry catalog.
- **Next actor and action** Codex connects the host to the existing Arch menu and verifies the focus handoff.

> Vamos fazer isso

## Plan

- Mount the centered Arch menu in the experimental Quickshell host. Open it
  from the Arch mark or host IPC. Offer routes backed by that host.
- Reuse the launcher surface and its existing disposable desktop-entry
  profile. Verify the menu-to-search handoff, safe sample activation,
  submenu Escape and restoration to the previously focused client.
- Verify the standalone preview and the existing host output recovery.
  Record how to reproduce the test. Keep the pilot in a private compositor.
