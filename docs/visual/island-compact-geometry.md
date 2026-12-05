# Island compact geometry — stage 33

## Status and policy

**Historical stage-33 status: PARTIALLY RESOLVED.** Calendar, Wallpaper and selected center panels fit the tested compact width; at that stage Dashboard, Music, System Usage, the frozen Control Center and transient notifications still exceeded at least one declared viewport. Later stages below supersede that assessment. This is an experimental Qt Quick window policy, not a production monitor or layer-shell decision.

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

## Stage 34 — additional compact layouts

**V23-02 remains PARTIALLY RESOLVED.** The original stage-33 table above is historical. New local adaptations cover the previously wide primary components without changing real services or the frozen `ControlCenter.qml`:

- Dashboard retains its conventional 714-unit content width where it fits. Below that width it uses the existing vertical composition, constrains card widths and presents a vertical Flickable bounded by the available scene height. The contributions grid retains its existing horizontal scroll. At 320 the content was measured 256 × 745 inside a 256 × 660 viewport; mouse dragging and reaching the final quote were exercised. At 640 the measured content is 576 × 712 inside 576 × 660.
- Music keeps its 410-unit natural width when available and limits artwork width locally to leave room for metadata and controls. At 320 the content is 256 units wide. Center, right and Single routes were checked with synthetic states; no audio service or artwork source changed.
- System Usage keeps its 650-unit natural width; when unavailable its existing two rows use one-column grids. At 320/640 the four-card content measured 256/576 × 510, with capsule height 542, within the tested 720-unit viewport. GPU-absent and selector interactions are synthetic. Its four rings remain 90 × 90 with 24 segments.
- A temporary `ControlCenterViewport.qml` wraps the unchanged provisional Control Center. It retains the 500-unit natural content and offers horizontal/vertical Flickable navigation when necessary; at 320 a mouse drag exposes the right-hand tile. No internal Control Center file was changed. Full keyboard access to every internal control and popup after scrolling is not established.
- Temporary notifications and OSD cap their outer width to the scene minus 32. Text is still measured from the displayed `NotificationBody` content; long OSD values/titles elide rather than exceed the surface. At compact widths overlapping inactive pills are hidden during transient display, preserving the existing priority. Additional unusual fonts, extreme strings, drag dismissal and every interruption remain pending.

A controlled same-environment 1280-wide comparison against commit `4ccbb7d` measured the same logical sizes before/after: Dashboard content 714 × 359, Music 410 × 164, System Usage 650 × 250, Control Center 500 × 438. System Usage Storage/Memory/CPU/GPU cards also matched measured bounds: `0,0 380×120`; `396,0 254×120`; `0,136 361×114`; `377,136 273×114`. These are fixture measurements, not a raster or animation equivalence claim.

| Panel | 320 | 640 | 1024 | 1280 | 1920 | Evidence and caveat |
|---|---|---|---|---|---|---|
| Dashboard | vertical/scroll | vertical/scroll | natural | natural | natural | Both modes; mapped card bounds and mouse scrolling. |
| Music | compact | natural | natural | natural | natural | Center, right and Single; selected state/controls. |
| System Usage | stacked | stacked | natural | natural | natural | Both modes; default fixture, absent GPU and storage selection. |
| Control Center | external scroll | natural | natural | natural | natural | Both modes; one real mouse drag and right-tile click; provisional/frozen. |
| Notification/OSD | capped | natural | natural | natural | natural | Both modes, bounded text and selected hover/priority checks; exhaustive gestures pending. |
| Calendar, Wallpaper, Launcher, Clipboard, Power, Screenshot, tray and history | stage-33 policy | stage-33 policy | stage-33 policy | natural | natural | Existing regression suite retained; not all nested and expanded compact states have new evidence. |

Viewport tests use 320×720, 640×720, 1024×768, 1280×720 and 1920×1080 where the fixture exercises all five; synthetic tests do not establish actual compositor or multi-monitor behavior. The compact Control Center wrapper deliberately retains scrollable natural content rather than redesigning its pages. The 16-unit margin and original padding/radius are retained in the tested scenarios. Some interaction coverage remains limited to selected fixtures and must not be interpreted as proof that every control, popup or exceptional text state is accessible.

