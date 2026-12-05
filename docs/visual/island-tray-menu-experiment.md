# Experimental Island tray menus — stage 30

## Source and isolation

Static reference: Minflair revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, `Modules/Bar/Widgets/SystemTray/TrayMenu.qml`, `TrayMenuItemDelegate.qml`, `SystemTray.qml`, IslandComponents, IslandBar and AppState. The first two are preserved byte-for-byte under `experiments/visual/original/`; paths and SHA-256 hashes are recorded in the [laboratory provenance table](../../experiments/visual/README.md) and verified by the reference hash test. The original menu depends on QsMenuOpener and real application callbacks; those are not instantiated. Selective visual code reuse follows [GPLv3 decision 0001](../decisions/0001-visual-reuse-gplv3.md).

The executed menu uses only local QML objects and fictitious application trees. It does not import Quickshell SystemTray, QsMenuOpener, AppState, application menus, external URLs or process APIs. Leaf actions emit a local application ID, item ID and path; only the fictitious mute fixture changes its local check state. The static safety test checks the reached adapter and idle-tray sources; source inspection and isolated interaction tests complement it. No live tray, application title or session D-Bus was read.

## Identity, presentation and interaction

`systemTray_N` is accepted only for a canonical nonnegative index currently in the fixture list; unknown, malformed and out-of-range names are rejected. Each accepted request pins its fixture identity; reordering does not replace the open application's menu. A pending request also pins identity while another panel closes, including when its original index disappears. Removing the pinned application closes its menu; an invalid request does not reopen or silently switch it. These are laboratory policies, not a complete AppState replacement.

The existing two synthetic idle circles now emit requests through the right pill; the requested menu is loaded by the existing central Loader. F7 toggles fixture zero even with the idle tray hidden, permitting Single Island demonstration. The same component is used in both modes. The original does not classify tray menus as `needsFocus`; this laboratory likewise does not add a host focus policy or claim complete keyboard navigation. Mouse click, hover and Back are the implemented navigation; F7 is only a preview shortcut.

The wrapper derives its implicit size from Qt text and item layout and clamps content to 220–340 × 120–380 logical units. The Island supplies 16 padding and radius 32, yielding capsule bounds 252–372 × 152–412. Header, divider, scrolling list, 32-unit items, 1-unit separators, checked mark, disabled color, optional substitute icon, submenu chevron and label elide are present. Separator normalization removes leading/trailing separators and coalesces consecutive ones, including around blank/hidden fixtures; the original scans adjacent relevant entries and can hide both consecutive separators, so this local result is intentionally documented rather than represented as textually identical.

A local stack presents nested menus. Submenu entry starts at x=+14 and opacity 0.2, nested return starts at x=-14; both animate for 250 ms OutCubic when enabled. Returning to root resets immediately, as in the inspected source. Scroll returns to top on transitions. Hover/pressed color and scale use source-derived values. In tests without animation, state reaches its final value immediately. Labels, marks and glyphs are synthetic substitutes; the exact original SVGs, image provider and full styling are not reproduced.

## Captures and limitations

`experiments/visual/preview/capture-tray-menu.sh` renders fresh QML scenes offscreen in a temporary environment and validates PNG dimensions plus positive visible pixels. Qt 6.12, software backend, scale 1, Geist when available, dark laboratory palette and fictional menu data; no desktop or real application was captured. Full 1280×720 scenes: [root](../../experiments/visual/preview/references/tray-menu-root.png), [submenu](../../experiments/visual/preview/references/tray-menu-submenu.png), [deep submenu](../../experiments/visual/preview/references/tray-menu-deep.png), [hover](../../experiments/visual/preview/references/tray-menu-hover.png), [long scrolled menu](../../experiments/visual/preview/references/tray-menu-long.png), [empty](../../experiments/visual/preview/references/tray-menu-empty.png), [second application](../../experiments/visual/preview/references/tray-menu-second.png), [Single Island](../../experiments/visual/preview/references/tray-menu-single.png). Native 1× details: [root](../../experiments/visual/preview/references/detail-tray-menu-root.png), [deep](../../experiments/visual/preview/references/detail-tray-menu-deep.png), [long](../../experiments/visual/preview/references/detail-tray-menu-long.png).

This is **PARTIAL/SYNTHETIC**: upstream raster equivalence, individual SVG licenses, complete temporal comparison, actual compositor focus, multiple monitors, all interrupted transitions and full keyboard navigation remain pending. No real tray integration or production readiness is implied. The Control Center remains frozen. The long fixture has 22 fictitious entries; root, disabled/check states and nested content were visually inspected. Tests map widget state and perform real offscreen mouse clicks; this does not prove behavior of an actual Quickshell surface.

