# Island dashboard experiment — stage 19

This is an experimental visual composition, not a GitHub client, update manager or production shell. The pinned Minflair revision is `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. `Dashboard.qml` is a SidebarWindow wrapper; `IslandComponents.qml:102–107` loads `DashboardContent` directly. The original `DashboardContent.qml` GridLayout is retained as a separately modified derivative: horizontal two columns, 14 spacing, 280-wide profile, 420-wide contribution card and height derived from the larger column. The original source and hashes of it and `TypewriterText.qml` are preserved in the [laboratory inventory](../../experiments/visual/README.md); GPLv3 provenance and notices remain applicable. No external assets or fonts were copied.

## Visual adaptation and limits

`preview/dashboard/DashboardContent.qml` keeps the source layout and replaces its four service-coupled child widgets with small lab-owned partial visual components. The left card includes a synthetic vector avatar, fictional name, username, biography, four statistics and a featured repository. Hover scales the avatar and repository. The right column includes a deterministic 364-cell grid (seven rows, 11×11 cells, 3 spacing, five levels and horizontal Flickable), a synthetic updates card with current/available/checking/updating properties, and a clickable two-quote card with fictitious text. The updates button changes only synthetic state. Adapted TypewriterText preserves the original timer-based text progression, replacing theme/text dependencies with explicit lab inputs; disabling animations completes the text and stops its timer. No requests, player operations, system updates or external links are executed.

This is a **partial visual implementation**, not a source-preserved copy of GithubWidget, GithubContributionsWidget, UpdatesCard or QuoteWidget. It does not reproduce the original SVG icons, avatar image mask/loading animation, contribution edge gradients or all hover/opacity/button/rotation behaviors. Colors and some internal dimensions are controlled lab approximations, and no rendered original dashboard is available for pixel comparison. Source layout, selected dimensions and tested behavior are evidence; full visual fidelity, all source states and performance remain unverified. No measured FPS is claimed.

## Integration

For dashboard only, Island metrics use the loaded component's implicit width and height plus 16 padding on each side; other panel fixtures remain 192×122. With this dataset the dashboard width is 714 and expanded width 746 logical units; height depends on the larger column. Before Loader readiness the fallback is 24×36, matching the source's formula, and recalculation occurs when the item loads. Existing pill Behaviors are unchanged; temporal equivalence and any brief size changes caused by loader timing have not been proven frame by frame. Three-Pill opens the dashboard on the left, Single uses the same component in the center. Existing mode reset and cleanup remain in place. In 320-wide scenes the full dashboard necessarily extends beyond the viewport; no new compact policy is asserted. The normal preview defaults to 1280×720 and remains resizable.

## Reproduction

`python -m unittest discover -s tests -v` covers geometry, content, state changes and both targets alongside prior suites. `experiments/visual/preview/capture-dashboard.sh` runs Qt Quick Test offscreen/software with a temporary HOME/XDG and nonexistent D-Bus, validates each new PNG's header and 1280×720 dimensions before copying, and checks the panel fits and visible rendered content. Qt 6.12, scale 1, requested Geist and the existing dark synthetic palette were used. [Three-Pill](../../experiments/visual/preview/references/dashboard-three.png), [Single](../../experiments/visual/preview/references/dashboard-single.png), [current and alternate quote](../../experiments/visual/preview/references/dashboard-current-quote.png), and [no profile](../../experiments/visual/preview/references/dashboard-no-profile.png) use fictional data. Older stage 18 references are in `references/stage18/`. The ordinary capture pipeline remains available; its small expanded view necessarily crops the now-larger dashboard.

Final verification: nine Python tests passed; nested original/adapted Qt tests reported 44 passed, zero failed and one skipped for the known software-shadow precondition; integrated Qt tests reported 16 passed, zero failed and zero skipped. Dashboard capture reported six passed and the existing capture pipeline 26 passed. The existing synthetic WidgetLoader `enabled` override warning remains. These results cover the listed controlled cases, not complete source behavior or an original dashboard raster comparison.

## V23-05 contribution grid edges

At the pinned Minflair revision, `GithubContributionsWidget.qml:69–187`
keeps the latest columns visible at open, moves the grid by wheel delta,
and draws a 24-unit gradient on each edge with more than four hidden units.
The earlier lab implementation had horizontal drag and latest alignment,
but lacked the edge indicators and vertical-wheel mapping.

The synthetic card now mirrors the measured edge widths and visibility
thresholds, using the existing lab card tint. Wheel events clamp at the
first and latest columns. Events are accepted only when the grid moves.
The 364-cell model, card dimensions and fictional state are unchanged.

Qt 6.12 offscreen/software reported three passes in the focused integrated
fixture and three in the compact fixture. The integrated fixture scrolls
with vertical and horizontal wheel events, and checks the edge states at
both ends and mid-scroll. The compact fixture preserves actual horizontal
drag and card access in both modes at 320, 640 and 1280 units. V23-05 stays
partially resolved because the other child cards and matched raster remain
open.

## V23-05 update status states

The preserved checkout's `UpdatesCard.qml:35–151` places a count badge at the
end of the header, shows distinct available, current and busy text, and
rotates its reload mark every 1000 ms at default speed while busy. The
synthetic card now presents those states with fixed counts of five repository
and two AUR updates. Checking and updating show a wait message. The reload
mark resets immediately when motion is disabled. The existing in-memory
button behavior remains active, and the labels elide in compact layouts.

The focused integrated and compact fixtures each reported three passes,
and disposable captures reported six passes. The unit validates the
presentation and motion for these synthetic states. Whole-card upstream
raster and the remaining Dashboard children are still open.

## V23-05 quote transition

The pinned `QuoteWidget.qml:14–75` hides the displayed quote over 150 ms,
replaces its data, and enters over 250 ms with OutQuad easing. The
synthetic card now applies that sequence to its existing quote and
attribution. Rapid clicks during the transition are ignored locally.
Disabling motion settles the pending change once and restores full
opacity and complete text. The compact click still transitions
immediately when motion is off.

Qt 6.12 offscreen/software reported four focused integrated passes,
three compact passes and six disposable capture passes, with no failures.
The fixture observes the old index during fade-out, the resulting text
after normal completion, and immediate completion after interruption.
This covers selected states and timing inputs. Matched raster, profile
details and quote decoration remain open.

## V23-05 profile geometry

The pinned `GithubWidget.qml:27–197` describes a 54-unit gradient ring,
50-unit backing, 44-unit avatar content, and a 1.06 hover scale only on the
ring. It uses a 14-unit name with elision and a two-line italic biography.
The empty state at lines 369–419 carries a 64-unit circular backing.
The lab now uses those sizes, with local symbols and the same fictional
profile. Its featured-repository hover uses the source's 1.02 scale.

Qt 6.12 offscreen/software reported four focused integrated passes,
three compact passes and six disposable capture passes. The integrated
test verifies the avatar layers and their independent hover treatment,
the name size, biography constraints and both availability states.
The synthetic initials and marks, profile loading, quote decoration and
whole-card raster remain distinct from upstream evidence.

## V23-05 profile loading

At the pinned revision, `GithubWidget.qml:48–80` rotates the gradient
ring while fetching with motion enabled. At duration factor one,
`Constants.qml:27–33` gives an 800 ms loop. The synthetic Dashboard
exposes that state through `profileLoading`. Only the ring rotates.
Stopping the state, reducing motion or hiding an unavailable profile
resets the ring to zero. The fictional avatar and its backing remain
stationary.

Qt 6.12 offscreen/software reported five focused Dashboard passes,
three compact passes and six disposable capture passes. The interaction
test drives the actual Dashboard loader, samples rotation during loading,
and checks stop, reset and restart under the three gates. The capture
fixture covers the standard resting views. This adds neither an avatar
image loader nor a GitHub service.

## V23-05 matched quote typography

The [offscreen test](../../tests/qml/tst_dashboard_quote.qml) reads
`QuoteWidget.qml` and its visual `Divider.qml` dependency directly from
the pinned Git object into temporary imports. It reuses the preserved
typewriter and supplies an inert quote service. Both components receive
the same fictional quote and author, the same Geist font and equal
content widths of 350 and 176 logical units. The reference runs inside a
matching card background to control the text substrate.

The laboratory now has the opening mark at a negative eight-unit
inset, a 13-unit italic quote with 1.2 line height and idle 0.85 opacity,
and a muted 10-unit author preceded by a 12-by-1 divider. The paired
fixture measures mark placement, line count, painted height, author and
divider placement and visible quote-ink red-channel agreement within
two 8-bit units in each case. The preview keeps its border, padding and
own quote source. These samples establish typography in the declared
fixture. Whole-card palette and effects remain open.

The isolated complete suite reported 17 Python, 59 differential Qt,
146 integrated Qt and 16 compact Qt passes with zero failures and the
known differential software-shadow skip. The six disposable capture
checks passed. The integrated interaction check also exercised idle
and hovered quote opacity with motion enabled.

## V23-05 matched contribution colors

The [paired fixture](../../tests/qml/tst_dashboard_contributions.qml)
loads `GithubContributionsWidget.qml` and `Card.qml` from the pinned
Git object. The inert dataset includes levels zero through four and an
unknown level. Both sides use the same foreground, accent and card
background. The laboratory now uses the source's secondary surface for
empty cells and the accent at 35%, 60%, 85% and 100% for levels one
through four. An unknown level uses the empty treatment.

The fixture confirms 11-unit cells, 2-unit radii, 3-unit spacing and
equal per-level colors. Rendered center RGB values agree within one
8-bit value per channel for the sampled cells. The five levels also
produce distinct, increasing red values. Explicit empty data retains
364 muted placeholders. Normal Dashboard use retains its deterministic
sample data and scrolling behavior. Header art and edge fades are
outside the paired raster measurement.

Qt 6.12 offscreen/software reported 72 differential passes and the known
shadow skip, five focused integrated passes, three compact passes and
six disposable capture passes, with zero failures.

## V23-05 matched featured repository

The [profile fixture](../../tests/qml/tst_dashboard_profile.qml) loads
the pinned `GithubWidget.qml` with inert profile data and disabled
interaction. The featured card now uses a 12-unit heading with a
separate local mark, a 10-unit muted description elided to two lines,
and independent language, star and fork groups. Gaps and the optional
groups follow the source. The fixture supplies fictional metadata
and an empty avatar URL.

At profile widths 280 and 208, the paired cases agreed on the card
size, radius, local text placement and resolved Geist metrics. Sampled
description ink agreed within two red-channel levels. When optional
metadata is absent, the text and groups drop out and the card shrinks
to the same height. An unavailable repository hides the card. The
local marks and general profile layout remain independent.

Qt 6.12 offscreen/software reported 77 differential passes with the
known shadow skip, five focused integrated passes, three compact
passes and six disposable capture passes, with zero failures.

## Paired Dashboard composition

The [composition fixture](../../tests/qml/tst_dashboard_composition.qml)
runs the preserved `DashboardContent` with the four reviewed child
sources and inert services. Both compositions use the same fictional
profile, status counts and quote. The wide arrangement measures
714 × 367 in both. It retains 280- and 420-unit columns, a 14-unit
column gap and the same child ordering and vertical spacing.

The source declares 440 for vertical `implicitWidth`. After switching
from wide to vertical, its standalone Qt layout reported 420 with
width bound to that implicit width. For the equivalent-condition
comparison the fixture explicitly allocates 440 units to both. The
vertical cards occupy the full width in the same order with 16-unit
gaps. Source content is 691 units high, and the lab is 718. The
controlled child heights are 351/154/96/42 in the source and
351/151/94/74 in the lab. The lab's quote shell accounts for 32 units
of the difference. A 260-unit lab viewport scrolls to show the final
card in full. The source SidebarWindow, whole-panel raster and real
services are outside these samples.

The isolated complete suite reported 17 Python, 98 differential Qt,
148 integrated Qt and 16 compact Qt passes with zero failures and
the known differential software-shadow skip.

## V23-05 matched profile statistics

The profile reuses the source's `InfoRow.qml` contract for four
statistics. Rows occupy 28 logical units with 4 between rows. Each
has a separate 14-unit local mark, a 12-unit label and a bold 12-unit
value. The fictional commit count is a regular synthetic input.

The paired profile fixture covers widths 280 and 208, with and
without the commit count. It confirms row and relative text geometry,
resolved Geist metrics, visible label ink and red-channel agreement
within two 8-bit levels. Omitting the optional row reduces the list
height by 32 units and moves the featured card by the same amount,
preserving the 12-unit gap. The local decorative marks and statistics
remain synthetic.

The complete isolated suite reported 17 Python, 86 differential Qt,
148 integrated Qt and 16 compact Qt passes with zero failures and the
known differential software-shadow skip. The disposable Dashboard
capture reported six passes.

## V23-05 matched update status roles

The [paired updates fixture](../../tests/qml/tst_dashboard_updates.qml)
loads the pinned `UpdatesCard.qml` into temporary imports with inert
package counts and flags. Available, current, checking and updating
agree on the heading, title, detail typography and status-mark
allocation. The laboratory now uses 14-unit padding, the 16-unit
mark with muted checking tint, 9-unit muted detail and the
source-derived secondary badge surface. The 18-unit badge appears
only for the available state in these inputs.

The fixture verifies visible status text on both sides and keeps
compact elision within the local card. The existing synthetic button
and packaged-data stand-ins remain independent from the reference.
Qt 6.12 offscreen/software reported 84 differential passes and the
known shadow skip, five focused integrated passes, three compact
passes and six disposable capture passes, with zero failures.

## Paired contribution-grid edge fades

The [paired contribution fixture](../../tests/qml/tst_dashboard_contributions.qml)
allocates equal 420- and 220-unit card widths and fills both grids with
364 synthetic level-four cells. In both fixtures the 24-unit overlays
cover the full grid height at the corresponding edge. The earlier fade
appears after four units of horizontal scroll. The later fade disappears
four units before the end. Tests cover both sides of each threshold,
the start, middle and end, and a 14-cell grid that fits and leaves both
fades hidden.

The pinned [reference fades](https://github.com/t4lentles5/minflair/blob/d2d47d005932455ba5dadf82d7b7fec48c0d0ad6/config/quickshell/Modules/Dashboard/GithubContributionsWidget.qml#L144-L188)
use the translucent secondary theme color at the outer ends. The
[lab fades](../../experiments/visual/preview/dashboard/ContributionsCard.qml)
use the opaque card surface. Comparing the same cell phase with and
without each overlay confirmed that the source alters the sampled
accent pixel and the preview reduces its red channel by more than
0.30 on the normalized scale. The two fade palettes are a review item.
The sample covers the offscreen software renderer at the declared
widths with a uniform fixture. The lab also caps each fade at half the
viewport width, outside the sampled widths.

Qt 6.12.1 offscreen/software reported four focused passes without
skips. The complete isolated suite reported 19 Python, 114 differential
Qt, 148 integrated Qt and 16 compact Qt passes with zero failures and
the known software-shadow skip.

## Paired contribution-card header

The pinned [header](https://github.com/t4lentles5/minflair/blob/d2d47d005932455ba5dadf82d7b7fec48c0d0ad6/config/quickshell/Modules/Dashboard/GithubContributionsWidget.qml#L38-L66)
uses a 14-unit bold foreground title and a 10-unit muted username.
The [lab card](../../experiments/visual/preview/dashboard/ContributionsCard.qml)
keeps its local mark in a separate 16-unit box and uses the 40%
foreground role for the username. The synthetic username defaults
to `example-dev`. An empty username hides the label.

The [paired fixture](../../tests/qml/tst_dashboard_contributions.qml)
matches the title and username strings, resolved family, weights, pixel
sizes, colors and painted text dimensions at 420- and 220-unit card
widths. Both visible labels fit without overlap. The brightest red
channel in each label agrees within two 8-bit units in the sampled
offscreen render. The fixture also covers the empty username, and
the existing palette and fade tests still exercise the grid. This
comparison covers the text roles and reserves the source icon's
16-unit footprint for the lab's local mark.

The complete isolated suite reported 19 Python, 115 differential Qt,
148 integrated Qt and 16 compact Qt passes, zero failures and the
known software-shadow skip. The focused contribution test reported
five passes. A disposable Dashboard capture reported six passes
and four valid images.

## Paired contribution wheel routing

The [paired contribution fixture](../../tests/qml/tst_dashboard_contributions.qml)
uses equal 220-unit cards and 192-unit grid viewports. Actual Qt
wheel inputs advance both grids by 120 units for either wheel axis,
move backward for the opposite sign, and clamp at the two endpoints.
The model contains only synthetic cells.

The [integrated compact fixture](../../tests/compact35/tst_access.qml)
opens the lab Dashboard in a 320 × 420 scene. A vertical wheel over
the visible grid advances its horizontal position by 120 units and
leaves the containing Dashboard's vertical position unchanged.
At the right endpoint the same input keeps the grid clamped and
moves the containing Dashboard vertically. This confirms the local
event routing in the declared Qt window. The paired source fixture
compares grid offsets only; its containing Dashboard is outside
this input sample.

The focused Qt 6.12.1 offscreen/software paired and compact checks
each reported three passes. The complete isolated suite reported
19 Python, 153 differential Qt, 148 integrated Qt and 18 compact Qt
passes with zero failures and the known software-shadow skip.

## Paired contribution refresh position

The [paired fixture](../../tests/qml/tst_dashboard_contributions.qml)
starts both 220-unit cards at the latest column, places each grid
28 units from its left bound, and replaces 364 synthetic level-one
cells with 364 level-four cells. Both models render the new levels
and retain the same content width. The source scrolls to the latest
column and hides its later fade. The lab keeps the browsed offset
and both fades.

Growing the input to 378 cells adds 28 units of horizontal travel.
Both grids settle at the new latest column. Widening the browsed
cards to 420 units also returns both to their latest offset. The
lab's existing same-length refresh preserves the reader's location
for these inputs. The later and earlier fades confirm the visible
scroll state. Neither fixture contacts a profile or network service.

The focused Qt 6.12.1 offscreen/software refresh check reported
three passes. The complete isolated suite reported 19 Python,
154 differential Qt, 148 integrated Qt and 18 compact Qt passes,
zero failures and the known software-shadow skip.

## Paired Dashboard composition surfaces

The [composition fixture](../../tests/qml/tst_dashboard_composition.qml)
samples both wide 714-unit Dashboard layouts over the same
`#030107` backdrop. It measures at the center of each top edge
and four units into the surface. The profile, contribution and
updates cards render the shared `#17141d` fill. Their one-unit
border pixels match their QML colors. The source uses the lighter
synthetic theme border `#444444`, while the lab uses `#37313f`.

