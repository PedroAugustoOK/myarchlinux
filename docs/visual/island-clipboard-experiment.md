# Experimental Island clipboard — stage 27

## Source, provenance and safety

Static references: Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, `Modules/Clipboard/ClipboardContent.qml`, `Components/ClipboardItemDelegate.qml`, `Core/Components/ThemedSearchBar.qml`, `Core/Services/ClipboardService.qml` and the Island host. The service is operationally sensitive: it reads, decodes, copies, deletes and clears actual clipboard history. It was read, **not imported or executed**. The original content and delegate were preserved byte-for-byte under `experiments/visual/original/`; their upstream paths and SHA-256 hashes are recorded in the [laboratory provenance table](../../experiments/visual/README.md), and the hash test covers them. ThemedSearchBar had already been preserved in stage 26. GPLv3 selective visual reuse is documented in [decision 0001](../decisions/0001-visual-reuse-gplv3.md).

The adapted `panels/Clipboard.qml` is a partial source-derived visual implementation, not an operational clipboard manager. The state exists only in the preview, has stable fictitious IDs and is never connected to the Qt system clipboard, D-Bus, installed history, network or a process. Text and image selection emit only `{itemId,type}` to the laboratory host. The 140×88 image preview is an original QML geometric illustration, not an image file or decoded user data; glyphs and icons are substitutes and are not raster-equivalent to Minflair assets.

## Geometry, filtering and interactions

Default content is 640×408 logical units: search row 40 + gap 12 + viewport for seven 44-unit reference rows and six 8-unit gaps. The loaded item and standard 16-unit host padding yield 672×440 and radius 32. Actual text delegates are 44 high, image delegates 108 high with an 88-high preview; a mixed viewport can therefore show fewer than seven entries and scroll. The source uses image PreserveAspectFit; this fixture uses a fixed aspect geometric preview instead. At a width of 320 logical units the original-width panel exceeds the viewport; no compact policy was introduced.

Filtering is case-insensitive substring in original order; images appear only when the query is exactly empty. The unfiltered state and zero-result search retain the seven-row viewport; a shorter nonempty search uses a smaller viewport. A duplicate text fixture has a different stable ID. Selection, click, Delete and group clearing update the single synthetic history; deleting a filtered result uses its stable ID. `Up` from the first result moves selection to -1 while the search field keeps focus, a local approximation of the source's explicit return to its field. Delete with no selected item is left to the field; with a selection it requests synthetic removal, as in the original search-field handler.

Item removal changes height, opacity, x and scale with source-derived easing/durations; one bounded timer completes each in-flight deletion, including an immediate completion path when animations are disabled. Clear All acts on the entire history even if a filter is active, but snapshots IDs so new unique entries survive an in-flight clear: this is an intentional laboratory interruption safety difference from the upstream clear operation. Closing while an operation is pending completes the captured synthetic operation. Empty state and list transitions use local animation policies. One removal can be in flight at a time; this is a bounded simplification. ID uniqueness is required.

## Focus, testing and fidelity limits

The center Loader and host now share a small explicit `needsInputFocus` predicate for Launcher and Clipboard and use each panel's `initialFocusItem`. F3 opens/closes Clipboard; input receives space and letters before preview shortcuts, Escape closes the panel, F2 can switch to Launcher, and re-opening recreates an empty search. This verifies isolated Qt-window behavior, not Quickshell layer-shell or compositor focus. Previous Launcher tests remain in the regression suite.

This is **PARTIAL/SYNTHETIC**: no original/adapted same-condition raster comparison has been made, preview imagery and icons differ, and full animation trajectories, every interruption, every panel transition and real compositor focus are not established. The source has more detailed delegate behavior and accessibility/asset handling. No FPS or hardware acceleration claim is made. The Control Center remains frozen.

## Captures

`experiments/visual/preview/capture-clipboard.sh` generates fresh isolated Qt Quick captures, checks PNG signatures, dimensions and positive visible pixels, and copies them to the repository. Conditions: Qt 6.12, offscreen/software, scale 1, Geist when available, lab dark palette, 1280×720 logical scene, synthetic text/images; no personal screen was captured. Full scenes: [mixed](../../experiments/visual/preview/references/clipboard-mixed.png), [text](../../experiments/visual/preview/references/clipboard-text.png), [image selected](../../experiments/visual/preview/references/clipboard-image.png), [search](../../experiments/visual/preview/references/clipboard-search.png), [no results](../../experiments/visual/preview/references/clipboard-no-results.png), [empty](../../experiments/visual/preview/references/clipboard-empty.png), [Single](../../experiments/visual/preview/references/clipboard-single.png). Unscaled details: [mixed](../../experiments/visual/preview/references/detail-clipboard-mixed.png), [image](../../experiments/visual/preview/references/detail-clipboard-image.png), [empty](../../experiments/visual/preview/references/detail-clipboard-empty.png). Lower image content at the viewport boundary is intentionally clipped by the scrolling list, not scaled.

