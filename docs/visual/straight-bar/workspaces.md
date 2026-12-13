# Workspace indicators

The floating bar shows workspaces 1–5, adding any higher numbered workspaces
that are occupied or active. The current workspace has a filled background.
A dot marks a workspace with windows. Empty numbers are muted. A different
workspace marked urgent by Hyprland uses the theme's error color. The active
workspace takes precedence over the urgent color. One highlight slides to the
new workspace over 180 ms while the number and accessibility state update
immediately. Hyprland animates the desktop separately.

Click a number to switch. Scrolling over the workspace group moves through
the displayed numbers, stopping at either end. Keyboard workspace shortcuts
remain unchanged. On a narrow bar the list can scroll to keep the active
workspace visible.

Workspace hover previews have been removed at the owner's request. Hovering a
workspace does not show window titles or a preview; click, keyboard and wheel
navigation remain available. The [previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/5d17f99/docs/visual/straight-bar/workspaces.md)
preserves the earlier preview behavior and its evidence.

## Verification and recovery

The Qt fixture test covers active, empty, occupied and urgent states, wheel
navigation and click/keyboard activation. Current workspace cells have no hover
handler or preview layer; obsolete private compositor preview hooks were removed.
Urgency propagation from a real application and physical pointer/keyboard
interaction remain for acceptance.

The prior deployed shell is saved at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-t6scjbst/straight-bar`.
Compare and preserve later changes before recovery. Use the
[snapshot exchange procedure](themes/theme-system.md#validation-and-recovery)
with that backup and `names = ('straight-bar',)`. Trigger the old TopBar.qml
watcher if necessary. Verify the shell, monitor scale, reservation and clipboard
watchers after rollback.
