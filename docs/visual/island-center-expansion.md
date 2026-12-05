# Partial Island center expansion — stage 15

Reference: Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, `config/quickshell/Modules/Bar/Styles/Island/IslandCenterPill.qml:9-120,237-271,332-411`. That file combines notification/OSD progress, single-pill/media content, services, focus and loaders with the idle/open path. A full extraction would require disproportionate service scaffolding for this scope. `experiments/visual/adapted/IslandCenterPartial.qml` is a **partial source-contract composition**, not the full upstream component or a differential execution of it. It contains source-derived code under the existing [GPLv3 decision](../decisions/0001-visual-reuse-gplv3.md), identifies upstream path/revision and does not copy assets. Existing IslandClock and IslandBackground derivatives remain in use.

With notification/OSD inactive and single-pill off, base width is smooth clock implicit width +20, height 36 and radius 18; target dimensions come from host metrics, interpolation is `base + (target-base)*openProgress`, x is rounded center. Idle opacity is clamped `1-progress/0.15`; expanded opacity and scale use distinct open/close thresholds from source. `Loader` is active for the target, receives synthetic calendar content, and fades on readiness. Translation y=4 on hover/target/progress; open/close progress uses 500 ms OutQuint / 250 ms OutCubic, idle width 250 ms OutQuint, target dimension smoothing 350 ms OutQuint only when progress ≥0.85, Loader opacity 150 ms OutCubic. No claim is made for notifications, OSD, media, original focus handoff, single-pill or arbitrary settings. Synthetic calendar has no services or personal data.

Preview host keeps left/center/right explicit, closes prior target before switching, and maps effectivePanel to dashboard/calendar/controlCenter-or-music. A closing callback is ignored while not removing, already open, or active progress remains above 0.001; a pending target is replaced by the latest request. These are **preview policies**, not proof that all callbacks/races are safe. QML tests sample geometry and opacity at 0/.15/.5/.85/1 against source-derived formulas, validate actual center Loader creation/removal, six directed target pairs, real synthetic clock click, reopening while closing, a manually invoked early completion, latest of two pending targets, animation-disable during close, and clock change during animation. Same existing tests cover left/right. The partial implementation is not compared to a runnable original center: geometry/animation source inspection and isolated preview behavior are distinct evidence. Endpoints and selected conditions do not prove identical time trajectories or all races. User reported prior animations fluid; no FPS measurement was performed.

At 320 logical units, expanded center plus 58-wide playing media right pill can overlap because original-style clamping does not guarantee separation. Geometry is checked at 320/640/1280, but this is not multi-monitor validation. Source-style position and alpha masks are kept; no unapproved compact-layout correction. Shadows remain disabled and unvalidated. Captures are rendered Qt 6.12 offscreen/software at 1× with Geist resolved in the fixture; [preview instructions](../../experiments/visual/preview/README.md) identify synthetic assets and states. Stage-14 captures are retained. An initial capture-script validation incorrectly expected the new compact screenshot to have desktop width; that check failed before copying and was corrected to expect 320. No original checkout or graphical session changed. `quickshell_get_qt_type` provided read-only Qt 6.12 NumberAnimation documentation in this session.

Final validation: `python -m unittest discover -s tests -v` passed 9 Python tests; nested differential Qt Quick Test reported 38 passed, 0 failed, 1 skipped (the pre-existing shadow check), and preview Qt Quick Test reported 9 passed, 0 failed, 0 skipped, including setup/cleanup. `experiments/visual/preview/capture.sh` reported 17 passed, 0 failed, 0 skipped. An existing WidgetLoader `enabled` override warning remains. The launcher was smoke-tested offscreen and terminated by its bounded timeout; this does not establish real Wayland rendering.

## Paired center-pill motion

The later [differential fixture](../../tests/qml/tst_island_center.qml) runs
the preserved `IslandCenterPill` beside `IslandCenterPartial` with matched
clock settings, a 760-unit container and a synthetic panel. Notification
and OSD inputs are inactive. Single-pill mode and compact clamping are
outside this fixture.

