# Experimental Island launcher — stage 26

## Source and scope

Source reference: Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, `Modules/Launcher/LauncherContent.qml`, `Components/LauncherItemDelegate.qml`, `Components/LauncherCommands.qml`, `Core/Components/ThemedSearchBar.qml`, and Island component, center and host contracts. The original launcher reads installed apps and invokes external operations; it was inspected statically, never instantiated. Three relevant original QML files are preserved unchanged under `experiments/visual/original/`; original paths and SHA-256 values are in the [laboratory provenance table](../../experiments/visual/README.md), and integrity tests cover them. GPLv3 selective visual reuse follows [decision 0001](../decisions/0001-visual-reuse-gplv3.md). No source icons, fonts or external assets were copied.

`panels/Launcher.qml` is a **partial source-derived adaptation**, not a complete copy. Its deterministic app model uses fictitious names, substitute glyphs and inert action names. It contains no Process, app discovery, URLs, shell execution, clipboard or D-Bus integration. Activation emits a local intent and closes the panel; no payload is executed. Command search and fallback are simulated. Web prefixes require whitespace and generate only a visual intent, not a URL. Calculator support is deliberately restricted to the single deterministic expression `12 + 8`, with no `eval`; it is not a general calculator. App search is case-insensitive substring against fixture names. The original's full ranking, command keywords, all math, source icons, styling and secondary action behavior are not claimed.

## Geometry and interaction

The panel uses 640 logical units implicit width, a 40-unit search field, 12-unit vertical spacing and a ListView with 44-unit rows, spacing 8 and seven initial visible results. Default implicit height is 408 and host padding adds 32, yielding 672×440 and radius 32. Filtered results and expanded actions change content height; expanded action rows are 34 with spacing 4 and 8 additional units. At width 320 the capsule exceeds the viewport; no new compact policy is implemented. Highlight movement and action-height/chevron transitions use source-derived durations; full temporal equivalence and all edge cases are pending.

The center Loader focuses `initialFocusItem` after ready when the active panel is Launcher; focus retry on immediate reopening checks the current target and does not reset typed text. Closing or changing modes returns focus to the preview host. F2 toggles Launcher; its input handles arrow keys, Return, Escape and F2, emitting only synthetic intent. Escape from the field closes the panel rather than its window. A test sends actual key events to both the standalone scene and the preview Window, including a space and a letter that otherwise have preview shortcuts. This is evidence only for an isolated Qt window, **not** Quickshell layer-shell or compositor focus.

## Validation and limitations

Baseline at `0dcafdf6b7e79898eeed8ea662f6509d80450632`: 9 Python tests passed; the nested differential suite had 47 passes and one software-shadow skip; the preview had 39 passes. Known `WidgetLoader` `enabled` override warning persists. Tests cover focus, typing, space, key navigation, action selection and inert intent, Escape/F2, reopening, Single mode, search modes, scrolling and positive rendering. Further tests are needed for every mouse gesture, every switch/interruption, full original animation trajectories, every compact size and equivalent-condition raster comparison. No FPS, GPU or live Wayland claims are made.

Qt 6.12 offscreen/software, 1×, Geist, synthetic dark palette and data: run `experiments/visual/preview/capture-launcher.sh`. Full 1280×720 captures include [default](../../experiments/visual/preview/references/launcher-default.png), [search](../../experiments/visual/preview/references/launcher-search.png), [empty](../../experiments/visual/preview/references/launcher-empty.png), [actions](../../experiments/visual/preview/references/launcher-actions.png), [command](../../experiments/visual/preview/references/launcher-command.png), [web](../../experiments/visual/preview/references/launcher-web.png), [calculator](../../experiments/visual/preview/references/launcher-calculator.png), and [Single](../../experiments/visual/preview/references/launcher-single.png). Unscaled detail captures: [default](../../experiments/visual/preview/references/detail-launcher-default.png), [actions](../../experiments/visual/preview/references/detail-launcher-actions.png), [empty](../../experiments/visual/preview/references/detail-launcher-empty.png). The pipeline validates fresh PNG dimensions and visible content; it is not an original/adapted raster comparison.