## Baseline

Initial main `04e3fcdc8b76d792fb7d59786be4dc25984f2b04` was clean and synchronized; the Minflair reference was clean and fixed to the stated revision. `python -m unittest discover -s tests -v` passed 9 Python tests; nested differential had 47 passes and one software-shadow skip, and preview had 46 passes. The existing `WidgetLoader` `enabled` override QWARN remained. The software shadow skip is not a pass.

## Final verification

`python -m unittest discover -s tests -v` passed 9 Python tests; nested differential reported 47 passes, zero failures and one unchanged software-shadow skip; preview reported 54 passes, zero failures and zero skips. The pre-existing `WidgetLoader` `enabled` override warning remains. The isolated Clipboard capture suite had 9 passes and no failures or skips. Tests include a real offscreen window F3/F2 sequence, space input and Escape; text and image selection by click, filtered Delete by stable ID, image highlight height, mixed viewport, empty search, Clear All with an added entry, animations disabled and close during clearing. These are bounded synthetic tests, not proof of every gesture, screenshot pixel matching, live clipboard behavior or compositor focus.

## Paired Clipboard text-row roles

The [paired fixture](../../tests/qml/tst_clipboard_row.qml) uses the
preserved [ClipboardItemDelegate](../../experiments/visual/original/ClipboardItemDelegate.qml)
in text mode and the lab's [Clipboard](../../experiments/visual/preview/panels/Clipboard.qml)
with a one-entry in-memory history. The prior lab row used 13 units;
the source uses 12. The lab now uses 12-unit text in both selection
states.

At 640 and 260 units, the compared 44-unit rows share the resolved
font family, regular foreground and selected bold accent, and the
settled 1.02 selected scale. Both elide the long entry at 260 units.
The painted lab label stays clear of its delete control. A Qt row
click emits the same synthetic item identifier on both sides, with
a text intent and unchanged history in the lab. The reference uses
an inert delete button. Image preview, OS clipboard and deletion
behavior remain separate contracts.

The focused Qt 6.12.1 offscreen/software pair reported four passes.
The complete isolated suite reported 19 Python, 140 differential
Qt, 148 integrated Qt and 16 compact Qt passes, zero failures and
the known software-shadow skip. The disposable capture reported
nine passes and produced seven valid scene and three detail PNGs.

## Paired Clipboard text removal motion

The [paired fixture](../../tests/qml/tst_clipboard_row.qml) starts
removal in the preserved delegate and lab at 260 units with two
synthetic entries. The source declares 180 ms InOutCubic for height,
150 ms OutQuad for opacity, and 150 ms OutCubic for displacement and
scale. The lab uses the same durations and curves for these properties.

Seven 16 ms samples compare changing height within two units, opacity
within 0.10 and content scale within 0.013. The declared source
displacement is 36 units, and the measured content x stays within
0.5 units of zero with its fill anchors. The lab slide moves toward
36 units and exceeds 12 units in those samples. The existing slide
difference remains for visual review.

The inert source completion emits the requested full fixture line.
The lab clears its pending deletion and removes the corresponding
synthetic ID while keeping the second item. Neither implementation
emits a copy intent during the removal. These samples cover a text
row and leave image and clear-all motion as separate contracts.

Five focused Qt 6.12.1 offscreen/software runs passed. The complete
isolated suite reported 19 Python, 141 differential Qt, 148
integrated Qt and 16 compact Qt passes with zero failures and the
known software-shadow skip.

## Keyboard navigation in a short viewport

The [compact fixture](../../tests/compact35/tst_access.qml) opens
an 11-entry synthetic Clipboard at 320 logical units wide and
selects a row with Down. Reducing the height to 360 exposed two
issues in sequence. The original panel extended beyond the scene.
After capping only the height, the selected row could still fall
below the new list viewport.

The [Clipboard panel](../../experiments/visual/preview/panels/Clipboard.qml)
uses the height supplied by the preview host, keeps the search
field above the list and reveals the selected row when the
keyboard-focused viewport resizes. In both routes the fixture
keeps the search field focused through the resize, moves Up and
Down, and receives the selected text item's local intent on Enter.
It then opens the short panel again, types a search and receives
the matching item's intent. The synthetic history IDs are preserved.

The focused case passed at scale factors 1, 1.25, 1.5 and 2 in
Qt 6.12.1 offscreen/software.

The first complete regression detected a QML context error after
Enter closed the panel. The handler now returns after activation
or an empty Enter, before invoking the list's reveal routine.