The sampled source quote point renders the backdrop. The lab's
quote region has a visible `#17141d` frame surface and one-unit
border. These stationary points document the card treatments inside
the full composition. The fixture uses inert profiles, package counts
and quotes. The sampled colors leave full image parity and repeatable
capture classification to the separate evidence policy.

The Qt 6.12.1 offscreen/software focused composition check reported
five passes. The complete isolated suite reported 19 Python,
155 differential Qt, 148 integrated Qt and 18 compact Qt passes,
zero failures and the known software-shadow skip.

## Paired Dashboard profile header roles

The [paired profile fixture](../../tests/qml/tst_dashboard_profile.qml)
supplies the same fictional display name and handle at 280 and 208
units. The lab previously used an opaque username color. It now uses
40% foreground and retains the 12-unit handle, 14-unit bold name
and 12-unit italic biography roles. The defaults remain the original
lab profile strings.

Like the pinned reference, the lab uses the fictional username when
the full name is absent and hides an empty biography. The long
fixture biography wraps to two lines and elides in both views. The
lab header labels stay inside the allocated card. The source interaction
is disabled, the avatar URL is empty, and the lab keeps its own avatar
and card layout. The comparison covers text and local bounds.

The Qt 6.12.1 offscreen/software profile suite reported eight
focused passes. The complete isolated suite reported 19 Python,
157 differential Qt, 148 integrated Qt and 18 compact Qt passes
with zero failures and the known software-shadow skip. Six
disposable capture checks passed and produced four valid images.

