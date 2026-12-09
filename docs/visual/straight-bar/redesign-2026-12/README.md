# Owner reference redesign — 9 December

The owner supplied `NOVOS.zip` with nine visual references, including both
rounded and sharp versions. The existing square geometry is retained and
the current theme supplies the colors. The untouched archive and extracted
images remain in the notebook's Downloads directory. The originals include
example names and device identifiers, so they are not published in Git.
Archive SHA-256: `6707e3f1dd3679a51fa524634aac076de2657c2b4439653a68d60f88d2bb44c0`.

The following captures use synthetic data in the isolated Qt preview:

| Supplied reference | Design and preview | Scope |
| --- | --- | --- |
| Bluetooth states | [Bluetooth](bluetooth.png) | Live BlueZ panel; known and nearby groups, selected connection, scanning indicator and battery when available. |
| Wi-Fi list and details | [Wi-Fi](wifi.png) | Live NetworkManager panel; selected connection, compact networks and detail view. |
| Volume states | [Volume](volume.png) | Live PipeWire controls; output and microphone sliders, device selectors and expandable applications. |
| Notification center | [Notifications](notifications.png) | Existing notification panel and quiet state. Native notification integration is opt-in and disabled in the notebook's current session. |
| Smart notification states | [Banner](banner.png) | The live banner shows a progress bar when the sender supplies a numeric `value` hint. The server still displays one banner at a time; grouping and music-specific state are not implemented. |
| Minimal system monitor | [Resources](resources.png) | Read-only fixture preview; metrics and processes are not live system data. |
| Central theme selector | [Themes](themes.png) | Three-column palette previews and search. Current six dark palettes remain functional; light/automatic variants in the reference are not implemented. |
| Session and energy | [Session](session.png), [energy](energy.png) | Fixture previews; actions and battery controls are simulated, not system operations. |
| Detailed package installer | [Package installer](aur.png) | Fixture preview for official, AUR and Flatpak catalogs; installation is simulated. |

The reference dimensions, sample text and sample colors are illustrative.
Existing keyboard controls and real service boundaries remain in place.
The live notebook runtime was updated with atomic file replacements and
the Quickshell IPC and theme layer were verified. A rollback copy of the
previous runtime was placed under `/tmp/myarch-redesign-backup.LnNDXF` for
the current boot. Restore matching files from a reviewed Git revision if the
temporary backup no longer exists.

The straight-bar automated suite passed with 17 Python tests and 47 Qt cases
in isolated offscreen rendering. An independent nested Hyprland session
verified shell startup, theme application, wallpaper restoration and the
existing recording controls. Synthetic captures were reviewed; physical-seat
visual acceptance remains open.
