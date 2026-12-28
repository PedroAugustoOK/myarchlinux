# Workspace indicators

The floating bar shows workspaces 1–5, adding any higher numbered workspaces
that are occupied or active. The selected workspace has a filled background
and a three-logical-pixel underline, even when it has no windows. Other
workspaces with windows have a two-logical-pixel muted underline; adjacent
occupied lines meet. Empty, unselected workspaces have no underline and use
muted numbers. A different workspace marked urgent by Hyprland uses a readable
adaptation of the theme's error color for its number and occupied line. The selected workspace
takes precedence over the urgent color. One highlight and its thicker line
slide to the new workspace over 180 ms while the number and accessibility
state update immediately. Hyprland animates the desktop separately.

The selected workspace comes from the output hosting the bar. Moving
focus to a different output keeps the selection local. A missing workspace
ID during an update keeps the last valid selection. The list updates only
added or removed IDs, so its existing controls and highlight stay in place.

The owner's workspace-line proposal was inspected in Downloads on December 13,
2026 (SHA-256 `63ca5c9a1a2df8ed48cc8bcd1cc131878f2422ef2ebdffc4e1de5854c75a0ad9`).
The project retains the themed selection background alongside the new lines.
The source image remains local because independent redistribution rights have
not been established.

Click a number to switch. Scrolling over the workspace group moves through
the available numbers, stopping at either end. With a workspace number
focused, Left and Right move focus, Home and End jump to the endpoints, and
Enter or Space switches to the focused workspace. The global workspace
shortcuts still use the compositor's bindings.

The [compact strip review](workspace-reflow.png) compares the same
320-pixel fixture before and after a width change. The strip shows complete
cells and reveals the current keyboard focus or active workspace as the
prefix scrolls away. Workspace labels can expand for three-digit numbers.
The right column keeps workspace 15 visible with the date, status icons
and both activity indicators.

Workspace hover previews have been removed at the owner's request. Hovering a
workspace does not show window titles or a preview; click, keyboard and wheel
navigation remain available. The [previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/5d17f99/docs/visual/straight-bar/workspaces.md)
preserves the earlier preview behavior and its evidence.

## Verification and recovery

The frame and workspace review reproduced selection of workspace 1 when
a second output took focus. The updated bar kept its own workspace 2
highlighted. The private frame trace kept the same workspace 2 delegate
and the same selection marker across rapid changes, including additions
and removals above workspace 5. The preview also checks their identity
and verifies that the selected workspace remains reachable after a compact
reflow.

The Qt fixture checks selected-empty, occupied, adjacent, urgent and workspace
10 states, line geometry, all six theme colors, wheel navigation and
click/keyboard activation. Following the adjustment to two pixels, these
workspace and theme cases passed; the wider Qt run had an unrelated Wi-Fi
height failure. Before that adjustment, a private Hyprland test created a real window on one
workspace and selected an empty neighboring workspace; it checked both line
thicknesses and the highlight position. Its updated expectation was not rerun
in this round. A capture of the live bar showed the
selected and occupied lines. Workspace cells use a hover fill, and opening
a separate preview layer is disabled. Urgency propagation from a real application and physical
pointer/keyboard interaction remain for acceptance.

The prior deployed shell is saved at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-lnfz3rps/straight-bar`.
Compare and preserve later changes before recovery. Use the
[snapshot exchange procedure](themes/theme-system.md#validation-and-recovery)
with that backup and `names = ('straight-bar',)`. Trigger the old TopBar.qml
watcher if necessary. Verify the shell, monitor scale, reservation and clipboard
watchers after rollback.