## Baseline

Initial main was clean and synchronized at `4a44bc2a95cfbd6ca83f914c54d6e9dbcc064cbd`; Minflair was clean at the pinned revision. `python -m unittest discover -s tests -v` passed 11 Python tests; nested differential reported 47 passes and one prior software-shadow skip; preview reported 71 passes. The pre-existing WidgetLoader `enabled` override warning remained; an informational Loader incubation cancellation appeared in a Clipboard switch test. A skip is not a shadow validation.

## Final verification

`python -m unittest discover -s tests -v` passed 12 Python tests, including the synthetic tray safety check. The nested differential suite reported 47 passes, zero failures and one unchanged software-shadow skip; the preview suite reported 79 passes, zero failures and zero skips. The pre-existing WidgetLoader `enabled` override warning remains. The isolated capture suite reported 10 passes with no failures or skips; distinct root/submenu/deep/empty/application PNGs are checked. An initial interaction test clicked newly changed menu rows before Qt layout polish; waiting for the resulting layout fixed the fixture. A later elision control initially used a string that fit (measured 309.7 in 316 logical units); a genuinely longer fixture confirmed `Text.truncated`. Neither failure was counted as a pass. The preview test runner timeout was increased from 30 to 45 seconds because the existing Qt suite now takes about 28 seconds; no test was removed or skipped. A skip is not a shadow pass.

## V32-03 keyboard navigation

The synthetic tray uses the preview's existing focus handoff. The menu takes
focus on open, including when its content becomes visible during the opening
animation. It highlights the first enabled row. Up and Down move between
enabled rows without wrapping and scroll the selected row into view. Enter
uses the same activation path as a mouse click. Right opens a selected
submenu. Left and Escape return from a submenu and reselect its parent row.
Escape at root closes the menu and returns focus to the preview. An empty menu
can receive focus and close without emitting an action.

The [integrated tray tests](../../tests/preview/tst_tray_menu.qml) drive Qt key
events through the animated Three-Pill preview window and the compact 320-unit
Single preview. They cover opening from F7 and the synthetic tray, skipping
separators and disabled rows, nested return, keyboard scrolling, inert action
emission, empty menus, focus restoration and the existing mouse path.
V32-03 is resolved for the documented laboratory contract.
Layer-shell and compositor focus remain part of V32-04.

The focused Qt 6.12 offscreen/software run reported 10 passes. The full
`python -m unittest discover -s tests -v` run with the external Minflair audit
inputs reported 17 Python, 47 differential Qt, 140 integrated Qt and 16 compact
Qt passes, with zero failures and the known differential software-shadow skip.
The Codex review of `eff1540` reran the focused fixture and confirmed all 10
passes.

## Paired tray row text roles

The [paired row fixture](../../tests/qml/tst_tray_row.qml) loads the
preserved [delegate](../../experiments/visual/original/TrayMenuItemDelegate.qml)
with an inert icon and menu owner. Source and lab use the same long
synthetic label, 32-unit row height and 12-unit margins at each side.
The 220-unit row fits the label. The 112-unit row elides it in both
fixtures. Qt reports matching font family, size and weight.

On the shared dark background the enabled text uses the same
foreground role, and its peak red channel agrees within two 8-bit
values. The source uses the 40% foreground role for disabled text.
The lab uses opaque `#aaa3b3`, which is more than 50 red-channel
values brighter in the sampled disabled text. This existing palette
difference remains for review. Qt clicks reach the inert close or
activation signal once for enabled rows and never for disabled rows.
The samples cover plain leaf rows; submenu, checked and icon
treatments retain their independent evidence.

The Qt 6.12.1 offscreen/software focused tray fixture reported six
passes. The final complete isolated suite reported 19 Python,
128 differential Qt, 148 integrated Qt and 16 compact Qt passes
with zero failures and the known differential software-shadow skip.

## Long tray menus in short windows

The [compact case](../../tests/compact35/tst_access.qml) exercises a
16-row synthetic menu and a 16-row submenu at 320 logical units
wide in both host routes. In the baseline the shell extended past
the scene after shrinking to height 360. A height cap revealed
another failure on returning from the submenu. The parent selection
was restored, but its row lay outside the viewport after the list
was rebuilt.

The [tray menu](../../experiments/visual/preview/panels/TrayMenu.qml)
now caps its height to the preview host budget and reveals the
keyboard selection after the menu column has positioned its rows.
The test measures the full selected row after resizing, navigating
to the submenu's end and returning to its parent. Enter delivers
the expected synthetic application, submenu path and item ID.
The case passed at scales 1, 1.25, 1.5 and 2 on Qt 6.12.1
offscreen/software.
