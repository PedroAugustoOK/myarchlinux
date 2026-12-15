# Shell redesign sequence

The owner chose [IBM Plex Mono](../../decisions/0007-shell-interface-type.md)
after comparing it with Plex Sans. The standalone preview is the working
baseline. Take layout, typography and interaction decisions together on three
representative surfaces before applying them across the shell.

The [launcher](launcher/README.md), [bar and Wi-Fi](bar-and-wifi/README.md),
and [central and session menus](central-menu.md) are the redesigned reference
surfaces. Their shared rules live in the
[design handbook](../../design/README.md). The system controls pass also
covers [Bluetooth](wireless/README.md#bluetooth-refinement),
[volume](volume/README.md), [notifications](notifications/README.md) and
[calendar](calendar/README.md). The larger windows pass covers
[monitors](monitors/README.md), [resources](resources/README.md),
[clipboard](clipboard/README.md), [emoji](emoji/README.md), and the
[appearance pickers](themes/theme-system.md). The
[package windows](installer-menu/README.md#installer-refinement) complete the
pass with separate browsing and review states. The utilities pass covers
[keyboard shortcuts](shortcuts/README.md) and the [agent panel](agent/README.md).
It now includes [capture and recording](capture.md#capture-and-recording-refinement).
[Power](power/README.md#power-panel-refinement) and
[level feedback](osd/README.md#level-feedback-refinement) extend the same
patterns to hardware controls. The [status tray](status-icons.md#status-tray-refinement)
adds keyboard navigation and explicit menu availability. The
[cross-shell review](redesign-review.md) records compact and wide coverage
and the remaining physical checks.

| Pass | Work | Review |
| --- | --- | --- |
| 1. Bar, launcher and Wi-Fi | Refine an always-visible status bar, a search surface and a settings panel. Record the patterns for headers, rows, icons, focus and primary actions in the shared QML components. | Compare the same tasks and data in light and dark, including the compact layout. |
| 2. System controls | Apply the validated patterns to the central and session menus, Bluetooth, volume, notifications and calendar. | Exercise hover, keyboard and pointer, disabled states, progress, errors and confirmations where the workflow uses them. |
| 3. Larger windows | Extend the patterns to monitors, resources, clipboard, the appearance pickers and package windows. Give long content enough room and keep controls that users need repeatedly in a predictable place. | Check long Portuguese labels, lists and search, reading order and keyboard focus at representative widths and output scales. |
| 4. Utilities and feedback | Refine shortcut lookup, agent status, capture, recording and the remaining power and status surfaces. | Verify long key combinations, unavailable controls, focus handoff and feedback with inert fixtures. |

## First pass in practice

- **Bar.** Group workspaces, date and time, and system status. Make their
  states distinguishable at a glance. Verify how the groups fit when labels
  vary in length or the desktop switches to a compact width.
- **Launcher.** Give the search field initial focus. Use one result row pattern
  with distinct keyboard focus and selected state. Verify empty results, long
  application names, Enter to open and Escape to close.
- **Wi-Fi.** Lead with the connection or action that matters now. Put guest
  sign-in and password retry where the decision is made. Keep scan, hidden
  networks, institutional help and profile controls reachable, with IP and
  DNS in details and focus restored on return.

Start with the existing [shared sizes and components](visual-coherence.md).
Refine spacing, font weight and contrast on the three actual screens. Use
modest emphasis for secondary text and the theme accent for interactive states
and the primary action. Keep essential labels readable by rewording, wrapping
or giving them room. Preserve action and navigation coverage while simplifying
the visible controls.

For each pass, capture matching fixture states before and after. Inspect the
normal and compact Qt previews and verify panel placement, margins and output
scales in private Wayland. Review the first pass on the notebook before treating
its visual choices as shared rules. The existing
[visual references](README.md) and [design scope](../../decisions/0003-straight-bar-design-scope.md)
remain the starting point for each surface.