## Paired Dashboard quote replacement motion

The [paired quotation fixture](../../tests/qml/tst_dashboard_quote.qml)
uses a deterministic in-memory next quote and actual Qt clicks. The
pinned source fades out over 150 ms and fades back over 250 ms
OutQuad. The lab uses the same configured durations and curves,
with a sequential animation for the replacement.

Sampling every 16 ms observes at least two interior changes in each
phase. Both replace the text while content opacity is at most 0.25
at the sampled replacement point. Replacement times agree within
35 ms and final opacity-one times within 50 ms. In a separate lab
fade-out, disabling motion displays the next quote once and restores
full opacity. No late second advance occurs during the additional
160 ms observation. The sample covers ordinary replacement and
the lab reduced-motion interruption.

Five Qt 6.12.1 offscreen/software focused runs passed. The
complete isolated suite reported 19 Python, 158 differential Qt,
148 integrated Qt and 18 compact Qt passes with zero failures and
the known software-shadow skip.

## Paired Dashboard busy animations

The [Updates case](../../tests/qml/tst_dashboard_updates.qml) compares
the pinned `UpdatesCard.qml:82–113` with the synthetic mark at
[Dashboard Updates](../../experiments/visual/preview/dashboard/UpdatesCard.qml).
Both run a 1,000 ms rotation while checking or updating at default
motion settings. Moving from checking to updating with no idle state
preserved the angle. Both completed a revolution and matched at all
sampled angles in the focused runs. Gating motion or leaving the busy
state immediately reset both marks to zero. Re-enabling motion while
busy restarted both.

