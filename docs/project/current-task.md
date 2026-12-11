# Active development round

- **Round** `workspace-bar-improvements`
- **Status** Authorized. Implementation in progress.
- **Comparison base** `d0170e45e96b73af57db2ef1d892e4b1cc6f2e4b`
- **Previous round** [Clipboard integration and pending work](https://github.com/PedroAugustoOK/myarchlinux/blob/d0170e4/docs/project/current-task.md).

> implemente as 6 ideias.

The preceding ideas are clearer active, occupied and empty states; an occupied
dot; 1–5 plus occupied or active higher workspaces; urgency; a hover preview
of application windows; and wheel navigation on the workspace group.

## Plan

Use the current theme and Sharp style, live Hyprland workspace/toplevel data,
and a non-interactive hover surface that does not steal focus. Keep titles
plain text and ephemeral. Wheel navigation should switch neighboring visible
workspace numbers. Preserve workspace bindings and the floating bar. Test
fixtures, focus, hover and scale in Qt and an isolated compositor, then deploy
only reviewed shell files with backup and verify the live compositor. Record
clipboard work left open in the previous round and physical acceptance.
