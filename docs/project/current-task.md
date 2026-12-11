# Active development round

- **Round** `taller-floating-bar`
- **Status** Completed. The owner reviews the height on the physical screen.
- **Comparison base** `156d2f9604b7258d53a463ac6d8457b76de7c82c`
- **Previous round** [Shared sharp frames](https://github.com/PedroAugustoOK/myarchlinux/blob/156d2f9/docs/project/current-task.md).

> Agora vamos deixar a bar um pouco mais "gorda" para que o conteúdo não fique tão "espremido" com o novo design.

## Plan

Increase the floating bar from 26 to 34 logical pixels for additional vertical
breathing room, retaining existing typography and 10-pixel spacing. Confirm
reservation, tiled gaps, popups and scaling in private Wayland and Qt tests,
then install the reviewed file with rollback and verify the active session.
Physical appearance remains subject to owner review.

## Delivery and verification

The bar height changed from 26 to 34 logical pixels. Typography, Sharp frame
and 10-pixel margins remain. The bar reserves 44 pixels including its top
margin, leaving the existing 10-pixel gap to tiled windows. The choice of
34 pixels is an initial modest increase, subject to owner visual review.

The private Hyprland test confirmed the actual bar and window geometry,
62 shortcuts, overrides and theme synchronization. Scale checks passed at
1, 1.25, 1.5 and 2 with 15 panels and launcher, as did output replacement.
The offscreen Qt suite passed 54 cases. The live session reports one bar at
(10, 10), 1900 by 34, reservation 44, scale 1, 62 bindings and no Hyprland
configuration errors. Physical readability and appearance remain unverified.

The installed shell snapshot was preserved at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-ng5pxj1e/straight-bar`.
Touching its old shell.qml alone did not trigger the running watcher after the
snapshot exchange. Touching the old TopBar.qml triggered reload and the new
geometry was verified. To reverse, compare current files and preserve later
changes, then use the [snapshot exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with that backup and `names = ('straight-bar',)`. Trigger the watched file
if necessary and verify reservation, scale and bar after recovery.
