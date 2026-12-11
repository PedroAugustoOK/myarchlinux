# Workspace indicators

The floating bar shows workspaces 1–5, adding any higher numbered workspaces
that are occupied or active. The current workspace has a filled background.
A dot marks a workspace with windows. Empty numbers are muted. A different
workspace marked urgent by Hyprland uses the theme's error color. The active
workspace takes precedence over the urgent color.

Click a number to switch. Scrolling over the workspace group moves through
the displayed numbers, stopping at either end. Keyboard workspace shortcuts
remain unchanged. On a narrow bar the list can scroll to keep the active
workspace visible.

Hover for 350 ms to see a temporary panel with the workspace number and up to
six window titles, followed by a count of additional windows. Empty workspaces
show an empty message. The panel uses plain text, does not take keyboard or
pointer focus, and disappears when the pointer leaves. Titles are read from
the current Hyprland toplevel model and are not saved by this feature. Titles
can contain private information visible to anyone looking at the screen.

## Verification and recovery

The Qt fixture test covers active, empty, occupied and urgent states, wheel
navigation, hover transitions and existing click/keyboard activation. The
private Hyprland integration checks a preview containing two temporary
windows and verifies it closes. A separate private compositor checks the
preview and other surfaces fit on outputs at scales 1, 1.25, 1.5 and 2.
Urgency propagation from a real application and physical pointer/keyboard
interaction remain for acceptance.

The prior deployed shell is saved at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-t6scjbst/straight-bar`.
Compare and preserve later changes before recovery. Use the
[snapshot exchange procedure](themes/theme-system.md#validation-and-recovery)
with that backup and `names = ('straight-bar',)`. Trigger the old TopBar.qml
watcher if necessary. Verify the shell, monitor scale, reservation and clipboard
watchers after rollback.
