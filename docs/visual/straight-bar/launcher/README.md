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
fallback for missing icons. The live catalog preserves absolute desktop-entry
icons. For named icons it uses GTK 4's display-independent theme lookup when
available. The lookup follows the session's XDG paths, including hicolor
inheritance and Flatpak exports, and sends resolved files directly to QML.
On systems without GTK 4, Quickshell resolves the original names. Catalog
updates repeat icon lookup for recently installed applications.
[Icon Theme Specification](https://specifications.freedesktop.org/icon-theme/latest/) ·
[Flatpak exports](https://docs.flatpak.org/en/latest/conventions.html)

A distinct generic name supplies a second line.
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

The launcher is the first reference for the [shared shell patterns](../../../design/shell.md).
Those patterns cover typography, layout, focus, selection, feedback and
compact states for the [next surfaces](../redesign-sequence.md).

## Verification

The screenshots use the standalone preview and its synthetic catalog, with
Oráculo light and dark. The compact viewport is 320 logical px wide and the
sheet is 304 px wide. The private Wayland geometry runner supports an explicit
`--launcher-fixture` option. It confines XDG application lookup to a temporary
catalog, types an unaccented query for an accented name, and verifies that
only a harmless marker command is activated. A separate private run verified
the same activation through the launcher-only entry point.