The [profile case](../../tests/qml/tst_dashboard_profile.qml) compares
the pinned `GithubWidget.qml:44–85` and the [laboratory ring](../../experiments/visual/preview/dashboard/ProfileCard.qml#L26).
Both run an 800 ms rotation while fetching with a visible profile at
default motion settings. Their visible angle samples agreed in the
focused runs, and both reset when motion was disabled or fetching
ended.

While a fetch was still active, making the profile unavailable hid
both rings. The reference rotation continued while hidden. The
laboratory ring reset to zero and reappeared at zero when the profile
returned. The reference resumed display at its continued
angle, 29.7°–30.6° across five focused runs. This is a measured
difference at the visibility gate, using the same fetch state on both
sides.

The comparisons use Qt 6.12.1 offscreen/software, inert services and
QML rotation properties. The angle samples do not compare icon
pixels or exercise external services.

## Wide Dashboard raster samples

The [paired fixture](../../tests/qml/tst_dashboard_composition.qml)
captures both wide Dashboard compositions in one 1500 × 820 Qt window.
The two 714 × 367 views share the same `#030107` backdrop, profile text,
featured repository, active update counts, quote and author. The two
contribution cards receive the same 364 generated cell levels and start at
their latest edge. Both typewriters display the complete quotation and
author before the grab. The reference comes from the pinned Minflair
revision `d2d47d0` through the inert differential imports. Qt 6.12.1 used
its offscreen software backend at scale 1.

The fixture samples every fourth row and column, starting at each top-left
origin. The whole view uses its full bounds. The local card comparisons align
the two card origins and use the shared width and height. For each sample,
Δ is the largest absolute difference of its three RGB channels in 8-bit
levels. The ≥32 column reports sample magnitude for inspection.

| Region | Shared bounds | Samples | Changed | Δ ≥ 32 | Peak Δ |
|---|---:|---:|---:|---:|---:|
| Composition | 714 × 367 | 16,468 | 3,624 (22.0%) | 634 | 209 |
| Profile | 280 × 367 | 6,440 | 295 (4.6%) | 104 | 209 |
| Contributions | 420 × 151 | 3,990 | 284 (7.1%) | 38 | 189 |
| Updates | 420 × 94 | 2,520 | 346 (13.7%) | 158 | 203 |
| Quote | 420 × 89 | 2,415 | 2,410 (99.8%) | 299 | 179 |

The four focused capture processes reported the same aggregates. The
initial unsettled control used the same quote strings as input, but the
reference's visible string had not completed its typewriter animation.
That control recorded 576–577 composition samples and 237–238 quote samples
at Δ ≥ 32. The changed-position counts stayed the same after settling.
The scope of the counts is the regular sampling grid.

The near-continuous quote difference is consistent with the [stationary
surface samples](#paired-dashboard-composition-surfaces): the lab draws a
card over the backdrop exposed by the source quote. Global alignment preserves
the card height and position differences. Local card alignment reduces the
effect of their different stack offsets. An earlier control used an empty
source grid and a populated lab grid, producing 906 changed contribution
samples. With matched data, the corresponding count was 284. A review decision
about the quote surface and remaining card treatments is still pending.

The repository run of the initial sampling control reported 24 Python
passes, 165 paired Qt passes and one software-shadow skip, 148 integrated
Qt passes, 22 compact Qt passes and 23 straight-bar Qt passes. The settled
focused processes each reported three passes including setup and cleanup.
The standard run at `1212173` reproduced the settled raster counts and
the same Python and nested Qt totals.

### Wide Dashboard review capture

[Open the labeled comparison](../../experiments/visual/preview/references/dashboard-wide-paired-review.png).
The pinned Minflair fixture is on the left and the laboratory fixture is
on the right. This rendering uses inert services and icon stubs, with an
empty source avatar URL. It supports review of the two-column arrangement,
card treatments and quote framing. Icon and avatar differences require their
separate evidence.

For each of four independent Qt processes, a disposable copy of
`tst_dashboard_composition.qml` saved the 1500 × 820 `grabImage(test)` used by
`DashboardCompositionDifferential::test_surface_samples`. The captioned
image uses two 714 × 367 crops at `(12, 12)` and `(760, 12)` without resampling.
The panels occupy `(8, 40)` and `(738, 40)` in the 1460 × 415 review image.
Decoded 8-bit RGBA matched for each crop across all four processes, and
extracting each panel from the captioned image reproduced the original crop
byte-for-byte. This is category A for these two crops under the stated fixture
and backend only. [Capture evidence policy](island-capture-reproducibility.md#evidence-policy-and-disposition).

Decoded RGBA SHA-256 values:

- Pinned fixture `66d37ce90a58ed3096980dc66de6032dabae8b5ce1833ffd48f29b9d49de03a3`
- Laboratory `059e99f310b22531d8848d5f27b1e58a67f5700576455fa439e50f16a7945510`

## Compact Dashboard keyboard controls

In the laboratory, Tab reaches the contribution grid, the Updates button
and the quote in order. Focus uses the existing accent border role, and
the vertical viewport reveals the focused card. Left and Right move the
grid by a 14-unit column pitch, stopping at each horizontal boundary.
Enter or Space invokes the existing update and quote actions. Reverse Tab
follows the same order backwards. Updates toggles the synthetic available
and current states, with the same transition on key or mouse activation.

The [compact test](../../tests/compact35/tst_access.qml) sends actual Qt key
events to both the single-pill and separate-pill routes at 320 × 420. It
checks horizontal boundaries, stable vertical position while operating the
focused grid, the Updates button and quote bounds, both activation keys,
pointer activation of Updates, and reverse Tab. The pre-change grid and
update controls each failed their corresponding Tab assertion. The changed
fixture passed at scale factors 1, 1.25, 1.5 and 2. An unfocused wide
recapture matched both decoded RGBA crops from the published review image
byte-for-byte.
The complete standard run reported 24 Python passes and 23 compact Qt
passes. It also reported 165 differential Qt passes with one known
software-shadow skip, 148 integrated Qt passes and 23 straight-bar Qt passes.
