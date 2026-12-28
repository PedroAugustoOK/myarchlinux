# Shell patterns

These patterns grew out of the launcher, bar and Wi-Fi. Apply them according
to the task each surface supports. The [design scope](../decisions/0003-straight-bar-design-scope.md)
defines the phase and the [typography decision](../decisions/0007-shell-interface-type.md)
records the accepted family.

| Area | Pattern |
| --- | --- |
| Purpose and order | Lead with the control or state the user needs first. Search identifies the launcher. The Wi-Fi header holds the radio control, and the connection leads its list. Add headings only where they improve orientation. |
| Typography | Use IBM Plex Mono for redesigned shell text, with the approved Sans fallback. Start with 14 logical px for actions and results, 12 for supporting text, and 17 for headings. Use weight to distinguish the primary line. Preserve application artwork and interface glyphs as separate roles. Use tabular figures for the clock. |
| Frame and alignment | Use the shared themed frame, 16 px panel inset and 12 px compact inset where space requires it. Follow the selected Sharp or Rounded geometry through the shared controls. Start with an 8 px inline gap. Align search and results on the same text rail. Keep frequent controls in stable positions when the body changes or scrolls. |
| Clock and status alignment | Put status icons and activity indicators in the bar's 27 px slots, or 14 px slots in compact mode. Center each symbol in its slot. Use the shared gap on both sides of the clock and between activity slots, 8 px regular and 4 px compact. Keep the clock centered whenever it fits. Check the rendered edges as well as item bounds. |
| Rows and inputs | Use 44 px for a reference search input or a two-line row, and 40 px in the compact layout. Keep the primary control reachable at short heights. Wrap or reword long visible labels when it improves identification, and retain the full accessible name. Secondary captions should help the user distinguish items or decide what to do. |
| Focus, selection and hover | Use a neutral 2 px outline for the keyboard cursor. An applied choice gets the theme's selection fill and a check or existing state marker. A command in focus only needs the outline. Hover uses a quiet fill and leaves applied choices visible. Show both cues when the applied row also has focus. Evaluate text and glyphs against the surfaces on which they actually render. |
| Feedback | Use readable text for empty, loading, busy and error states. Keep entered data and restore focus when recovery is possible. Put the action by the state it resolves, as with guest sign-in. Pair the semantic warning or error role with a message or symbol. Keep a primary button label legible on its active, hovered and pressed surfaces. |
| Keyboard and data | Give every visible action a keyboard path, predictable initial focus, and a way back. Preserve selection by stable ID and restore focus after returning from details. Render catalog and network labels as plain text. |

The shared measurements live in [ShellStyle.qml](../../experiments/visual/straight-bar/appearance/ShellStyle.qml).
The [rounded control preview](../visual/straight-bar/visual-coherence.md#rounded-control-preview)
uses 12 px for panel frames, 8 px for the bar and up to 6 px on controls.
Leave room for nested rounded outlines. For example, inset dropdown rows
inside the frame instead of relying on rectangular clipping to follow the
corner curve. Keep the focus stroke visible in light and dark palettes.
Use a transparent layer background for the floating bar so the wallpaper
shows through its rounded corners. Round both the track and thumb of radio
switches, and inset bar selection marks within their rounded fills.
Measure the straight edges in output pixels at fractional scale. The
compositor can round the two ends of a layer separately. The bar fills
its outer outline and insets the background by a pixel-aligned stroke,
accounting for a clipped edge in the inset. The logical bar geometry
and panel alignment stay constant across scales.

Size each surface in the logical work area of its output. The work area
excludes reserved edges and includes an 8 px gap. Position menus anchored
to controls within that area, and center independent panels there. Give
large content surfaces a preferred size and let their scrollable bodies
reflow when that size exceeds the available space. Keep headers and
primary actions reachable on short outputs.
The [selected-row contrast review](../visual/straight-bar/contrast-review.md)
uses foreground for small text on selection fills. The menu focus outline
also uses foreground while state markers may retain the accent.
The [launcher](../visual/straight-bar/launcher/README.md) and
[bar and Wi-Fi](../visual/straight-bar/bar-and-wifi/README.md) show how the
same selection and focus rules fit different surfaces.

In command menus, mark unavailable actions with a reason or availability
label and skip them in keyboard navigation. For actions that end a session,
name the action on the confirmation button, focus Cancel first, and restore
focus to the action when the user backs out. See the
[central and session menu reference](../visual/straight-bar/central-menu.md).

For live strips such as workspaces, bind selection to the relevant output
and apply membership changes by stable ID. Verify that an unchanged item
keeps its delegate and that a refresh cannot move its keyboard cursor or
selection marker back to the first entry.

## Review a surface

Exercise pointer and keyboard entry, activate each existing action through
its usual entry point, and verify focus after dismissal, errors and returns.
Include empty data, long Portuguese labels, equal display names and
unavailable actions where the surface encounters them. Review matched fixture
states in light and dark, normal and compact layouts. For a change to the bar
or panel geometry, run the private Wayland scale and rotation checks. Record
the fixtures, measurements, rendered evidence and open physical checks in the
active round. See the [validation environments](../project/CHATGPT.md#validation-environments).
