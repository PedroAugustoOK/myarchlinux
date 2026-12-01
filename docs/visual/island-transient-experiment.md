# Island notification and OSD experiment — stage 22

Experimental Qt Quick preview only: synthetic events, no notification daemon, D-Bus, real audio/brightness state, layer surface or production shell. Minflair source revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6` is pinned. `IslandCenterPill`, `IslandNotifLayer`, `BaseNotifLayer`, `NotificationDelegateContent`, notification icon/progress, `OsdService` and `IslandBar` were inspected. Three source files are preserved byte-for-byte with SHA-256 and GPLv3 provenance in the [laboratory inventory](../../experiments/visual/README.md). The original services are not imported; other original files were inspected read-only.

## Contracts and partial adaptation

`IslandCenterPartial.qml` retains its panel Loader and adds a separate `TransientOverlay` with synthetic notification and OSD state. Source-derived base width interpolates idle→380 for notifications or idle→260 for progress OSD; discrete OSD uses measured row width plus 32 (fallback 175). Notification base height uses measured content height + 12×2 + 4, minimum 36, with radius 20. Panel interpolation remains the final stage. Idle opacity follows the maximum of panel, notification and OSD progress. A notification suppresses OSD; OSD is eligible only with zero center-panel progress. During center-panel expansion notification opacity follows the original 0.35 threshold and is absent at full expansion. As in the source, a panel on a lateral capsule is a separate case; this is not a complete multi-host priority implementation.

The synthetic notification presents app, title, up-to-two-line body, a generic icon and a timeout bar. Stage 22 used a fixed 296-unit hidden measurement; the stage 23 correction measures the actual displayed text height and retains a transparent premeasurement only for source-inspired icon sizing. The extra app line and generic icon differ from the original delegate; see [quality gate](island-visual-quality-gate.md). Two local slots crossfade/scale/translate with 150/350 ms source-derived easing; unlike upstream, the entry does not include its 30 ms stagger. Hover pauses the local remaining-time animation; leaving uses a 350 ms debounce. Defaults are 5500 ms, 1800 ms for Volume/Brightness/Microphone, 10000 ms for Power Menu, and no automatic close for critical items. Synthetic duration overrides have a 250 ms floor. Click, horizontal quarter-width dismissal, upward drag and OutBack snap-back are implemented locally. This is not the original notification locking, daemon, pruning or history mechanism. Crossfade motion was sampled, not compared frame-by-frame with upstream.

Progress OSD uses 260 width, 36 height, icon, clamped level, bar and value; discrete OSD measures title/badge. Local OSD events restart one 1500/2000 ms timer; events hidden behind notifications continue to expire. If still active after notification dismissal they become visible; if expired they do not. The adaptation immediately hides the OSD content when a notification becomes active, avoiding visible overlap during progress transitions; the original allows its OSD progress to animate out. Opening a center panel suppresses OSD and fades the notification rather than closing the panel. Single/Three-Pill changes leave transient state intact; the existing mode reset still applies to expanded panels. Fast/normal animations and disabled-animation fallback are implemented with Qt Behaviors and local cleanup. No global services or new window are created.

The Music correction is restricted to the no-media presentation: zero visual progress and `0:00` for both times while seek is disabled. Stored synthetic position and duration remain intact for valid media. The existing partial Control Center is unchanged.

## Control Center direction — user preference, not an implementation decision

**Superseded stage 22 interpretation:** the earlier proposal described compact entry points and detailed views within one Control Center. The user subsequently clarified that Network, Bluetooth, Audio, Display and Agents are independent panels, not subpages of a single Control Center.

**Clarification, 2026-11-17:** MyArchLinux will favor independent, specialized panels for Network, Bluetooth, Audio, Display and Agents, with shared presentation infrastructure and without requiring a comprehensive plugin architecture. Presentation, theme, reusable elements, opening/closing contracts and future services may be shared; internal layouts, dimensions, particular animations and navigation need not be. This is a confirmed design direction, not approval to implement production runtime or services. The existing Minflair-derived Control Center remains provisional and frozen for visual refinement. No Omarchy code or assets were copied. The evidence and exact upstream revision are recorded in the [quality gate](island-visual-quality-gate.md).

## Evidence and reproduction

`python -m unittest discover -s tests -v` uses isolated Qt Quick Test. Tests cover geometry, single/three modes, priority, hover and timer, critical notification, rapid replacement, A/B intermediate opacity, horizontal and vertical gestures, snap-back, sequential OSD timer restart, clamping, panel suppression, disabled-animation cleanup, destruction and no-media music values. Event handling is synthetic; the original full daemon and exact raster or temporal motion were not compared. Source-derived geometry is verified at tested points, not universal visual fidelity. Qt's existing offscreen shadow limitation remains separate.

`experiments/visual/preview/capture-transient.sh` uses a fresh temporary HOME/XDG, nonexistent D-Bus, Qt 6.12 offscreen/software, 1× scale, Geist and a synthetic 1280×720 scene. PNG dimensions and visible content are checked before publication. Captures include [short notification](../../experiments/visual/preview/references/notification-short.png), [long](../../experiments/visual/preview/references/notification-long.png), [critical](../../experiments/visual/preview/references/notification-critical.png), [replacement](../../experiments/visual/preview/references/notification-replacement.png), [hover](../../experiments/visual/preview/references/notification-hover.png), [Single](../../experiments/visual/preview/references/notification-single.png), [volume](../../experiments/visual/preview/references/osd-volume.png), [muted](../../experiments/visual/preview/references/osd-muted.png), [microphone](../../experiments/visual/preview/references/osd-microphone.png), [brightness](../../experiments/visual/preview/references/osd-brightness.png), [Caps Lock](../../experiments/visual/preview/references/osd-caps.png), [touchpad](../../experiments/visual/preview/references/osd-touchpad.png) and [Single OSD](../../experiments/visual/preview/references/osd-single.png). The [intermediate replacement](../../experiments/visual/preview/references/notification-transition.png) is a timed approximately 60 ms exploratory sample, not a deterministic temporal baseline. Prior images are preserved in `references/stage21/`.

Final verification: nine Python tests passed. Nested original/differential Qt tests reported 47 passed, zero failed and one skipped for the existing software-shadow precondition; integrated preview tests reported 26 passed, zero failed and zero skipped. The existing synthetic WidgetLoader `enabled` override warning remains. The transient capture runner reported 16 passes including setup/cleanup; the existing preview capture runner reported 26 and the music/control capture runner 15 passes. [No player](../../experiments/visual/preview/references/music-none.png) and [configured player without media](../../experiments/visual/preview/references/music-empty.png) show the corrected zero progress and times. These results do not establish full original raster or temporal fidelity.

## V23-06 replacement motion

At the pinned Minflair revision, the preserved [BaseNotifLayer](../../experiments/visual/original/BaseNotifLayer.qml#L365)
uses a fast outgoing animation, a pause of one fifth of that duration, and a
slow incoming animation. The roles apply in both directions. The earlier
laboratory assigned durations to slot A and slot B, which reversed the timing
on every second replacement and omitted the incoming pause.

The laboratory now uses role-based 150 ms outgoing and 350 ms incoming motion
with a 30 ms incoming pause. The outgoing slot moves up and shrinks to 0.98
scale. New content enters from 4 logical units below at 0.98 scale. For rapid
replacements, the laboratory keeps the more visible slot on screen and reuses
the incoming slot when appropriate. This interruption policy is a local
choice. Disabling animations settles both slots immediately.

The integrated fixture checks the configured pause, the initial and final
states, and an overlapping sample in each direction. It also checks a
replacement before the incoming slot becomes visible and disabling motion
during an active replacement. The existing gesture, popup/OSD
priority and overflow checks still govern those behaviors. Body presentation,
compositor effects and matched frame-by-frame comparison remain outside this
result. V23-06 is partially resolved.

Qt 6.12 offscreen/software reported 4 focused passes and 16 capture passes
in a disposable export. The full suite reported 17 Python, 47 differential
Qt, 141 integrated Qt and 16 compact Qt passes with zero failures and the known
differential software-shadow skip.

### Replacement height during the pause

A follow-up isolated test reproduced a 52-to-82-unit target-height jump.
Explicitly hiding the incoming slot suppressed its geometry measurement
until fade-in. The slot now remains in the layout at zero opacity. Qt layout
polish resolves its text widths and wrapped height before the transition
starts. The regression assertion failed before the correction and now
requires the long message's target height to be available during the pause
and stable through the fade. The focused transition and notification geometry
suites passed, and the disposable capture fixture still reported 16 passes.

## V23-06 synthetic urgency markers

At the pinned Minflair revision, `NotificationIcon.qml:11–38` selects an
urgency mark when no application icon or image is supplied.
[`NotificationDelegateContent.qml`](../../experiments/visual/original/NotificationDelegateContent.qml#L88)
allocates that mark 16 logical units and aligns it to the top with a
2-unit inset. The earlier lab used a square tile derived from text
height. The synthetic overlay now uses the fixed geometry with two
project-drawn Canvas marks for normal and critical examples. The app label
and actual-width text measurement remain, while the hidden estimate used
only for the old tile was removed. Source sizes are matched for the
no-application-image case. The glyph shapes are local substitutes.

The focused geometry fixture at Qt 6.12 offscreen/software reported eight
passes, including the two rendered signatures, stable 16-unit geometry,
long text, alternate font, incoming replacement and overflow controls.
The disposable capture run reported sixteen passes. V23-06 remains partial
for matched body raster, application artwork and reference motion samples.

## Matched notification text evidence

The private Wayland probe loads the preserved `NotificationDelegateContent`
and the adapted `NotificationBody` under the same light and muted colors.
The fixture supplies fixed icon and progress geometry and leaves the app
label and artwork empty. The two components are measured at widths 356
and 256 with short text and with a one-line elided title and two-line
elided body.

The fixture checks the resolved Geist font (12 for the title and 10 for
the body), weight, elision, line counts, and measured extent within
0.5 units. It requires visible ink on both sides and compares red and
alpha channel samples within one 8-bit value. Qt 6.12 reported twelve
passes each on private CPU-backed OpenGL and Vulkan, with zero failures
or skips. Run `python experiments/visual/preview/audit-wayland/probe.py`.
Application labels, artwork, and original notification trajectories remain
outside this comparison.

## Paired replacement trajectories

The [timing test](../../tests/qml/tst_notification_motion.qml) drives the
preserved `BaseNotifLayer` and adapted `TransientOverlay` with the same
three synthetic messages. The reference receives a single-item in-memory
list and a geometry-only body placeholder. Hover, services and artwork
are outside the test. The reference uses the source duration factor of
one, giving 150 ms outgoing, a 30 ms incoming pause and 350 ms incoming.

Twenty samples at 20 ms intervals cover each direction. Opacity agrees
within 0.09, scale within 0.004 and outgoing vertical translation within
0.45 units. The test requires at least two usable intermediate samples of
each track and exact settled endpoints. For A to B, the incoming
translation also agrees within 0.45 units. For B to A, the trajectories
have the same magnitude within that tolerance and opposite signs. The
reference reuses slot A at its prior exit position four units above, while
the laboratory resets the incoming slot four units below in both
directions. The laboratory retains its consistent entrance direction and
its separately tested burst replacement policy.

V23-06 remains partial for application artwork and the extra application
line. The comparison measures slot properties under equal timing inputs.

## Application label layout evidence

The private probe gives the preserved delegate and the lab the same
fictional application name, title and two-line body. The original
exposes the app in its parsed data and paints the title and body. The
lab paints the application name as a distinct 9-unit Geist line.

At body widths 356 and 256 the extra line added exactly 12 logical
units to the measured body height. The wide name fit on one line and
the deliberately long compact name elided. The body retained its
allocated width and two lines. Tests verified text bounds, visible
label ink and the original height after removing the label. The lab
keeps the application line as an intentional visual difference.

The private Qt 6.12 CPU-backed OpenGL and Vulkan suites each reported
fourteen passes, zero failures and zero skips. Application artwork is
outside these samples.

## Private notification artwork reference

The [preserved source](../../experiments/visual/original/NotificationIcon.qml)
is loaded as a dependency of the original delegate under the private
Wayland probe. SVG placeholders keep geometry inert. The image is the
project-generated portrait already used in the Music fixture.

In the matched Geist inputs, a one-line body at width 356 allocated a
29-unit square and a two-line body at width 256 allocated 42 units.
Both match the delegate's measured title/body height rounded to an
integer. The image uses an aspect-preserving, left-aligned crop and
an 8-unit corner mask. Private CPU OpenGL and Vulkan both showed image
content at the center, matching an unmasked crop control within five
8-bit values per channel, and a background-colored corner where the
control remained colored. Clearing the image restored the 16-unit
urgency mark, 2-unit top inset and an unloaded image.

The reference hash check passed. Each backend reported sixteen passes
with zero failures or skips. The no-art fixture explicitly supplies a
false image field because the preserved source's boolean binding
otherwise receives undefined from an incomplete synthetic record.
This is a source artwork result. A laboratory artwork state and
application-owned assets remain outside the measured cases.

## Synthetic artwork replacement demo

The existing **B** replacement demo now requests one project-generated
image through its synthetic message record. The lab allocates a
42-unit square for this two-line example, applies an 8-unit corner
mask and uses the source's left-aligned aspect crop. The fixed
allocation avoids coupling the artwork width to the same layout that
wraps its text. The regular urgency and critical examples retain their
16-unit marks. On the software backend a rounded gradient stand-in
occupies the same artwork box.

The private probe drove the real demo route at 320 scene units and
verified loaded artwork, image ink, clipped corners and return to the
critical mark. Qt 6.12 CPU OpenGL and Vulkan each reported seventeen
passes with zero failures or skips. The integrated software fixture
checked 320 and 1280 scene units, visible stand-in pixels, two body
lines, text bounds and the timer track.

The original's variable artwork size remains documented above. The
demonstration uses one selected geometry and one bundled asset.

The isolated complete suite reported 17 Python, 73 differential Qt,
148 integrated Qt and 16 compact Qt passes, zero failures and the known
differential software-shadow skip. The disposable transient capture
reported sixteen passes.

## Paired OSD capsule trajectories

The progress OSD fixture also samples the whole capsule with
notifications inactive. Entry and exit have multiple 20 ms interior
samples. Original and lab progress agree within 0.08 and content
opacity within 0.10. Both widths follow the same idle-to-260
interpolation, with matched height and radius, and return to their
common idle width. The laboratory additionally settles at idle width
and zero opacity when reduced motion is selected during an exit.

This fixture compares the capsule in an inert Qt test window. The
earlier progress-track measurement addresses the fill independently.

The isolated complete suite reported 19 Python, 109 differential Qt,
148 integrated Qt and 16 compact Qt passes with zero failures
and the known differential software-shadow skip.

## Paired progress OSD

The [paired center fixture](../../tests/qml/tst_island_center.qml)
drives the original and local progress OSD with the same inert
values. At a settled capsule it matches the 260 × 36 box, the 14-unit
mark, the 5-unit track, the 9-unit value text and the foreground,
secondary and muted roles. The mark artwork remains local. The
150 ms OutQuad fill comparison samples both sides at 20 ms
intervals in a fixed track, with a 0.16 normalized tolerance and
multiple interior samples.

Switching off motion during the preview's fill originally left it
between the old and new level. The fill now stops and applies its
target width immediately. The muted capture's original bright-ink
threshold missed the source-derived muted color. Its check now
requires rendered glyph ink above the local capsule background.

Qt 6.12 offscreen/software reported 100 differential passes with
the known shadow skip, six focused integrated passes, three compact
passes and sixteen disposable capture passes, with zero failures.

## Paired discrete OSD

With the same short labels, the preserved center and lab measure
160 units for the Caps Lock example and 158 for the muted Touchpad
example, both 36 units high. They agree on the 14-unit mark
allocation, 18-unit badge, border, and resolved title and value
weights and colors. The laboratory retains locally drawn content
and bounds long labels instead of enlarging the capsule.

The compact regression includes long title and value inputs at 320
units in both modes. It requires elision, disjoint title and badge
bounds and an in-viewport capsule. The disposable muted Touchpad
capture verifies actual badge ink against its local background.

The isolated complete suite reported 17 Python, 102 differential Qt,
148 integrated Qt and 16 compact Qt passes with zero failures and the
known differential software-shadow skip. The disposable transient
capture reported sixteen passes.

## Paired transient hover timing

The [paired transient fixture](../../tests/qml/tst_notification_motion.qml)
uses actual pointer motion and a fake source notification with a
fixed remaining progress of 0.42. Entering the source hover area
locks the fixture once. A 200 ms sample after leave is still held.
When the 350 ms debounce expires the source unlocks once and reloads
the supplied remaining progress.

The lab holds the actual local countdown ratio and its timer fill
under the pointer and through the same leave debounce. The ratio
begins decreasing again after the hold clears. The source takes its
remaining ratio from the inert provider. The lab resumes its own
countdown. This covers equivalent hover timing controls and their
different time inputs in the synthetic fixture.

The Qt 6.12.1 offscreen/software transient fixture reported four
focused passes. The complete isolated suite reported 19 Python,
161 differential Qt, 148 integrated Qt and 18 compact Qt passes
with zero failures and the known software-shadow skip.

## Paired transient horizontal drag

The [paired fixture](../../tests/qml/tst_notification_motion.qml)
uses 380-unit notifications and actual Qt press, move and release
events. A 60-unit gesture moves both notifications below their
95-unit quarter-width threshold. Both return to zero displacement
and keep the active notification when released. A 150-unit gesture
moves both beyond the threshold. The source removes its inert
entry once, and the lab finishes its dismissal and resets offset.

The comparisons cover held displacement bands and settled states.
The source uses a DragHandler and its in-memory removal collaborator.
The lab uses its local MouseArea and removal timer. Vertical gestures
and frame-by-frame snap-back equivalence lie outside the sample.

The Qt 6.12.1 offscreen/software focused drag test reported three
passes. The complete isolated suite reported 19 Python, 162
differential Qt, 148 integrated Qt and 18 compact Qt passes, zero
failures and the known software-shadow skip.

## Paired transient upward drag

The [paired fixture](../../tests/qml/tst_notification_motion.qml)
presses at y=58 and moves to y=18 through two Qt move events,
remaining inside each 380-unit notification. The 40-unit upward
gesture crosses the declared vertical threshold.

The reference stays hover-locked. It shows no horizontal offset,
initiates no removal and retains its inert entry after release.
The lab begins removal while the button is held and finishes
dismissal after release, also with zero horizontal offset. The
reference DragHandler routes through the hover guard, and the lab
MouseArea calls its local dismissal path. This difference is recorded
for visual and interaction review.

The focused Qt 6.12.1 offscreen/software gesture reported three
passes. The complete isolated suite reported 19 Python, 163
differential Qt, 148 integrated Qt and 18 compact Qt passes with
zero failures and the known software-shadow skip.
