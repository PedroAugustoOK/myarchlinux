# Straight-bar status icons

The bar uses existing opt-in live adapters; it does not start a new poller for
these indicators. Hover for a textual description, or use the accessible
description. Focus and an open panel retain the existing accent treatment.

| Icon | Indicated states | Meaning and limits |
| --- | --- | --- |
| Wi-Fi | Off, disconnected, connected with a dot and up to three rounded signal arcs, unavailable/unknown (`?`) | Connected refers to the Wi-Fi adapter, not verified internet access. Signal thresholds are 0–25, 26–50, 51–75 and 76–100 percent. If a connected network's signal is not available, the complete icon is shown and the description says signal is unknown. All states share rounded geometry; disabled has a diagonal stroke, disconnected and unavailable have their respective markers. |
| Bluetooth | Off, enabled without a connection, connected (dot), unavailable/unknown (`?`) | A connected device in the existing BlueZ model produces the dot; it does not imply a particular profile or battery level. |
| Audio | Unavailable/unknown (`?`), muted or zero, and one to three level bars | Unmuted levels are 1–33, 34–66 and above 66 percent. Zero and muted use the same crossed speaker, with distinct textual descriptions. |
| Notifications | Do Not Disturb, active notifications (dot), unknown (`?`) | The dot counts active, non-transient notifications, not unread notifications. Do Not Disturb and active notifications can coexist. If the native backend is disabled or absent, the active count is unknown. |
| System tray | Empty or has items (dot) | This counts existing StatusNotifier items, not urgent events. |

The Arch menu and clock are navigation controls rather than service-status
indicators. The resource monitor samples only while open; it does not indicate
usage in the bar. IA and Monitors were explicitly excluded from this round.
No icon claims a connection or a reading when the adapter does not supply one.

## Status tray refinement

The [tray naming and menu round](../../project/current-task.md) uses the
item's readable title, an exact unambiguous desktop-catalog match, or a
cleaned identifier, in that order. Both the inline tooltip and drawer use the
same choice. Application menus are rendered in a MyArch-themed surface with
the app's actions, separators, disabled entries, checkboxes, radio buttons and
nested menus. The visible entry API does not expose shortcut labels. The
installed result and recovery are recorded in the active round.

The inline tray motion pass uses a short width transition, a rotating arrow
and subtle hover, press and open-menu feedback derived from bar foreground
colors. The application icon remains unchanged. The selection mark follows
the item whose menu is open. The [active round](../../project/current-task.md)
records verification and installation status.

### Inline tray design candidate

