# Active development round

- **Round** `straight-bar-reversible-omarchy-pilot`
- **Roadmap item** [Isolated Quickshell runtime pilots](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `8035e4959cce1c5d6420dd90e8c731bbc32cb340`
- **Work branch** `main`
- **Delivery** A checked, reversible nested pilot for a local Omarchy terminal, with launch and teardown evidence.
- **Authorization** The owner asked to continue. The published next step is to prepare the isolated Omarchy pilot. The current Codex session is on the notebook through SSH.
- **Next actor and action** Codex prepares and tests the launcher against a private Wayland parent on the notebook.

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