The fixtures agree on idle width, loader ownership, and the width,
height, radius, centering, vertical translation, panel opacity and scale
at eight progress landmarks in each direction. Open and close sampling
uses 20 ms intervals and a 0.06 normalized progress tolerance. It requires
at least two distinct interior samples in each direction. Interrupted
closing produces no completion callback, a subsequent uninterrupted
close produces one, and clearing the target unloads the panel. The test
waits for the completion signal independently of Qt's near-endpoint
numeric comparison. These results cover the component geometry and
motion under identical host inputs. Host state transitions, transient
motion, raster output and compositor focus remain separate.

## Paired Island host handoff

The [host fixture](../../tests/qml/tst_island_host.qml) loads the pinned
`Modules/Bar/Styles/Island/IslandBar.qml` from the Git object beside the
laboratory's `PreviewScene`. The upstream Item runs its original pills
and AppState against inert inputs and a panel factory with fixed metrics.
Both sides run in one offscreen Qt Test window. The main panel,
notification service, compositor and layer shell are outside this run.

Seven matched cases agree on the initial target, panel identity,
presence of the panel item and settled close. They cover Three-Pill
Dashboard and Calendar, Control and Music preferences, Auto with and
without paused media metadata, and Single-Pill Dashboard.

The rapid Dashboard → Control Center → Calendar sequence demonstrates
different host policies. The original assigns each new target
immediately. During the laboratory's Dashboard exit, Control Center is
queued and then replaced by Calendar. The laboratory opens Calendar
only after exit and never opens the superseded right panel. Both
settle on Calendar and release overlay state after close. This is a
measured Item-level difference, and the laboratory keeps its existing
queue policy.

The isolated complete suite reported 17 Python, 69 differential Qt,
146 integrated Qt and 16 compact Qt passes, zero failures and the
known differential software-shadow skip.

## Compact latest-panel input focus

The [compact fixture](../../tests/compact35/tst_access.qml) opens
Wallpaper in an animated 320-unit Single scene, types a query, and
then requests Launcher and Clipboard during the close. The host
holds one pending target. The fixture observes Clipboard loading
and no intermediate Launcher item.

Clipboard takes focus and receives the Qt keys for `no` in its
local query. After close the scene returns to idle focus. Reopened
Wallpaper has an empty query and receives `r` in its own field.
The test observes no copy or wallpaper intent. In one of three
focused repeats the earlier Wallpaper incubation messages appeared
while the assertions still passed. The result covers isolated Qt
focus, queued routing and teardown in the tested host. Compositor
focus remains separate.

The Qt 6.12.1 offscreen/software compact check reported three
passes in each of three runs. The complete isolated suite reported
19 Python, 163 differential Qt, 148 integrated Qt and 22 compact Qt
passes with zero failures and the known software-shadow skip.
## WidgetLoader warning provenance

The Qt 6.12.1 message `qt.qml.propertyCache.append: Member enabled ...
overrides a member of the base object` names the pinned Minflair
`config/quickshell/Core/Windows/WidgetLoader.qml`. At `d2d47d0`, line 7
inherits `Item`, line 12 declares a second `enabled` property, line 19
uses it in `shouldLoadWindow`, and line 106 uses it to gate the
`AppState` connections. `ShellModules.qml` instantiates the loader in
15 places. The project [differential runner](../../tests/test_appstate_qml.py#L252)
copies the pinned file into temporary imports with inert process and
service types. The [loader tests](../../tests/qml/tst_widgetloader.qml)
instantiate that copy. A search of the experimental QML found no
`WidgetLoader` imports or instances.
[Qt Item.enabled](https://doc.qt.io/qt-6/qml-qtquick-item.html#enabled-prop).

The warning reproduced in the full differential process with the pinned
copy. A second full process renamed the property to `loaderEnabled` and
updated its two guards in the temporary copy. That process passed with no
matching warning. Each process reported 165 Qt passes and one known
software-shadow skip. Isolating the WidgetLoader test file produced five
passes with either copy and did not emit the warning in those two focused
runs. The full-process contrast is the warning evidence.

A separate Qt Item control observed that setting a custom shadow
property false left a child enabled. Setting ordinary `Item.enabled`
false disabled the child. The renamed control is therefore evidence
about property shadowing and the tested loader paths. Changing the
source declaration would require checking downstream use and inherited
input semantics. The original files stayed clean at the pinned revision.
