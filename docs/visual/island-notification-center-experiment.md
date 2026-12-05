# Experimental Island notification history — stage 25

The history center is a separate synthetic panel from transient popups and OSD. The Minflair reference is revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. Unmodified `NotificationCenter.qml`, `NotificationGroupDelegate.qml` and `NotificationItemDelegate.qml` are preserved under `experiments/visual/original/` with paths, GPLv3 notice and SHA-256 in the [laboratory provenance](../../experiments/visual/README.md); their hashes are checked in the test suite. NotificationIcon and NotificationUtils were inspected, not copied. No source icons, images, fonts or real services were imported.

The original uses 400×450 content, 16 layout spacing, header, a clipped scrolling history and empty state. It groups normalized application names in first-occurrence order, assigns empty names to Other, and chooses the latest timestamp. The adapted local version preserves these contracts and uses its own icon/text substitutes and simple deterministic relative-time formatting. It presents individual and grouped cards, a synthetic mute toggle, group expansion, per-item/group removal, and a clear-all exit. Expansion is OutQuint at 250 ms; item removal and list clear have bounded timers, with immediate completion when animations are disabled. Clear captures the IDs present at initiation so a new unique ID is not erased; closing during clearing completes that captured operation. Fixture IDs are expected to be unique.

The Island host loads `notificationsCenter` via the existing Loader; content-derived 400×450 plus 16 padding each side gives 432×482 and radius 32. Both modes use the same component. Explicit mapping now returns null for unknown panels, and invalid requests are rejected before mutating the controller. At a 320-unit viewport the original-width expanded center exceeds the viewport; no unapproved compact policy was invented. `Y` toggles the center.

## Fidelity and known limits

This is a **partial source-derived visual adaptation**, not an exact original raster or a notification daemon. Icons and the empty-state symbol are laboratory substitutes. Group chevron rotation, fully faithful individual delete translation, original detailed notification-image/urgency treatments, complete time wording, and exact original cross-animation timing remain pending. The list uses ListView; expanded groups instantiate their remaining entries with a Repeater, so very large single groups are not fully virtualized. Large histories, all click targets, scroll interactions, every interruption and all original/adapted rendering combinations are not yet exhaustively validated. No claim of full animation, text-bound or raster equivalence is made. Popup/OSD and history have independent data, and no real notification history, DND, D-Bus session or network is accessed.

## Captures

`experiments/visual/preview/capture-notification-center.sh` makes fresh QML captures in a temporary directory, validates PNG dimensions and positive rendered content, then publishes them. Qt 6.12, offscreen/software, scale 1, Geist, laboratory dark palette, 1280×720 scene; all history and time are synthetic. Captures: [groups](../../experiments/visual/preview/references/history-center-groups.png), [empty](../../experiments/visual/preview/references/history-center-empty.png), [expanded](../../experiments/visual/preview/references/history-center-expanded.png), [mute](../../experiments/visual/preview/references/history-center-mute.png), [Single](../../experiments/visual/preview/references/history-center-single.png). Unscaled 448×498 detail regions: [groups](../../experiments/visual/preview/references/detail-history-center-groups.png), [empty](../../experiments/visual/preview/references/detail-history-center-empty.png), [expanded](../../experiments/visual/preview/references/detail-history-center-expanded.png). The expanded image intentionally shows clipping of the lower list entry at the scroll viewport; the list is meant to scroll. These captures do not establish source-equivalent pixel fidelity.

## Verification

Initial baseline at `c6473b868ce00e27ab787a70a74b9e224320120e`: 9 Python tests passed, nested differential 47 passed and one software-shadow skip, preview 33 passed; the existing `WidgetLoader` property warning remained. The final `python -m unittest discover -s tests -v` was run with isolated Qt offscreen/software and the capture pipeline was run separately. Final result: 9 Python tests passed; the nested differential suite had 47 passes and one unchanged shadow skip, and preview had 39 passes with no failures or skips. The known WidgetLoader `enabled` override warning remains. The capture suite had 7 passes with no failures or skips. A skip is not a shadow pass. The graphical capture tests contain positive pixel checks but do not constitute OCR, complete bounds proof or original raster comparison.

## Stage 43 — notification symbols

