# Island Control Center and Music experiment — stage 21

For current artwork evidence, see [V23-04 synthetic cover art](#v23-04-synthetic-cover-art).

The preview is an experimental Qt Quick window, not a shell and not a system controller. Minflair reference: `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. Original `ControlCenterContent`, `QuickSettings`, `QuickSettingsTile`, `MiniMusicWidget` and `MusicCavaBars` are preserved byte-for-byte; upstream paths and SHA-256 hashes are in the [laboratory inventory](../../experiments/visual/README.md). No file-specific author notice was found in those inspected files; upstream GPLv3 and the existing decision apply. Original source is not executed with its operational services in this experiment. No external icons, artwork or fonts were copied.

## Source assessment and implementation

`ControlCenterContent.qml` uses a minimum 500-wide ColumnLayout, QuickSettings and a PerformanceWidget separated by 16; the latter is visible only on page 0. `QuickSettings.qml` uses two two-column grids, 14 spacing within grids, a padded slider card, and secondary Wi-Fi/Bluetooth pages translated horizontally using 250 ms OutCubic. The secondary QuickSettings height includes the hidden performance card height and gap. `QuickSettingsTile.qml` supplies 200×52 implicit size, radius 26, a 38-unit icon circle, separate toggle/menu areas and hover/press behaviors. The laboratory implements these principal relationships as **partial source-derived components**, with a local persistent synthetic QtObject, without NetworkManager, Bluetooth, brightness, audio, battery, process or system services. Tile symbols are synthetic Unicode, not the original SVGs. Sliders send changes to local state, using 26-unit interactive height. The Performance selector has three synthetic profiles. Secondary pages contain fictitious entries, a local search-state toggle and no real discovery; some original empty, saved/available and pairing states, tooltip, loading and detailed icon treatments remain pending. Closing destroys the Loader and reopening resets the page. Disabling animations mid-transition rebinds the page positions after the policy change, preventing stuck intermediate offsets.

`MiniMusicWidget.qml` uses 410 implicit width, a horizontal artwork/metadata row spaced 16, artwork size based on metadata implicit height, then badge, metadata, progress, controls and Cava. `MusicCavaBars.qml` uses 28 bars, width 3, gap 2, minimum height 2, maximum 18 and 100 ms OutQuad height transitions, reduced to minimum while paused or in power-saver. The laboratory component implements these core contracts, uses the existing adapted TypewriterText, a 14-high seek input with 3/5-high track, a 32-unit play/pause button and 1.05 hover scale. User input emits synthetic music intents to the preview's local model. The seek, player, queue, shuffle and loop are synthetic; loop is a two-state simplification. Artwork is a lab-owned rounded QML gradient with an alternate synthetic fallback; it is not an image, original artwork or a validated MultiEffect mask. Icons are substitutes. No MPRIS, audio, Cava, player process, file or network access occurs. Badge configuration interaction, exact original icons, artwork masking and several detailed capability/animation states remain pending.

The existing host routes controlCenter and music by the original right-mode policy or to center in Single; each Loader uses the item implicit size plus 16 padding on each side. The tested synthetic Control Center is 500×438 (capsule 532×470) and Music 410×164 (capsule 442×196). Heights can change with content and are not hard-coded as shell geometry. The existing transition/Loader logic remains; in compact windows a panel can exceed the viewport. Other panels retain their metrics. No new layout policy, real PanelWindow or persistent service was introduced. Prior user reports of fluid animations are not a new benchmark.

## Evidence matrix

| Area | Evidence | Limits |
|---|---|---|
| Upstream | SOURCE-PRESERVED reference files and hashes. | The laboratory panels are partial adaptations, not unmodified upstream components. |
| Layout | GEOMETRY-VERIFIED 500 minimum, 410 music width, padding, two-column tiles and 28-bar geometry. | Some child metrics, fonts on other systems, SVGs and responsive behavior are not equivalent or fully checked. |
| Render | Positive-content Qt Quick captures of complete synthetic panels. | No comparable original render or pixel equality was established. |
| Motion | Page movement, reset, interruption, disabled-animation recovery and panel endpoints tested. | No original-versus-adapted frame-by-frame comparison or FPS measurement. |
| Services | All display data and actions are SYNTHETIC. | No actual network, hardware, audio, settings or player behavior is validated. |

## Reproduction

`experiments/visual/preview/capture-panels.sh` renders in a fresh isolated HOME/XDG with no session D-Bus, Qt 6.12 offscreen/software, scale 1, 1280×720 and Geist reported by the fixture. It verifies panel dimensions, positive content and PNG headers before publishing. Captures include [control main](../../experiments/visual/preview/references/control-main.png), [Wi-Fi](../../experiments/visual/preview/references/control-wifi.png), [Bluetooth](../../experiments/visual/preview/references/control-bluetooth.png), [performance and sliders](../../experiments/visual/preview/references/control-performance.png), [control in Single](../../experiments/visual/preview/references/control-single.png), [music playing](../../experiments/visual/preview/references/music-playing-panel.png), [paused](../../experiments/visual/preview/references/music-paused-panel.png), [fallback](../../experiments/visual/preview/references/music-fallback.png), [no player](../../experiments/visual/preview/references/music-none.png), [empty player](../../experiments/visual/preview/references/music-empty.png), [long title](../../experiments/visual/preview/references/music-long.png), and [music in Single](../../experiments/visual/preview/references/music-single.png). Stage 20 references remain in `references/stage20/`. The longstanding offscreen software shadow test is still skipped; no shadow fidelity claim is added here.

Final verification: `python -m unittest discover -s tests -v` reported 9 Python tests passed; nested Qt differential tests reported 47 passed, zero failed and one skipped (the existing software-shadow precondition); integrated Qt tests reported 21 passed, zero failed and zero skipped. The panel capture runner reported 15 passes including setup and cleanup; the existing preview, dashboard and calendar capture runners reported 26, 6 and 9 passes respectively. The existing synthetic WidgetLoader `enabled` override warning remains. Tests use actual synthetic mouse clicks and drags, do not access real services, and do not establish full original visual or motion equivalence.

## Stage 40 — transport symbols

The experimental Music panel now uses project-drawn Canvas symbols for play/pause and previous/next, with 16×16 and 14×14 logical boxes respectively. Existing 32/28-unit button surfaces, hover, MouseAreas, synthetic intents, artwork and layouts remain. Shuffle/loop glyphs and the two-state loop model remain deliberately unchanged. [Source contracts, provenance, before/after crops and tests](island-icon-fidelity.md#stage-40--music-transport-controls) distinguish this partial visual refinement from Minflair raster fidelity and from real playback. V23-03 remains partial; the artwork V23-04 and capture reproducibility V32-02 remain independent.

## Stage 41 — completed project-drawn transport set

Shuffle and loop are now 12×12 project-drawn Canvas paths with the existing foreground/accent state binding. All five controls use one icon object each; their click areas, hover, synthetic intents and two-state loop are unchanged. The local disabled appearance remains a known difference from upstream tint handling. See [Stage 41 evidence and capture safety](island-icon-fidelity.md#stage-41--shuffle-loop-and-capture-safety). No artwork, media service, visualizer or compact layout was changed.

## V23-04 synthetic cover art

In the current lab, an active synthetic track with artwork uses the fixed
project-authored [portrait fixture](../../experiments/visual/preview/wallpapers/synthetic-2.png).
The fixture comes from the existing mathematical wallpaper generator and is
covered by the laboratory license. The source contract in
[MiniMusicWidget](../../experiments/visual/original/MiniMusicWidget.qml#L45)
uses an aspect-cropped image with a radius-16 antialiased mask and a separate
missing-image presentation. The new lab cover uses those rendering inputs and
the existing artwork size in the metadata row. Missing or loading cover and
no-media states use the local note glyph. Qt Quick Software uses the existing
gradient and star when synthetic artwork is available.

The [private Wayland probe](island-wallpaper-experiment.md#private-wayland-validation)
exercised six passes per backend, with zero failures or skips, on Qt 6.12
CPU-backed OpenGL and Vulkan. It verifies source crop, interior image pixels,
rounded corner, missing artwork and no media in the integrated Music panel.
The offscreen software fixture checks the stand-in and existing transport
interactions. V23-04 is resolved for this synthetic cover contract. External
art sources, source SVG parity and display hardware remain outside the result.

## Paired Music visualizer motion

The [visualizer fixture](../../tests/qml/tst_music_visualizer.qml) drives
the preserved `MusicCavaBars.qml` and the loaded preview panel with the
same inert 36-value spectrum. It checks 28 bars, 3-unit width, 2-unit
gaps, source sample mapping and centerline placement. Both reach the
2-unit minimum when paused, power-saving or given no samples. The
laboratory clamps its input to the 2-to-18-unit display range.

Rise and fall traces compare representative first, middle and last
heights every 16 ms, requiring multiple interior samples of the
100 ms OutQuad motion within 0.8 units. The original uses its
duration factor of one. The lab now uses the same fractional centerline
formula, eliminating alignment rounding through vertical anchors. A
reduced-motion test reproduced an active height animation continuing
after the setting changed. The lab now stops each motion and applies
its target immediately when reduced motion is selected.

The fixture uses synthetic levels, playback and power states. Audio
acquisition, MPRIS delivery and performance are outside the result.

The isolated complete suite reported 17 Python, 90 differential Qt,
148 integrated Qt and 16 compact Qt passes, zero failures and the
known differential software-shadow skip. The disposable panel capture
reported fifteen passes.

## Paired Music progress roles

The [progress fixture](../../tests/qml/tst_music_progress.qml) loads
the pinned `MusicProgressBar.qml` into temporary imports and supplies
an inert player and the reference time-format expression. The 75.4-
second position and 240-second duration resolve to 1:15 and 4:00.
Both sides use 8-unit Geist and the muted foreground role. The test
requires visible ink from each label after the preview Loader fade.

The idle track uses a 3-unit height and 15% foreground, with accent
fill and thumb. The sampled fill agrees with the source fraction.
Missing media uses zero times, hides the thumb and disables the
preview slider. The preview also clamps negative positions and treats
nonfinite times as zero. This sample leaves native slider
interaction, hover, press and upstream playback smoothing to their
separate contracts.

Qt 6.12 reported 112 differential passes with the known software
shadow skip, four focused integrated passes, three compact passes,
and fifteen disposable capture passes, with zero failures. The
private OpenGL and Vulkan suites each reported seventeen passes
with zero failures or skips.
The full isolated suite reported 17 Python, 47 differential Qt, 141 integrated
Qt and 16 compact Qt passes, with zero failures and the known direct-offscreen
software-shadow skip.

## Paired Music progress interaction

The [fixture](../../tests/qml/tst_music_progress.qml) sends Qt mouse
events to the pinned reference and the Single-mode lab panel in a
320-unit scene. Both start at 75.4 of 240 seconds. The reference
[sets track and thumb state](https://github.com/t4lentles5/minflair/blob/d2d47d005932455ba5dadf82d7b7fec48c0d0ad6/config/quickshell/Modules/Music/Components/MusicProgressBar.qml#L22-L28)
from its hoverable MouseArea and
[seeks through the full area width](https://github.com/t4lentles5/minflair/blob/d2d47d005932455ba5dadf82d7b7fec48c0d0ad6/config/quickshell/Modules/Music/Components/MusicProgressBar.qml#L153-L175).
The lab uses the native Qt Slider's handle travel and moved signal.

The first isolated run left the lab's hovered property false on pointer
entry. The [lab Slider](../../experiments/visual/preview/panels/Music.qml)
now enables hover explicitly. Both fixtures settle at a centered
3-unit track and 6-unit thumb while idle, 5 and 10 while hovered,
and 5 and 12 while pressed. Release under the pointer restores
5 and 10. Moving away restores 3 and 6. The test measures both
track layers, radii and vertical alignment.

The compact slider stays inside its scene, and hovering emits no seek.
A midpoint press/release emits a local seek intent and updates the lab's
synthetic state to 120 seconds within the tolerance for pointer rounding.
The reference assigns the midpoint to its inert player on press. The
fixture compares the settled fill fractions within 0.01. Slider
mapping away from the midpoint, hover/press trajectories, source glow
and real playback remain outside these measurements.

Validation used Qt 6.12.1 offscreen/software, synthetic imports,
Geist and isolated HOME/XDG with an inaccessible D-Bus address.
The [round record](../project/current-task.md) at delivery reports
the commands. The complete suite reported 19 Python, 113 differential
Qt, 148 integrated Qt and 16 compact Qt passes, with zero failures
and the known differential software-shadow skip. Focused Music and
disposable panel capture reported four and fifteen passes respectively.

## Compact Music seek mapping and keyboard

The same paired fixture now holds the pointer through quarter and
three-quarter track positions with a synthetic 240-second duration.
The source maps pointer position across the full MouseArea. With its
12-unit pressed handle, the lab maps the pointer across the track
width minus the handle width, subtracting half the handle width from
the pointer offset before normalization. Samples agree with each
formula within a logical pixel of event-coordinate rounding. The
lab seeks earlier than the source at one quarter and later at three
quarters. Both lab endpoints report exact values of 0 and 240
seconds in the held-pointer test.

The preview test checks each seek intent against the local state.
It then assigns 120 seconds to synthetic state, focuses the native
slider and sends Right and Left. Right advances the value and Left
returns it to the starting value. Explicit focus limits the result
to the focused control's Qt keyboard behavior. The observed source
and lab mappings remain in use.

The Qt 6.12.1 offscreen/software Music fixture reported five focused
passes without skips. The complete isolated suite reported 19 Python,
116 differential Qt, 148 integrated Qt and 16 compact Qt passes with
zero failures and the known differential software-shadow skip.

## Paired Music track hover motion

The pinned [track height behavior](https://github.com/t4lentles5/minflair/blob/d2d47d005932455ba5dadf82d7b7fec48c0d0ad6/config/quickshell/Modules/Music/Components/MusicProgressBar.qml#L48-L87)
uses OutQuad over the fast duration, 150 ms at factor one. The lab's
previous 150 ms interpolation was linear. In one pre-change pointer
entry trace, the first quarter of the 3-to-5-unit transition took
about 40 ms in the lab and 13 ms in the reference.

The lab now uses 150 ms OutQuad for its track, and the fill follows
the track height. The [paired fixture](../../tests/qml/tst_music_progress.qml)
records height-change signals after separate Qt mouse events and
checks monotonic progression with at least two interior frames.
It interpolates the times at 25%, 50%, 75% and completion and compares
the two sides within 24 ms. Both entry and exit are sampled. With
animations disabled before movement, the lab track steps directly
between 3 and 5 units. The comparison covers track height and leaves
the native handle, input mapping and source glow as separate contracts.

Five focused Qt 6.12.1 offscreen/software repetitions passed.
The complete isolated suite reported 19 Python, 121 differential
Qt, 148 integrated Qt and 16 compact Qt passes with zero failures
and the known software-shadow skip.

## Paired Music metadata text roles

The [metadata fixture](../../tests/qml/tst_music_metadata.qml) runs
the preserved [MiniMusicWidget](../../experiments/visual/original/MiniMusicWidget.qml)
with a fictional player and inert control, progress and spectrum
collaborators. It compares settled text after shortening the source
typewriter interval in the fixture.

Both sides use a 14-unit bold foreground title and a 12-unit
complementary artist label. With blank metadata and media present,
the lab previously rendered empty labels. It now shows the reference
fallbacks `Not Playing` and `Unknown Artist`. With no media and a
configured player, both show `No Music` and the same player hint.
The long synthetic title is elided inside the lab's 256-unit
allocation. The comparison covers text roles, fallbacks and compact
title geometry. The active media, artwork and transport contracts
have their own fixtures.

The Qt 6.12.1 offscreen/software focused fixture reported three
passes. The complete isolated suite reported 19 Python, 151
differential Qt, 148 integrated Qt and 16 compact Qt passes,
zero failures and the known software-shadow skip. Fifteen
disposable panel capture checks passed and produced thirteen PNGs.

## Paired Music title typewriter motion

The [paired metadata fixture](../../tests/qml/tst_music_metadata.qml)
uses the declared 30 ms intervals of the preserved
[TypewriterText](../../experiments/visual/original/TypewriterText.qml)
and the [lab adaptation](../../experiments/visual/preview/dashboard/TypewriterText.qml).
It changes the two displayed titles through the same inert player.
Six 32 ms samples per title verify monotonic visible prefixes with
at least two changing interior samples and agreement within one
displayed character.

Replacing the first title while incomplete clears its prefix in both
fixtures. The replacement progresses and settles to the same string.
A separate unfinished title checks the lab's reduced-motion behavior.
Disabling motion displays the complete label immediately, and the
label stays complete after two declared intervals. These measurements
cover the supplied ASCII titles and Music consumer. They preserve the
existing Dashboard consumer and leave locale, grapheme and frame-time
claims outside the sample.

Five focused Qt 6.12.1 offscreen/software runs passed. The complete
isolated suite reported 19 Python, 152 differential Qt, 148 integrated
Qt and 16 compact Qt passes, zero failures and the known
software-shadow skip.

## Compact Music host keyboard reach

The [compact host fixture](../../tests/compact35/tst_access.qml)
opens synthetic Music at 320 units in the center, right and Single
routes. The fixture focuses the scene before opening the panel. The
native Slider has no initial panel autofocus. One Qt Tab event
reaches the visible Slider from this setup on all three routes.

Right emits a local seek and Left restores the initial position.
After media is disabled, the Slider disables and Right leaves the
synthetic position unchanged. The measured route covers the Qt
fixture's focus ordering from the scene. Compositor and desktop
focus remain a separate integration decision.

The focused software run reported three passes. The complete isolated
suite reported 19 Python, 152 differential Qt, 148 integrated Qt
and 17 compact Qt passes, zero failures and the known software-shadow
skip.

## Paired Music player badge roles

The [paired metadata fixture](../../tests/qml/tst_music_metadata.qml)
compares the configured and unconfigured Music badges at 410 units.
Both use 10-unit bold text, a height of 24, a radius of 12 and
24 units of horizontal space beyond the label's intrinsic width.
The configured badge uses matching foreground text. The reference
uses the translucent secondary surface, and the lab uses opaque
`#292531`. The unconfigured badges share the accent surface and
use the reference's black text and the lab's `#030107` respectively.

Without media, both show `Click below to configure` when the
player is unconfigured and `Open a music player to get started`
when configured. The source interaction is disabled. The palette
differences remain open for visual review.

The focused Qt 6.12.1 offscreen/software run reported five passes.
The complete isolated suite reported 19 Python, 164 differential Qt,
148 integrated Qt and 22 compact Qt passes, zero failures and the
known software-shadow skip.

## Paired Music transport appearance

The [paired fixture](../../tests/qml/tst_music_metadata.qml) measures the five
transport controls at a matched panel width of 410 logical units in Qt 6.12.1
with the offscreen software renderer. It exercises idle, settled hover and
missing-media states with pointer movement. The reference uses the preserved
MiniMusicWidget and the `MusicPlayerControls.qml` and `SvgIconButton.qml` from
Minflair revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. The differential
runner aliases the second component locally in its temporary copy to isolate it
from other tests. The service singleton is inert, and the fixture moves the
pointer without invoking a transport action.

| State or property | Minflair reference | Island Visual v1 lab |
|---|---|---|
| Shuffle and loop surface | 36 × 36 | 28 × 28 |
| Previous and next surface | 38 × 38 | 28 × 28 |
| Side icon boxes | 12 × 12 for shuffle and loop, 14 × 14 for previous and next | Same sizes |
| Side hover | Secondary background at 6% alpha and icon scale 1.15 | Transparent surface and icon scale 1.0 |
| Side controls with no media | Disabled, transparent, icon opacity 0.40 | Disabled, transparent, opaque foreground icons |
| Center play | Accent surface at 32 × 32, declared radius 24, 16-unit icon in theme background color | Same size and accent, declared radius 16, 16-unit icon in `#030107` |
| Center hover with media | Surface stays at scale 1.0 | Surface scale 1.05 |
| Center play with no media | Enabled, stays at scale 1.0. The pinned handler requests player launch. | Disabled and stays at scale 1.0. The accent fill remains. |

The source center binding reads `playHover.hovered`. In the tested Qt runtime,
that property is undefined on the MouseArea even when `containsMouse` is true.
The icon checks cover allocated size, color role, scale and opacity properties.
The fixture uses transparent stand-ins for the reference SVG inputs and retains
its existing central icon stub. The source declares an accent shadow on play.
This run supplies no paired raster evidence for glyph contours or that shadow.
Existing [synthetic transport tests](../../tests/preview/tst_music_transport.qml)
cover lab icon rasters and local actions at 320 and 1280 units.

The focused fixture reported six passes. The complete isolated suite reported
19 Python, 165 differential Qt, 148 integrated Qt and 22 compact Qt passes,
zero failures and the known differential software-shadow skip.
