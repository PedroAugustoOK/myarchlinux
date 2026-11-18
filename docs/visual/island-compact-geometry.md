# Island compact geometry — stage 33

## Status and policy

**V23-02: PARTIALLY RESOLVED.** Calendar, Wallpaper and selected center panels now fit the tested compact width; Dashboard, Music, System Usage, the frozen Control Center and transient notifications still exceed at least one declared viewport. This is an experimental Qt Quick window policy, not a production monitor or layer-shell decision. No global scaling or silent clipping was added to those unresolved panels.

For supported center panels the host limits the expanded capsule to the scene width minus 32, retaining the ordinary 16-unit internal padding or the existing zero-padding Power/Screenshot exception. The Loader receives the smaller usable width while panel implicit widths remain natural where the panel supports it. During resizing the center width is also bounded, including while the existing interpolation settles. The Calendar retains a 320-unit width in sufficiently wide scenes; at 320 scene width it uses 256 content units and flexible weekday/month-grid widths without shrinking text. Wallpaper computes visible cards as `clamp(floor((availableWidth + 16) / 256), 1, 4)`, with `availableWidth = viewportWidth - 64`; each card remains 240 × 162, gap 16, and the search/list use the actual gallery width. After a card-count change a one-shot owned timer stops stale scrolling and repositions the selected card; it is destroyed with the panel. Page navigation remains four positions, following the existing source-derived contract.

When an active capsule overlaps an inactive one, the overlapping inactive pill is hidden and therefore cannot receive pointer events. It is restored after closure or when enough room returns. An active notification or OSD preserves its existing center presentation/priority; this exception does not make a wide notification fit a narrow viewport. Left/right pill clamping accounts for the existing ±4-unit translation when expanded. No control-center content, operational service or source original was modified.

## Measured geometry

Values are logical units. Stage-32 and stage-33 values below are center capsule `x / width`, in a normal Qt Quick scene with animations disabled. Calendar height varies with content; wallpaper height remains 248 including padding. The tests map item bounds with `mapToItem`; they also exercise mapped Calendar navigation/grid, Wallpaper search and the selected card, not only outer rectangles.

| Viewport | Calendar before | Calendar after | Wallpaper before | Wallpaper after / visible cards |
|---|---:|---:|---:|---:|
| 320 × 720 | -16 / 352 | 16 / 288 | -360 / 1040 | 24 / 272 / 1 |
| 640 × 720 | 144 / 352 | 144 / 352 | -200 / 1040 | 56 / 528 / 2 |
| 1024 × 768 | 336 / 352 | 336 / 352 | -8 / 1040 | 120 / 784 / 3 |
| 1280 × 720 | 464 / 352 | 464 / 352 | 120 / 1040 | 120 / 1040 / 4 |
| 1920 × 1080 | 784 / 352 | 784 / 352 | 440 / 1040 | 440 / 1040 / 4 |

Calendar and Wallpaper were checked at all five widths in both Three-Pill and Single in the compact fixture. Three-Pill panel inventory uses the default synthetic states and `mapToItem`; it is not exhaustive for dynamic variants. `F` below means the outer capsule was measured inside the 16-unit horizontal margin, not that every internal state was exhaustively checked. `O` means it overflowed; `R` means the content/host was locally resized. Empty/alternate device states, all child bounds and every tooltip remain pending.

| Panel / tested state | 320 | 640 | 1024 | 1280 | 1920 | Policy or remaining work |
|---|---|---|---|---|---|---|
| Calendar | R | F | F | F | F | Compact grid and month controls tested. |
| Wallpaper | R | R | R | F | F | 1/2/3/4/4 cards; scroll and focus tested. |
| Launcher, Clipboard | R | R | F | F | F | Responsive center viewport; input/keyboard tested at 320. More long-content states pending. |
| Notification Center | R | F | F | F | F | Header mute/clear bounds and mute click checked at 320; expanded group states pending. |
| Power | R | F | F | F | F | Horizontal ActionMenu; arrows and resize keep the current action visible, mouse drag tested on Screenshot. |
| Screenshot | R | F | F | F | F | Horizontal ActionMenu; last option and mouse drag tested at 320. |
| Tray menu, first fixture | F | F | F | F | F | Root measured; wider menus are capped, nested/long-state compact bounds remain pending. |
| Dashboard | O | O | F | F | F | 746-wide side panel needs a deliberate compact internal layout or scroll strategy. |
| Music, no media fixture | O | F | F | F | F | 442-wide panel needs an explicit compact composition; both center/right routes need validation. |
| System Usage | O | O | F | F | F | 682-wide two-row composition needs a deliberate compact arrangement/scroll. |
| Control Center, frozen | O | F | F | F | F | 532-wide provisional content remains unchanged; external compact strategy undecided. |
| Temporary notification | O | pending | pending | pending | pending | Source-derived 380-wide transient exceeds 320; no transient content was clipped or redesigned here. |
| OSD progress | pending | pending | pending | pending | pending | Existing 260-wide contract and priority tested; comprehensive compact bounds pending. |

