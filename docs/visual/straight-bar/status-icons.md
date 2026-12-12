# Straight-bar status icons

The bar uses existing opt-in live adapters; it does not start a new poller for
these indicators. Hover for a textual description, or use the accessible
description. Focus and an open panel retain the existing accent treatment.

| Icon | Indicated states | Meaning and limits |
| --- | --- | --- |
| Wi-Fi | Off, disconnected, connected with one to four signal arcs, unavailable/unknown (`?`) | Connected refers to the Wi-Fi adapter, not verified internet access. Signal thresholds are 0–25, 26–50, 51–75 and 76–100 percent. If a connected network's signal is not available, the ordinary Wi-Fi glyph is shown and the description says signal is unknown. |
| Bluetooth | Off, enabled without a connection, connected (dot), unavailable/unknown (`?`) | A connected device in the existing BlueZ model produces the dot; it does not imply a particular profile or battery level. |
| Audio | Unavailable/unknown (`?`), muted or zero, and one to three level bars | Unmuted levels are 1–33, 34–66 and above 66 percent. Zero and muted use the same crossed speaker, with distinct textual descriptions. |
| Notifications | Do Not Disturb, active notifications (dot), unknown (`?`) | The dot counts active, non-transient notifications, not unread notifications. Do Not Disturb and active notifications can coexist. If the native backend is disabled or absent, the active count is unknown. |
| System tray | Empty or has items (dot) | This counts existing StatusNotifier items, not urgent events. |

The Arch menu and clock are navigation controls rather than service-status
indicators. The resource monitor samples only while open; it does not indicate
usage in the bar. IA and Monitors were explicitly excluded from this round.
No icon claims a connection or a reading when the adapter does not supply one.

## Verification and recovery

The Qt fixture suite covers state thresholds, unavailable and disabled cases,
notification and tray dots, focus-independent accessible descriptions, compact
width and unchanged IA and monitor glyphs. Synthetic offscreen captures were
reviewed at normal bar size. The live shell reloaded and responded to IPC; real
hardware transitions, tooltip placement and physical readability remain to be
checked. The native notification backend was disabled in the checked session,
so its activity indicator was not live-tested.

Before deployment the installed `TopBar.qml` and `shell.qml` were byte-compared
with their copies in `~/.local/state/myarchlinux/backups/bar-icons-before-pZIcIitq/`.
For recovery, compare current files and preserve later changes, then restore both
files with administrative access and touch installed `shell.qml` to trigger a
reload. Check the bar, IPC, panel interactions and service states afterwards.