The historical icon description above predates the independently drawn 48-unit empty bell and 12-unit bell/bell-off and trash header icons. Visible action labels, native accessible names, control sizes, history model, ID snapshot, animations and compact policy remain. The [Stage 43 icon assessment](island-icon-fidelity.md#stage-43--notification-center-symbols) records source and asset evidence, before/after captures, interaction tests and limits. This does not modify transient notifications or connect a notification daemon.

## Stage 44 — navigation marks and accessible actions

Group and individual close marks and the group chevron use the small project-drawn `NavigationIcon`; existing event handlers, removal timing and history semantics are unchanged. The clear button now exposes its enabled state at the accessible item and both header actions handle native accessible press; this was tested at QML signal/property level, not with an assistive client. See [Stage 44](island-icon-fidelity.md#stage-44--navigation-and-menu-marks).

## Paired notification-history text roles

The [paired fixture](../../tests/qml/tst_notification_history.qml)
loads the preserved [NotificationCenter](../../experiments/visual/original/NotificationCenter.qml)
at the pinned revision. It uses an in-memory history and inert button,
icon and group-delegate substitutes. Both sides receive the same zero,
one and two synthetic entries at 400- and 260-unit panel allocations.
The original fixture's count caption first exposed an 11-versus-10
unit mismatch in the laboratory.

The lab heading remains bold at 16 units. The count and empty-state
detail use 10-unit Geist and 40% foreground. The empty-state title
uses 12-unit bold Geist. The fixture checks settled empty visibility,
matching labels, family, weight and size, text bounds within the lab
panel, and peak red-channel ink within two 8-bit values on the shared
background. The existing project bell and action surfaces retain their
own rendering. The inert collaborators limit the comparison to the
heading, count and empty-state text and their local bounds. The
clear transition and group delegate visuals have separate contracts.

Qt 6.12.1 offscreen/software reported four focused passes. The
complete isolated suite reported 19 Python, 120 differential Qt,
148 integrated Qt and 16 compact Qt passes, zero failures and the
known software-shadow skip. Seven disposable capture checks passed
and produced five scene PNGs and three detail PNGs.

## Paired notification-history empty fade

The preserved [empty-state behavior](../../experiments/visual/original/NotificationCenter.qml#L221)
uses the normal 250 ms duration and OutCubic. The [lab panel](../../experiments/visual/preview/panels/NotificationCenter.qml)
already uses those settings. The [paired fixture](../../tests/qml/tst_notification_history.qml)
updates the same zero- or one-item synthetic history in a 260-unit
allocation. It samples opacity every 16 ms and compares the two
sides within 0.08, with at least two changing interior samples.
Both show and hide converge on the same opacity and visibility.
Replacing the entry with an empty history while fading out reverses
toward visible from the sampled opacity.

With lab animations disabled before each input change, the empty
presentation reaches each endpoint immediately. These samples use
inert group collaborators and cover input-driven empty presentation.
Clear-all, desktop presentation and other history motion have
separate contracts.

Five focused Qt 6.12.1 offscreen/software runs passed. The complete
isolated suite reported 19 Python, 122 differential Qt, 148 integrated
Qt and 16 compact Qt passes with zero failures and the known
software-shadow skip.

## Paired notification-history clear-all motion

The [paired history fixture](../../tests/qml/tst_notification_history.qml)
starts both clear-all presentations at 260 units with two fictional
entries. Five 16 ms samples compare content scale within 0.015.
The reference fades with OutQuad and the lab with OutCubic. An
interior sample shows the lab at least 0.05 more transparent. The
reference x stays within 0.5 units of zero; the lab moves right
by more than 12 units during the sample.

The source header immediately shows `All caught up`. The lab
shows its live count through the transition. A third entry arrives
before completion. The source sends one clear-history call to the
inert collaborator, which holds all three records at that moment.
The lab removes the two captured IDs, keeps the arrival, and restores
the visible list at full opacity with a one-item count. This documents
the synthetic snapshot policy. The test exercises no notification daemon.

Five focused Qt 6.12.1 offscreen/software history runs passed. The
complete isolated suite reported 19 Python, 159 differential Qt,
148 integrated Qt and 18 compact Qt passes with zero failures and
the known software-shadow skip.

## Compact history header keyboard controls

The laboratory header exposes Mute and Clear All in the Tab sequence.
Space and Enter invoke the existing active action, and reverse Tab
returns to the previous action. A border identifies keyboard focus.
When a focused Clear All action starts clearing, focus returns to Mute.
The empty history disables Clear All and removes it from the Tab sequence.

The [compact Qt test](../../tests/compact35/tst_access.qml) exercises both
host routes at a 320 × 720 logical window size. It verifies mute changes,
focus order, in-bounds actions and focus restoration after clear. During
an animated keyboard clear, a synthetic arrival survives while the
previous entries are removed. The existing clear snapshot and its 180 ms
interval remain in effect. The focused cases passed at scales 1, 1.25,
1.5 and 2. The pre-change control failed the Tab assertion for Mute.

## Paired group chevron rotation

The pinned [group delegate](../../experiments/visual/original/NotificationGroupDelegate.qml#L204)
rotates its down chevron from 0° to 180° when expanded and back to 0° when
collapsed. The template uses `Constants.animNormal` with OutQuint easing.
At Minflair `d2d47d0`, that duration is 250 ms at its default motion factor.
The laboratory rotates its own navigation mark and applies these endpoints
immediately when laboratory animations are disabled.

The [paired test](../../tests/qml/tst_notification_history.qml) instantiates
the unmodified source group with inert icon, child-item and utility
collaborators. Both groups receive two notifications from the same fictional
application. In the pre-change control, the source reached an intermediate
angle while the lab's rotation property stayed at 0°. In five focused
offscreen/software runs after the change, each direction yielded 13–14
changing intermediate source samples and matching laboratory angles at
the sampled points. The endpoints were verified in both directions and
with laboratory animations disabled. This scope is rotation of the local
mark. Source glyph raster and group layout have separate evidence.

## Paired notification group child clipping

The [Minflair group at `d2d47d0`](../../experiments/visual/original/NotificationGroupDelegate.qml#L232)
animates the height of a clipped wrapper from zero to the rest column's
implicit height. Each child is preceded by a one-unit divider. The
[laboratory group](../../experiments/visual/preview/panels/NotificationGroup.qml#L89)
also animates a clipped wrapper. Its first child starts at the wrapper
origin. Both use OutQuint easing with a 250 ms duration in this fixture.

The [paired Qt case](../../tests/qml/tst_notification_history.qml)
uses a 260-unit group width and two fictional notifications from one
application. The source uses QObject-backed entries so the delegate's
identity comparison excludes the latest entry from the clipped region.
The first probe with plain JavaScript objects produced two source children.
The corrected fixture asserts the child ID before measurement and sets
the inert source child's height to the measured laboratory height. The
height exposed by the wrapper is computed from the child's bounds in
wrapper coordinates. The test checks intermediate exposure in both
directions, settled wrapper heights and effective QML visibility.

Five focused runs with Qt 6.12.1 offscreen and software rendering agreed
on a 98-unit child, a 99-unit expanded source clip and a 98-unit expanded
laboratory clip. The extra unit is the source divider. Both clips
settled at zero on collapse, with both children still effectively
`visible` in QML. At the sampled points, the five runs showed 14
simultaneous partial exposures while opening and 8–9 while closing. The
largest differences in exposed child height were 0.71 logical unit
while opening and 0.99 while closing, rounded up to two decimal places.
The largest sampled wrapper-height gap was one unit.

The complete differential suite reproduced the endpoints and yielded
14 opening and 8 closing partial samples. Its largest opening gap was
11.99 units for the wrapper height and 12.99 units for the exposed
child height, rounded up. The closing gaps were below one unit.
The sampler reads both sides after the same wait and does not track
the first rendered frame of each animation. Their start phase is a
possible contributor to the larger opening gap. The measurements do
not establish its cause.

These measurements cover bounds and clipping geometry for one child.
Rendered pixels, input during movement and reversal before settling
remain outside this case.

### Reveal timing and fixture layout

The follow-up records the source and laboratory `heightChanged` events
and both toggle times on the fixture's shared millisecond clock.
The previous differential outlier reproduced at 13.96 logical units of
opening exposure gap. In that trace both first height changes had the
same timestamp, but the source wrapper first reported 10.38 units and
the laboratory reported 26.08. Aligning at first movement therefore
preserved the 16.70-unit difference in first exposed height, after
accounting for the source divider.

Before adding a layout wait, the fixture's source row already measured
98 units before the toggle but its enclosing column still reported
39, the stub row's initial 38 plus its divider. The laboratory column
already reported 98. Opening at that point allowed the source target
to change as the positioner recalculated. A focused run including the
other notification-history tests reached a 34.81-unit opening exposure
gap with that setup. The [test now waits for both columns](../../tests/qml/tst_notification_history.qml#L376)
to report their expected heights of 99 and 98 before toggling.

The repeated cases compare samples on the shared trigger clock and
review the time and exposed height of each wrapper's first movement.
After the layout wait, five isolated clipping runs and five full
notification-history runs reached the same endpoints. Their largest
opening exposure gap was 0.84 logical units and their largest closing
gap was 0.99, rounded up. The opening's first changes were delivered
in the same recorded millisecond for both wrappers in all ten runs.
The complete differential run with the layout wait measured an opening
exposure gap of 0.68 and a closing gap of 0.99, rounded up, with a
shared first height-change timestamp in each direction.
Normalizing each wrapper's height by its own endpoint and inverting the
declared 250 ms OutQuint easing gave equal progress times for the paired
interior height-change events to 0.001 ms in those runs. That precision
describes the calculation from the recorded heights.

The values describe QML property change delivery with millisecond
precision. They do not timestamp rendered frames, and interpolating
between events on an easing curve adds error near the steep beginning
of the transition.

### Reversing a partially exposed child

The [reversal cases](../../tests/qml/tst_notification_history.qml)
reuse the settled 260-unit fixture with one 98-unit child. They reverse
the current movement while both wrappers expose between 20% and 90% of
that child. Each wrapper preserves its own instantaneous height through
the second toggle. Its subsequent sampled heights move monotonically
towards the new endpoint.

Across five focused notification-history runs, reversing an opening
began at source wrapper heights 59.53–65.74 logical units and produced
7–8 simultaneous partial samples on the way to zero exposure.
Reversing a closing began at heights 30.85–65.25 and produced 14
simultaneous partial samples before the full 98-unit row was exposed.
The largest sampled difference in child exposure was 0.99 logical
unit while reversing to closed and 0.57 while reversing to open,
rounded up. The complete differential run confirmed continuity and
recorded respective exposure gaps of 0.99 and 0.43. These cases
describe the programmatic toggles and geometric clipping of one
synthetic child.

## Individual notification removal

The pinned [item delegate](../../experiments/visual/original/NotificationItemDelegate.qml)
and the [laboratory item](../../experiments/visual/preview/panels/NotificationItem.qml)
received one synthetic 260-unit entry in an offscreen Qt 6.12.1 fixture.
The source used its existing delete request and the lab used its remove
request in the same frame. The fixture recorded property values and
synthetic notification ID callbacks every approximately 16 ms. Source
icons, text helpers and callbacks were inert. Five independent runs
completed with one callback per item.

- The source declares a local x target of 36 for the anchored content.
  Its local x remained 0 in all samples. Both scaled to 0.94, with the
  source scaling its content and the lab scaling its outer item.
- At sampled times 83–85 ms after the request, the source retained
  14–15% of its initial height and 21–22% opacity. The lab retained
  17–18% of its height and 55–56% opacity. The first observed completion
  samples were 268–274 ms for the source and 185–201 ms for the lab.
- The source declares a 180 ms InOutCubic height branch during deletion.
  A disposable diagnostic copy set that branch's duration and easing
  before starting deletion. The original fixture's callback first
  appeared at 273 ms in that control run and the preconfigured copy's
  callback at 186 ms. This confirms that the property values before the
  deletion affect the observed transition. The source file remains
  preserved at `d2d47d0`.

The laboratory body expands an item and the close mark dismisses it. A
second body click could previously expand an item while its removal timer
was running. The [pointer regression](../../tests/preview/tst_notification_center.qml)
reproduced the click and now verifies expansion before removal, blocked
input during removal, and completion for the intended entry only. The
laboratory's existing remove timer and motion remained in use.

## Compact notification group keyboard toggle

Tab reaches the header of an instantiated grouped notification. When the
header is clipped, its ListView brings the group into view. A focus border
identifies the header. Enter and Space use the same expand and collapse
action as a pointer click, preserving the synthetic history IDs.
[Qt ListView positioning](https://doc.qt.io/qt-6/qml-qtquick-listview.html#positionViewAtIndex-method).

The [compact Qt test](../../tests/compact35/tst_access.qml) starts with the
first group partially clipped in both 320-unit host routes. It verifies
Tab, restored header bounds, Enter, Space, retained focus and the chevron
endpoints with motion disabled. The earlier control failed the Tab check.
The changed fixture passed at scale factors 1, 1.25, 1.5 and 2. The sampled
scope covers expansion of a loaded group. Individual dismissal and
full-list keyboard traversal retain separate scope.

## Compact keyboard access to grouped notifications

The [compact case](../../tests/compact35/tst_access.qml) uses actual Qt
key events in both preview routes at 320 × 360 logical units. The
pre-change control failed when Tab tried to reach the first child of
an expanded group. During development, the same low window also
exposed the history panel's fixed height. Its list viewport exceeded
the visible space, so a focused child could be inside the list but
outside the scene.

The [history host](../../experiments/visual/preview/PreviewScene.qml)
caps the notification panel to its available height. In the
[history group](../../experiments/visual/preview/panels/NotificationGroup.qml),
a child participates in the Tab sequence once its header area is
exposed by the clip. Keyboard focus shows an accent border and
the list scrolls to reveal the focused row. Enter and Space toggle
the child's own body. Collapsing the group returns focus to its
header if a child had focus.

The fixture checks three children in order, including one initially
below the viewport. It verifies skipping the collapsed children,
keyboard expansion and collapse of the body, focus restoration during an
animated group collapse, and the pointer toggle after reopening.
Notification IDs were preserved. The focused case passed at
offscreen scale factors 1, 1.25, 1.5 and 2 on Qt 6.12.1 with software
rendering.

### Focus during history viewport resize

A [separate compact case](../../tests/compact35/tst_access.qml) focuses
the last child in a group at 640 × 720. Before the change, shrinking
the window to 360 units high left that child focused but outside
the visible list. Handling viewport size alone corrected height
shrink but could still leave the bottom of the focused row clipped
when narrower text wrapped after the list changed size.

The [history list](../../experiments/visual/preview/panels/NotificationCenter.qml)
reuses its focus reveal after list geometry changes and after the
focused row changes height or position. The request runs after the
current group of QML changes and checks the item's active focus.
The compact case checks a resize to 360 units high, width reduction
to 320 with a longer expanded body, and a return to 720 units high.
It checks full row bounds after reflow and actual Space activation.
Once Mute has focus, resizing leaves the list at its starting position.
Both host routes passed at scale factors 1, 1.25, 1.5 and 2 with Qt
6.12.1 offscreen/software.

### Keyboard dismissal of a grouped notification

Delete on a focused child now uses the same synthetic removal action
as its close mark. The [pre-change control](../../tests/compact35/tst_access.qml)
showed that Delete left the child in its original state. During an
animated removal, focus moves to the group header. When the history
regroups, focus returns to the rebuilt header if the group still has
multiple notifications. If the remaining notification becomes a
standalone row, Mute receives focus. Moving focus to Mute before the
timer completes leaves it there.

The compact case verifies two animated removals and one immediate
removal, a second Delete while the first removal is in progress,
and the remaining synthetic IDs after each operation. It passed in
both routes at scale factors 1, 1.25, 1.5 and 2 on Qt 6.12.1
offscreen/software.

### Pending removals across regrouping

The [integrated cases](../../tests/preview/tst_notification_center.qml)
reproduced incomplete removal in two situations. Two close marks
accepted before their animations settled left a requested entry
behind. An arrival in the same app could rebuild the current
notification delegate and drop its pending removal.

The [history panel](../../experiments/visual/preview/panels/NotificationCenter.qml)
now keeps the 180 ms item removal timers by notification ID. Rows use
the panel's pending IDs to animate and suppress repeated input. The
operation completes against the live synthetic history after a
regrouping. Disabling motion finishes all pending removals immediately,
and panel teardown applies the captured IDs. A newly arrived ID survives.

The focused Qt 6.12.1 offscreen/software cases passed for overlapping
pointer dismissals, an arrival during removal, the immediate
reduced-motion path and panel teardown. The existing pointer guard
also passed.