Fresh Qt 6.12 offscreen/software, 1×, isolated HOME/XDG and inaccessible D-Bus captures are reproducible with `experiments/visual/preview/capture-stage34.sh`: [Dashboard 320](../../experiments/visual/preview/references/stage34-dashboard-320.png), [Dashboard after scroll](../../experiments/visual/preview/references/stage34-dashboard-scroll-320.png), [Dashboard 640](../../experiments/visual/preview/references/stage34-dashboard-640.png), [Music playing](../../experiments/visual/preview/references/stage34-music-playing-320.png), [System Usage 320](../../experiments/visual/preview/references/stage34-usage-320.png), [Control Center after horizontal scroll](../../experiments/visual/preview/references/stage34-control-scroll-320.png), [notification](../../experiments/visual/preview/references/stage34-notification-320.png) and [OSD](../../experiments/visual/preview/references/stage34-osd-320.png). These are synthetic renders; no Wayland or GPU equivalence is inferred.

The baseline at `4ccbb7d91358768e3b068d35d9df85498f55cd9c` had 12 Python passes, 47 differential Qt passes and one unchanged software-shadow skip, 101 integrated Qt passes, and the known WidgetLoader property-cache warning. The preview-test timeout was increased from 45 to 60 seconds to accommodate the expanded interaction suite; no tests were removed. Earlier implementation attempts found and fixed clipped notification-side collisions and a duplicate QML layout property before final validation. Additional coverage for nested tray/history interactions, all dynamic tooltip/popup locations, all resizing-interruption combinations, full keyboard navigation in the frozen wrapper and the source-equivalent effect/motion checks remains pending. Therefore the criteria for resolving V23-02 in full have not yet been demonstrated, and this stage does not declare Visual v1 ready.

Stage-34 measured/default capsule widths, before → after, in logical units (the wide baseline values are unchanged):

| Viewport width | Dashboard | Music | System Usage | Control Center | Notification |
|---|---:|---:|---:|---:|---:|
| 320 | 746 → 288 | 442 → 288 | 682 → 288 | 532 → 288 | 380 → 288 |
| 640 | 746 → 608 | 442 → 442 | 682 → 608 | 532 → 532 | 380 → 380 |
| 1024 | 746 → 746 | 442 → 442 | 682 → 682 | 532 → 532 | 380 → 380 |
| 1280 | 746 → 746 | 442 → 442 | 682 → 682 | 532 → 532 | 380 → 380 |
| 1920 | 746 → 746 | 442 → 442 | 682 → 682 | 532 → 532 | 380 → 380 |

These figures describe tested default fixtures and settled surfaces; full access to every exceptional control and intermediate animation frame remains an open verification item. The notification 380-unit baseline is source/laboratory behavior documented in stage 32; its compact content height remains text-derived rather than fixed.

Final stage-34 validation after the OSD width-dependency adjustment: `python -m unittest discover -s tests -v` reported 12 Python tests passed; differential Qt 47 passed, 0 failed, 1 pre-existing shadow skip; integrated Qt 113 passed, 0 failed and 0 skipped. The known WidgetLoader `enabled` property-cache QWARN persisted. The prior informational Wallpaper Loader/context-destroyed-during-incubation messages appeared during rapid teardown; selected tests observed successful Loader cleanup, but they are not a proof of all asynchronous cases. The capture suite reported 15 passes and zero failures/skips. A separate isolated `QT_SCALE_FACTOR=2` stage-34 fixture reported 12 passes, zero failures/skips; it verifies logical behavior only, not physical output scaling. No Qt test was removed or skipped to obtain these results.

## Stage 35 — risk-based compact accessibility validation