The [native integration round](../../project/current-task.md#current-task--install-inline-system-tray)
connects this behavior to the actual StatusNotifier inventory and application
menus. The reviewed runtime is installed; the owner confirmed hover and both
mouse buttons with a real application. Clicking the arrow opens the existing drawer, which
provides keyboard access because the live bar does not claim keyboard focus.

The owner selected an inline tray that expands from the bar arrow on hover.
The standalone candidate is available from the repository root:

```sh
/usr/lib/qt6/bin/qml experiments/visual/straight-bar/inline-tray-preview.qml
```

It uses simulated applications and menu contents. The arrow stays in place
as icons expand to its left. Hovering the arrow or icons keeps the area open;
an open menu also retains it. Left activation requests the app's primary
action, while right-click toggles its menu: the same item closes an open or
still-loading menu, and a different item switches to its menu. A menu-only
item opens its menu on left activation. Unavailable app actions are not invented by the shell.
Keyboard focus expands the tray; Left and Right select items, Enter or Space
activate, Shift+F10 or Menu requests a context menu, and Escape collapses it.
The list scrolls when its width is constrained. Names are provided as tooltips
and accessible labels. The preview can switch through all six curated themes.

The standalone preview uses simulated data. Native application activation and
menu anchoring were exercised with a private StatusNotifier fixture. Additional
applications, physical visual review and compositor focus remain separate
acceptance work. Only applications that register tray items can appear.
[Offscreen dark-theme capture](inline-tray-preview.png)

### Existing drawer

Open the tray from the bar. Up and Down move through available items.
Home and End jump to the first or last available item. Enter or Space
opens an application or its menu when the item offers only a menu. Right-click,
Shift+F10 and the Menu key open the current item's context menu where
available. The drawer retains the selected item when rows move and
recovers by unique ID when the inventory replaces its values. Activation
uses that identity, and the context menu checks the row anchor after
layout. Duplicate display names can refer to different items.

The standalone tray opens empty. **Exemplo** supplies three inert items for
trying activation, context-menu feedback and unavailable rows. The empty
preview focuses **Exemplo**, which can be opened with Enter. When a live
item arrives, Tab moves from the example control to the list. The experimental
host uses the existing StatusNotifier inventory and anchors an application's
menu to its row. [Empty and populated drawer captures](tray-refinement.png)

## Right-click actions

Left-click opens the panel. Right-click on **Wi-Fi** or **Bluetooth** toggles
that radio through the existing NetworkManager or BlueZ adapter. The action
is available while the adapter is writable and idle.

Right-click on **Volume** toggles mute across the currently available
PipeWire playback outputs, including audio routed away from the default
output. Restoring a group mute clears the mutes applied by that action.
The audio control keeps its existing output levels and microphone state.
The level indicator confirms when system playback is muted or restored.
[PipeWire node controls](https://quickshell.org/docs/v0.3.0/types/Quickshell.Services.Pipewire/PwNodeAudio/)

## Wi-Fi icon refresh

The bar uses one compact rounded Wi-Fi drawing for connected, disconnected,
disabled and unknown states. Inactive signal arcs are dimmed; the disabled
state also uses a diagonal stroke. Connection state and signal thresholds still
come from the existing adapter, with no new polling or icon asset dependency.
The status icon retains the bar's foreground and panel focus colors.

The original installed `TopBar.qml` was saved to
`~/.local/state/myarchlinux/backups/wifi-bar-icon-fo7bCUEO/TopBar.qml`. To
restore it, compare it with the current file first, then install the snapshot
under `/usr/local/share/myarchlinux/experiments/visual/straight-bar/` and touch
`shell.qml` to request a reload. Preserve any subsequent changes.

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

## Hover hints

The tray, Wi-Fi, Bluetooth and audio hints use the active MyArch theme's frame,
accent border and typography. The notification center has no hover hint; its
icon, accessible description and click action remain available. After 600 ms over an icon,
the hint appears below the bar and is clamped to the current output width. It
uses a non-interactive layer with no keyboard focus and hides when the pointer
leaves or a bar panel opens. Status text updates while the pointer remains over
an icon. Wi-Fi shows only the connected network name when available; volume
shows only the current output percentage, including when muted. If the name or
reading is unavailable, the hint falls back to the appropriate status message.
Other hints and the richer accessible descriptions are unchanged. The network
name is displayed as plain text and is not stored by this feature. Hint width is
rounded upward before layer-shell allocation, with a small margin for fractional
font advances. Long text wraps without a line-count limit; the available screen
height still bounds the surface.

The offscreen preview checks the delay, transitions, text updates, focus,
clamping and panel-open behavior. When the output constrains the hint height,
the first line stays at the top inset. A virtual pointer in a private Labwc
session at scale 1.5 opened the Wi-Fi hint, dismissed it by opening the panel,
then showed and dismissed the volume hint. The connected network name used
the bar's Mono family and stayed within the output. Physical readability
remains for owner review. [Synthetic native capture](status-hint-wayland.png)

Before installation, the prior `TopBar.qml` and `shell.qml` were byte-compared
with the copies at
`~/.local/state/myarchlinux/backups/status-tooltip-before-lfJSbwhW/`.
For recovery, compare the current files and preserve any later edits, restore
those two files with administrative access, and touch the installed `shell.qml`
to reload. The added `StatusTooltip.qml` is unused by the restored versions and
can be retained; verify the bar and IPC afterward.

## Activity confirmations

To the left of the centered clock, a coffee icon indicates MyArch's
stay-awake setting, a muted bell indicates **Não perturbe**, and a dot
indicates an active MyArch screen recording. They use neutral white when
it contrasts with the bar and the bar's text color on a light background.
The bell follows the notification service's quiet state, and hovering it
shows the active status. The recording dot follows the recording controller.
All three share the Resource Monitor's slot width and vertical center.
The gap is the same on both sides of the clock and between activity slots.
Hidden indicators release their space to workspaces.
[Shell alignment rules](../../design/shell.md)

The date, workspace labels, active indicator and Arch mark use readable colors
against the actual bar and selected-workspace backgrounds. Their original
theme colors are retained where they already have sufficient contrast; other
colors move toward the theme's bar text color. The six bundled variants are
checked at the rendered color level, including the selected workspace.