The Dashboard and Control Center side pills used to be displaced four units beyond their intended edge margin when the expanded translation was applied; the local clamp now incorporates that translation. Their width and contents are otherwise unchanged. An oversized panel can still extend beyond the viewport when no approved compact adaptation exists. This is a known remaining P1, not a supported accessible state.

## Verification and captures

Starting state: `main` clean at `01d6249bef6c317304deb1240ecde814b6abb74e`, synchronized with fetched `origin/main`; Minflair checkout clean at `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. Initial `python -m unittest discover -s tests -v`: 12 Python tests, differential Qt 47 passed/0 failed/1 skipped, integrated Qt 88 passed/0 failed/0 skipped; existing WidgetLoader `enabled` property-cache QWARN. The skip is not a shadow pass.

`tests/preview/tst_compact.qml` adds real Qt keyboard and mouse events, mapped bounds, a negative overflow predicate, all five viewport widths, both modes for Calendar/Wallpaper, resize after End, active scroll interruption, opening/closing, pending panel switch, animation disable, transient priority and hidden-pill restoration. Power/Screenshot navigation reaches the last action; Screenshot mouse dragging scrolls it. Notification header buttons are in bounds and mute click changes only synthetic state. The tests observe selected final states, not every intermediate frame or every panel in every mode. Launcher/Clipboard focus is tested in a standalone Qt window, not layer-shell.

Run `experiments/visual/preview/capture-compact.sh` for fresh synthetic Qt Quick scenes with Qt 6.12, offscreen/software, isolated HOME/XDG, inaccessible D-Bus, scale 1, requested Geist and fixed lab palette. Captures: [Calendar 320](../../experiments/visual/preview/references/stage33-calendar-320.png), [Wallpaper 320](../../experiments/visual/preview/references/stage33-wallpaper-320.png), [last selected 320](../../experiments/visual/preview/references/stage33-wallpaper-last-320.png), [Wallpaper 640](../../experiments/visual/preview/references/stage33-wallpaper-640.png), [Single 320](../../experiments/visual/preview/references/stage33-wallpaper-single-320.png). Their PNG headers, dimensions and differing selected states are checked; Calendar/Wallpaper 320 were visually inspected. Historical stage-32 captures remain untouched. Wallpaper mask uses the previously documented software fallback; graphics-backend fidelity is outside this change.

A separate isolated `QT_SCALE_FACTOR=2` run reported 13 passes, 0 failures/skips for the same logical geometry and interactions. It is not proof of physical raster scale or multi-monitor behavior. The old stage-32 diagnostic writes its historical filename if run; do not use it to replace the preserved stage-32 capture. Current compact evidence is produced by the new stage-33 script.

## Residual risk and next work

The policy does not handle every panel. In addition to the table, dynamic resize across all side-panel animations, complete long tray and notification controls, simultaneous transients at 320, popup positioning, touch, full motion trajectories, compositor focus and multiple monitors require further tests. No FPS claim is made. Further work should address the remaining panels and the 380-unit notification with explicit, reversible local layouts or scroll policy; preserve the independent-panel direction and frozen Control Center. Stage 33 does not close the broader Visual v1 gate.

Final verification: `python -m unittest discover -s tests -v` passed all 12 Python tests; nested differential Qt reported 47 passes, 0 failures and the same 1 software-shadow skip; integrated Qt reported 101 passes, 0 failures and 0 skips. The existing WidgetLoader property-cache QWARN remains. During rapid destruction of Wallpaper fixtures Qt also emitted informational Loader messages that delegates/contexts were destroyed during incubation; the tested close/switch scenarios reached an unloaded Loader, but this message is recorded rather than treated as a warning-free run or proof of all lifecycle cases. The new capture suite reported 7 passes, 0 failures/skips. `QT_SCALE_FACTOR=2` compact fixture reported 13 passes, 0 failures/skips. These are isolated software Qt checks, not layer-shell or physical-scale validation.