At base `c2bba54761c0433dc4308a0239698301552bb6a2`, `main` was clean and synchronized with `origin/main`; the read-only Minflair checkout was clean at `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. Before changes, the isolated baseline reported 12 Python passes, 47 differential Qt passes and one software-shadow skip, and 113 integrated Qt passes, with the existing WidgetLoader warning. No production QML was changed in this stage.

| Contract | Result | Evidence and limits |
|---|---|---|
| Geometry | PASS | `tests/compact35/tst_access.qml` maps capsule origins to the scene and checks all four bounds, both modes, 12 panel types, and 320×720, 640×720, 1024×768, 1280×720 and 1920×1080. Measurements use disabled animations and the existing 16-unit horizontal margin. |
| Content | PASS | Representative actual mouse interaction at 320 reaches Dashboard's last card, Music controls on center/right/single routes, long notification history, nested tray menus and the Control Center's right-hand tile after scrolling. Existing compact tests cover Calendar, Wallpaper and action strips. This does not claim every state combination. |
| Scroll | PASS | Mouse drags exercise Dashboard's separate vertical and contribution scrollers and the external Control Center viewport; wheel events reach and activate the final items in long tray and notification lists. |
| Popups | PASS | Both System Usage selectors open at 320, one accepts keyboard selection and the other a mouse selection; popup bounds are checked on both modes and while resizing 320→640→1280→320. |
| Focus | PASS | Actual keyboard events exercise the existing Launcher and Clipboard focus contracts and selector interaction; existing suites cover Calendar and Wallpaper. The provisional Control Center has no established complete keyboard traversal contract, and full Tray keyboard navigation remains V32-03. |
| Transitions | PASS | Animated opening is observed in progress for Dashboard, Music, System Usage, Control Center and Wallpaper, sampled after resizing to 320; closing is interrupted by a Calendar request, resized to 640, animations disabled and the host restored at 1280. Existing tests cover mode switching. This is sampled, not exhaustive temporal equivalence. |
| Lifecycle | PASS | Tests observe Loader removal, panel replacement and reopening; a compact notification replaces OSD, gesture dismissal restores OSD, and inactive pills are hidden while the notification has priority. |
| Conventional regression | PASS | The bounds matrix includes 1024, 1280 and 1920; existing differential and integrated checks remain the evidence for natural component geometry. |
| Isolation | PASS | The new test and capture runners use an isolated temporary HOME/XDG, offscreen/software Qt and an inaccessible D-Bus address; actions and data remain synthetic. This is not a Wayland, layer-shell or multi-monitor validation. |

The visibility helper checks the **center** of the interaction target against scene bounds, visibility, opacity, enabled state and clipping ancestors. It does not establish full-target visibility or detect arbitrary sibling occlusion on its own: actual mouse/keyboard actions and the explicit hidden-side-pill checks supplement it. A negative fixture places a target beyond a clipping ancestor, verifies rejection, then moves it inside and verifies acceptance. Popup bounds are separately checked in the scene. No blanket claim is made about every pixel, every control, device, transition frame or scale factor.

[GPU popup](../../experiments/visual/preview/references/stage35-gpu-popup-320.png), [expanded notification group](../../experiments/visual/preview/references/stage35-history-expanded-320.png), and [deep tray submenu](../../experiments/visual/preview/references/stage35-tray-deep-320.png) are new 320×720 captures, produced with Qt 6.12.0, offscreen/software, scale 1, the existing experimental palette and local synthetic fixtures. Reproduce with `experiments/visual/preview/capture-stage35.sh`; its five Qt checks validate the captures' dimensions and distinct states. They are not screenshots of the personal desktop or evidence of GPU/Wayland rendering.

The known Wallpaper incubation messages were observed not only at artificial fixture destruction but also during rapid close/replacement in the bounds matrix. The corresponding opens, later panel switches and Loader cleanup completed; this does not establish the root cause or rule out every lifecycle issue. The WidgetLoader property-cache warning and the software-shadow skip remain separate. Stage 35 found no reproducible functional regression requiring production changes.

**Current disposition: V23-02 RESOLVED for the declared experimental, risk-based scope**, subject to the limits above. The old stage-32 to stage-34 OPEN/PARTIALLY RESOLVED descriptions are historical. This does not approve Island Visual v1: effects, assets, temporal fidelity, full Tray keyboard navigation, eventual compositor/focus integration and other quality-gate defects remain separate.

Final full run: **13 Python passes**, including the new wrapper; **47 differential Qt passes and one existing shadow skip**, **113 existing integrated Qt passes**, and **16 stage-35 Qt passes**, with no failures. The separate capture fixture reported **5 passes**. The known property-cache warning and Wallpaper incubation QINFO remained. The earlier baseline had 12 Python passes and no stage-35 fixture; no existing test was removed or converted into a pass.

## Offscreen compact geometry at scale two

The [compact fixture](../../tests/compact35/tst_access.qml) reports
the attached Qt window's device pixel ratio when measuring its
logical bounds. Run the isolated command from
[the compact runner](../../tests/test_compact35.py) with
`QT_SCALE_FACTOR=2` and append these QtTest selectors:

- `CompactAccessibility35::test_scene_bounds_matrix`
- `CompactAccessibility35::test_music_keyboard_seek`
- `CompactAccessibility35::test_dashboard_nested_wheel`
- `CompactAccessibility35::test_usage_popups`

The window reported device pixel ratio 2. The 320–1920 logical
bounds matrix and the selected Music, Dashboard and System Usage
interactions passed. Qt 6.12.1 offscreen/software reported six
passes including setup and cleanup, with zero failures or skips.
The existing Wallpaper incubation messages appeared during the
bounds traversal. This is a synthetic Qt scale check. Physical
output scaling, layer-shell focus and multiple monitors retain
their separate authorization and evidence limits.

## Offscreen compact geometry at fractional scales

The same four [selectors](#offscreen-compact-geometry-at-scale-two)
ran with `QT_SCALE_FACTOR=1.25` and `QT_SCALE_FACTOR=1.5` in
separate isolated Qt 6.12.1 offscreen/software processes. The
reported device pixel ratios were 1.25 and 1.5 respectively.
Each run reported six passes including setup and cleanup, with
zero failures or skips. Qt reported 11.9 and 11.8 seconds.

Both ratios passed the logical bounds, Music keyboard reach,
Dashboard nested wheel and System Usage popup checks. The recorded
Wallpaper incubation messages appeared during the matrix at both
ratios. These results cover the selected synthetic checks at those
ratios. Physical compositor and multi-output scaling are separate.
## Short viewport inventory

At MyArchLinux `68a998f`, a disposable Qt Quick probe surveyed the
settled shell and loaded content of the 12 named preview panels. It
used scenes of 320 × 360 and 640 × 360, plus a 320 × 720 control,
with both host modes and animations disabled. Music had a synthetic
player available and the tray used its default populated group.
The probe waited for each named panel's Loader, allowed 80 ms of
event processing, mapped both items to the scene and closed the
panel before moving to the next. This follows the host loop in
[`test_scene_bounds_matrix`](../../tests/compact35/tst_access.qml).

Qt 6.12.1 offscreen/software returned 72 observations per run.
Two runs at scale 1 and another at scale 1.5 reported equal logical
bounds for all observations. At height 360 the following vertical
measurements applied to both widths and routes.

| Panel | Shell height | Content height | Shell below scene |
| --- | ---: | ---: | ---: |
| Dashboard, Control Center, System Usage | 332 | 300 | 0 |
| Launcher, Clipboard, Notification History | 332 | 300 | 0 |
| Calendar | 355 | 323 | 7 |
| Wallpaper | 248 | 216 | 0 |
| Music | 194 | 162 | 0 |
| Power Menu, Screenshot | 48 | 48 | 0 |
| Tray sample | 283 | 251 | 0 |

There was no horizontal overflow or overflow in the 720-high control.
For Calendar, the shell started at y = 12 and ended at y = 367. The
calendar content occupied y = 28 through y = 351. The overflow
is in the surrounding surface. The [Calendar widget](../../experiments/visual/adapted/CalendarWidget.qml#L63)
reports its layout's natural height, and the [preview host](../../experiments/visual/preview/PreviewScene.qml#L309)
adds the panel padding.

These are settled default geometry observations. Popups, expanded
rows, text input and longer models have individual interaction
evidence. Calendar's short shell is the next bounded case.

### Calendar shell at height 360

The [Calendar case](../../tests/compact35/tst_access.qml) reproduced
the shell overflow at height 360. The [preview host](../../experiments/visual/preview/PreviewScene.qml)
now limits Calendar's outer padding when the natural calendar content
would exceed the available shell height with full padding. At the
measured short height, the six-week grid continues to use its normal
content and cell dimensions.
At heights where the complete content exceeds the available shell
budget, the host keeps its standard padding. The 200-unit integrated
fixture checks pill interpolation under that condition.

The compact case checks all 42 cells, Tab focus and Right and Home
month navigation at widths 320 and 640 in both routes. Returning to
height 720 restores 16-unit padding. Shrinking back with animations
enabled fits the shell and keeps the focused Calendar and all six
weeks visible. Focused checks passed at scales 1, 1.25, 1.5 and 2.
Repeating the 72-observation inventory at scale 1 measured the four
short Calendar shells at y = 12 with height 343. Their content
widths and heights matched the earlier samples, and the other 68
observations matched their earlier logical bounds.
