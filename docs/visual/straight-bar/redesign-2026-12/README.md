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
| Wi-Fi list and details | [Wi-Fi](wifi.png), [details](wifi-details.png) | Live NetworkManager panel; selected connection, compact networks and detail view. The fixture's extra diagnostic samples are available with Ctrl+D in the details view. |
| Volume states | [Volume](volume.png), [expanded](volume-expanded.png) | Live PipeWire controls; output and microphone sliders, device selectors and expandable applications. |
| Notification center | [Notifications](notifications.png), [quiet](notifications-quiet.png) | Existing notification panel and quiet state. Native notification integration is opt-in and disabled in the notebook's current session. |
| Smart notification states | [Banner](banner.png) | The live banner shows a progress bar when the sender supplies a numeric `value` hint. The server still displays one banner at a time; grouping and music-specific state are not implemented. |
| Minimal system monitor | [Resources](../resources/README.md) | Read-only live metrics when opened; the standalone preview uses fixtures and unavailable metrics remain explicit. |
| Central menu | [Central menu](../central-menu.md) | Sharp menu and keyboard navigation; unimplemented package and system actions are marked unavailable. |
| Central theme selector | [Themes](themes.png) | Three-column palette previews and search, immediate selection and a shrinking filtered view. Current six dark palettes remain functional; the dim light/automatic indicators are informational because those variants are not implemented. |
| Session and energy | [Session](session.png), [energy](energy.png) | Fixture previews; actions and battery controls are simulated, not system operations. |
| Detailed package installer | [Package installer](aur.png), [marked packages](aur-marked.png) | Fixture preview for official, AUR and Flatpak catalogs; installation is simulated. |

The implementation uses the sharp variant and the active theme's colors.
It preserves real data, available actions and small-screen scrolling, so it
does not claim pixel-for-pixel identity with static mockups. In particular,
the live notification service does not currently group or stack banners;
sample notification grouping is confined to the fixture preview.
Existing keyboard controls and real service boundaries remain in place.
The live notebook runtime was updated with atomic file replacements;
Quickshell IPC and the theme, Wi-Fi, Bluetooth and volume layers were
verified. A rollback copy of the previous runtime is under
`/tmp/myarch-exact-backup.oDJdir` for the current boot. Restore matching
files from a reviewed Git revision if that temporary backup no longer exists.

The straight-bar suite passed with 17 Python tests and 47 Qt cases in
isolated offscreen rendering. An independent nested Hyprland session verified
shell startup, theme application, wallpaper restoration and existing
recording controls. The broader 37-test repository suite reported three
failures, two errors and three skips: three capture tests lack ImageMagick,
an Island preview expects Noto Sans, and an Island compact notification
focus test failed. Those checks are outside the straight-bar changes and
were not resolved in this round. Synthetic captures were reviewed;
physical-seat visual acceptance remains open.