Final verification: `python -m unittest discover -s tests -v` passed 9 Python tests; nested differential 47 passed, 0 failed, 1 skipped (software shadow), and preview 46 passed, 0 failed, 0 skipped. The prior `WidgetLoader` override warning remains. The isolated capture suite reported 10 passes and no failures or skips. A first positive pixel check was attempted before Qt painted and failed; it was corrected to wait for rendering, then passed. An empty-result Down-key edge was found during review, guarded, and tested with Down, Up and Enter. A skip is not a validation of shadows. Filtering/expansion height and result transitions are simplified relative to upstream; geometry and animation equivalence beyond the tested examples remains pending.

## Paired Launcher search text and focus

The [paired fixture](../../tests/qml/tst_launcher_search.qml) runs the
preserved [ThemedSearchBar](../../experiments/visual/original/ThemedSearchBar.qml)
with inert icons and the lab's [Launcher](../../experiments/visual/preview/panels/Launcher.qml).
Both use the reference Launcher's placeholder wording. The fixture
hides the source clear control and leaves clear geometry outside the
comparison. Typing exercises in-memory query and result state.

At 640 and 260 units both fields fit the allocated 40-unit surfaces
with 14-unit radii. The inputs use the same requested Geist family,
12-unit size, weight and foreground role. The lab input begins seven
units further right because its row has the larger gap. It uses an
opaque surface and brighter placeholder. The reference uses the
translucent secondary surface and 40% foreground placeholder.
Peak placeholder red differs by more than 30 levels on the shared
background; typed ink agrees within eight levels.

A Qt click focuses each field. Typing `no` reaches the reference
query signal and filters the lab to the fictional Notes Laboratory
entry without emitting an activation. Clear-control geometry,
completion and runtime application search have separate scope.

Qt 6.12.1 offscreen/software reported four focused passes. The
complete isolated suite reported 19 Python, 132 differential Qt,
148 integrated Qt and 16 compact Qt passes with zero failures
and the known software-shadow skip.

## Paired Launcher result text roles

The [paired result fixture](../../tests/qml/tst_launcher_result.qml)
compares the preserved [LauncherItemDelegate](../../experiments/visual/original/LauncherItemDelegate.qml)
with the lab's fictional Design Preview result. The source receives
the same label and subtitle with an empty artwork path, no actions,
and no launcher service. The 640-unit case exposed a 13-versus-12
unit title difference. At 260 units the old 180-unit subtitle cap
also left the lab title truncated.

The lab now uses 12-unit text for both labels, with a bold accent
title when selected, regular foreground when ordinary, and a 40%
foreground subtitle. It limits the subtitle to one third of the
row width. The paired allocations agree within one unit for the
long subtitle, which elides at 260 units, while the lab title fits.
The fixture exercises selected and ordinary role changes without
activation. It verifies the closed 44-unit row. Image handling,
expanded action rows and selected-label scaling retain separate
visual contracts.

The focused Launcher pair reported eight Qt 6.12.1 offscreen/software
passes. The complete isolated suite reported 19 Python, 136 differential
Qt, 148 integrated Qt and 16 compact Qt passes, zero failures and the
known software-shadow skip. Ten disposable Launcher capture checks
passed and produced eight scene PNGs and three detail PNGs.

## Keyboard actions in a short viewport

The [compact case](../../tests/compact35/tst_access.qml) opens the
synthetic Launcher at 320 logical units wide in both host routes.
Right expands Workshop Browser's actions and Down selects Private
window. In the baseline, reducing the window height to 220 left the
panel outside the scene. A height cap alone still left part of the
selected action below the list's visible area. The list was 108
logical units high and the action ended at 124 before scrolling.

The [Launcher](../../experiments/visual/preview/panels/Launcher.qml)
now keeps the search region above the height-limited list. When the
expanded result is taller than the list, the scroll position follows
the selected action. The reveal uses the action's actual position
after column layout and expands alongside the row animation.
The compact case checks the complete action rectangle after resizing
and after re-expansion. Enter reports the Workshop Browser and Private
window intent and closes the panel.

The focused case passed at scale factors 1, 1.25, 1.5 and 2 with
Qt 6.12.1 offscreen/software in both host routes.
