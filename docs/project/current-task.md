# Active development round

- **Round** `straight-bar-reversible-omarchy-pilot`
- **Roadmap item** [Isolated Quickshell runtime pilots](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `8035e4959cce1c5d6420dd90e8c731bbc32cb340`
- **Work branch** `main`
- **Delivery** The commit publishing this entry includes the [nested pilot runner and local commands](../visual/straight-bar/runtime-pilots.md#run-the-nested-pilot-on-omarchy).
- **Authorization** The owner asked to continue. The published next step is to prepare the isolated Omarchy pilot. The current Codex session is on the notebook through SSH.
- **Next actor and action** The owner runs the preflight and opens the pilot from a local Omarchy terminal. Codex can diagnose local prerequisite output or review differences seen on that desktop.

> Vamos continuar.

## Plan

- Provide a local preflight and an isolated runner that opens Hyprland as a
  window on a parent Wayland desktop. Use a private configuration, sockets,
  process namespace and disposable launcher catalog.
- Verify the same runner against a private Wayland parent. Test application
  launch and cleanup, plus its diagnostic on an SSH session without a
  local Wayland socket.
- Document commands for the user's Omarchy terminal. Publish the tested
  runner and identify any workstation-specific checks still pending.

## Result and verification

- The runner uses a private nested Hyprland window, a disposable launcher
  catalog, and per-run home and sockets. A failed preflight produces a
  local-terminal diagnostic on the notebook's SSH connection.
- The same runner passed preflight, startup, Arch menu pointer selection,
  keyboard search and demo activation under a private headless Labwc
  parent. Verified typing in the Qt demo.
- Closing the parent window and interrupting the launch terminal were
  checked separately. The private parent display survived and returned
  to its original image. The pilot processes exited.
- The fixture passed `qmllint`. The straight-bar suite passed five Python
  tests and 40 nested Qt checks. The Omarchy desktop itself has not yet run
  the preflight.
