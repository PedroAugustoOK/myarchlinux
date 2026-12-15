# Launcher redesign

[Light opening and dark search](redesign.png) · [Compact title, empty search and launch failure](compact-states.png)

Open the launcher with `F2` in the standalone preview. The Arch menu and
launcher IPC open the same panel in the Quickshell pilot. The search starts
empty with focus ready for typing. The initial sheet is centered below the
bar when space allows. Filtering changes the results viewport while keeping
the search field in place. The sheet fits the available viewport and displays
up to ten rows with scrolling for more.

Search ignores accents and case. Exact titles are ranked first, then title
prefixes, other title matches and matches that use a desktop ID, generic name,
description or keyword. Entries tied within a priority keep catalog order.
Arrow keys move the selection and Enter opens the selected application.
Pointer hover previews a row without changing the keyboard selection. A
catalog update keeps the selected application by ID where possible. An edit
to the query selects the first matching result. The clear button returns
focus to the search. Escape and clicks outside dismiss the sheet.

Rows use the application's icon when available, with a shared generic
fallback for missing icons. A distinct generic name supplies a second line.
When two entries share both labels, the desktop ID distinguishes them. A
long title can take both lines in a compact row, while the accessible label
keeps the full title. The example rows in the preview use synthetic app data
and category symbols. The private Quickshell test activates an entry in a
throwaway XDG catalog through the existing Gio helper.

The panel distinguishes loading, an empty catalog, a search with no results,
launch progress, and launch or catalog errors. A catalog error offers a retry.
An activation request blocks duplicate launches while in progress. A failure
returns focus to the search with the query and selection available. A launch
that finishes after dismissal cannot close a newly opened launcher.

## Rules established for other shell surfaces

The launcher is the first implementation of the shared rules. Use them when
reviewing the [next surfaces](../redesign-sequence.md).

| Area | Rule |
| --- | --- |
| Purpose and order | Lead with the control that starts the task. In the launcher the search field also identifies the window. Add a title when it improves orientation. Put contextual feedback and short keyboard help below the content. |
| Typography | Use IBM Plex Mono for shell text with the approved Sans fallback. Start with 14 logical px for actions and result names, 12 for supporting text and 17 for headings when needed. Use weight as well as size to distinguish the primary line. Keep application artwork and interface glyphs in their own roles. |
| Layout | Use the existing square themed frame, 16 px panel inset and 12 px compact inset, with 8 px between adjacent sections. Align the text of search and list rows on the same rail. Keep the active input anchored as content changes. |
| Input and rows | Use 44 px for the reference search and two-line result rows, and 40 px in the compact layout. Preserve enough room for a full primary control at small heights. Give long labels a second line when it improves identification. Keep secondary information conditional. |
| Focus, selection and hover | Show the actual focus with a 2 px accent outline. Use a tinted row and a leading marker for keyboard selection; hover uses a quieter tint without moving selection. The selected caption uses a readable foreground over the tint. Verify the text against the background it actually uses, including selection. |
| Feedback | Use text to describe empty, loading, busy and error states. Preserve entered data and focus when recovery is possible. Offer retry or clear only where the action applies. Use the theme's error role alongside the message. |
| Keyboard and data | Open with a predictable focus, expose every visible action by keyboard, and keep stable IDs separate from display labels. Render catalog text as plain text. Recheck compact layouts, long localized names, both color modes and shell output scales before sharing a component. |

The [shared sizes](../../../../experiments/visual/straight-bar/appearance/ShellStyle.qml)
and [framed search field](../../../../experiments/visual/straight-bar/PanelSearch.qml)
are available to the next panel design. Apply the layout rules to the needs
of each surface when it is refactored.

## Verification

The screenshots use the standalone preview and its synthetic catalog, with
Oráculo light and dark. The compact viewport is 320 logical px wide and the
sheet is 304 px wide. The private Wayland geometry runner supports an explicit
`--launcher-fixture` option. It confines XDG application lookup to a temporary
catalog, types an unaccented query for an accented name, and verifies that
only a harmless marker command is activated. A separate private run verified
the same activation through the launcher-only entry point.
