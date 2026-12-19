# MyArch design

MyArch uses a quiet shell with IBM Plex Mono, Sharp and Rounded styles, and
controls that work by keyboard and pointer. Keep the primary task visible,
give supporting information a quieter role, and show additional controls
where their context makes them useful.

| Start here | Use it for |
| --- | --- |
| [Feature implementation](../project/implementation-guide.md) | Behavior, both corner styles, hardware and service states, and validation for new or revised features. |
| [Shell patterns](shell.md) | Typography, alignment, focus, selection, feedback, density and review. |
| [Theme authoring](themes.md) | Theme directory format, palette roles, adapter boundaries and candidate review. |
| [Launcher](../visual/straight-bar/launcher/README.md) | The search and list reference, including compact text and failure states. |
| [Bar and wireless](../visual/straight-bar/bar-and-wifi/README.md) | Status, focus, a settings list and a captive-portal action. |
| [Central and session menus](../visual/straight-bar/central-menu.md) | Stable navigation, unavailable commands and confirmation with cancel focused first. |
| [Bluetooth](../visual/straight-bar/wireless/README.md#bluetooth-refinement) and [volume](../visual/straight-bar/volume/README.md) | Connected and muted states, device choice, pairing and compact media controls. |
| [Notifications](../visual/straight-bar/notifications/README.md) and [calendar](../visual/straight-bar/calendar/README.md) | Stable focus during incoming updates, distinct date states and controls outside the scrolling body. |
| [Monitors](../visual/straight-bar/monitors/README.md) and [resources](../visual/straight-bar/resources/README.md) | Draft settings, output identity, searchable tables and split views for narrow windows. |
| [Clipboard](../visual/straight-bar/clipboard/README.md) and [emoji](../visual/straight-bar/emoji/README.md) | Search-first pickers, fixed actions, stable history selection and bulk confirmation. |
| [Appearance pickers](../visual/straight-bar/themes/theme-system.md) | Applied and browsed items, compact galleries and preparation feedback. |
| [Package installer](../visual/straight-bar/installer-menu/README.md#installer-refinement) | Source identity, marked targets, transaction review and blocked confirmation. |
| [Keyboard shortcuts](../visual/straight-bar/shortcuts/README.md) and [agent panel](../visual/straight-bar/agent/README.md) | Long shortcut combinations, read-only inventories and compact connection states. |
| [Capture and recording](../visual/straight-bar/capture.md#capture-and-recording-refinement) | Capture destinations, audio choices and controller feedback with inert fixtures. |
| [Power](../visual/straight-bar/power/README.md#power-panel-refinement) and [level feedback](../visual/straight-bar/osd/README.md#level-feedback-refinement) | Pinned device readings, labeled profiles and readable transient feedback. |
| [Status tray](../visual/straight-bar/status-icons.md#status-tray-refinement) | Lists with activation, context menus and unavailable items. |
| [Cross-shell review](../visual/straight-bar/redesign-review.md#december-handoff-review) | Repeatable 552-check matrix across both geometries, six curated variants and physical acceptance checks. |
| [Workspace strip](../visual/straight-bar/workspaces.md) | Responsive strip bounds, focused and active workspaces, and keyboard movement. |
| [Theme-authoring skill](../../.agents/skills/create-myarch-theme/SKILL.md) | The repository workflow for an agent asked to create or refine a theme. |

Read the [active round](../project/current-task.md) for the next surface and
the [redesign sequence](../visual/straight-bar/redesign-sequence.md) for the
remaining work. For a new surface, inventory its existing actions and states,
then compare those flows against the patterns below the bar and at compact
widths. Keep shared rules here and leave surface-specific findings with their
captures under [visual references](../visual/straight-bar/README.md). Review
repeated patterns before moving additional layout or behavior into shared QML.
