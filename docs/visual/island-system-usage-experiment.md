# Experimental Island System Usage — stage 29

For the current symbols, see [V32-05 icon refinement](#v32-05-icon-refinement).

## Source and operational boundary

The reference is Minflair commit `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. `SystemUsageContent.qml`, `SystemUsageCard.qml`, `SystemUsageMetric.qml`, `StorageCard.qml`, `MemoryCard.qml`, `CpuCard.qml` and `GpuCard.qml` are preserved byte-for-byte under `experiments/visual/original/`; their upstream paths and SHA-256 values are in the [laboratory provenance table](../../experiments/visual/README.md) and the reference hash test. `Card`, `ThemedSelect`, `Constants` and `SystemStats` were inspected as source only. SystemStats is not copied, imported or instantiated. Selective reuse follows [GPLv3 decision 0001](../decisions/0001-visual-reuse-gplv3.md).

The source comments mislabel the rows: the declared tree is **Storage + Memory**, then **CPU + conditional GPU**. This adaptation follows the tree. It uses local fictitious fixtures, with no polling, monitoring service, process, hardware paths or system metrics. A static isolation test checks the executed panel tree. State changes are explicit fixture changes; values are not measurements of the user's machine.

## Layout and visuals

`SystemUsage.qml` uses a 650-unit implicit width and content-derived height, two RowLayouts with 16 spacing, Storage preferred width 380, CPU preferred width 290 and fill-width RAM/GPU. The GPU is absent when its fixture says so; CPU fills its row. The host uses normal 16-unit padding, giving 682 expanded width, and radius 32. `UsageCard.qml` derives height from content/ring, with radius 16, padding 12 and a 1-unit border. Each card uses the same segmented ring and metric layout.

`UsageRing.qml` adapts the original 24 Qt Quick rectangles, 90×90 size, radii 0.27/0.5, width 3.5, start -225°, sweep 270°, rounded clamped segment count and heat threshold 60%. Per-segment forward/reverse stagger is 13 ms at the fixture's default speed; lit interpolation is 150 ms OutCubic, segment color 250 ms OutCubic. Disabling animation explicitly stops and synchronizes segment state; no frame loop or telemetry timer exists. The percentage is clamped in this lab, whereas the original's center text uses its raw input; this is an intentional bounded-fixture adaptation.

Disk/GPU selectors are small Qt Quick Controls ComboBoxes rather than the upstream ThemedSelect; their appearance and popup styling are not exact. They update only the synthetic selected device and clamp indices when device arrays shrink. A GPU with VRAM `None` hides that metric. An empty disk array has no disk metrics and a zero ring. CPU/GPU name cleanup and UUID-like disk labels follow relevant original rules. Card icons are substitute glyphs, not copied source SVGs. No third-party images or fonts were added.

The `record_full` action icon previously reused the shutdown drawing. It now has a separate 16×16 geometric video-camera outline; Shutdown's drawing is unchanged. A test compares rendered pixels at equal selected colors and checks selection color and eight action entries. The actions remain inert. Historical stage-28 captures remain unchanged.

## V32-05 icon refinement

The pinned SystemUsageCard specifies a 14-unit device mark in a 24-unit
container. The pinned ThemedSelect uses a 13-unit selector icon. The preview
uses four project-drawn Canvas symbols in the device boxes, and its existing
shared 13-unit navigation chevron for the selectors. The chevron changes
orientation and color when its ComboBox popup opens. The current popup and
card geometry, synthetic device selection and inactive-device behavior
remain in place.

The isolated Qt tests checked visible, distinct ink in all four device
boxes, the selector indicator with actual keyboard input, and the
compact popup interaction. The focused System Usage suite had eight passes
and the compact popup fixture had three, with no failures or skips. These
are project-drawn symbols. Matching the original SVG raster and the full
ThemedSelect styling remains open.

## V32-05 selector surfaces and popup bounds

At the pinned revision, `ThemedSelect.qml:105–212,330–355` uses a 10-unit
chevron inset, 10/30 text insets, an accent open border, 8-unit popup
padding, a 12-unit popup radius and 32-unit rows. The lab adopts those
dimensions and the open-state roles with its local palette. A keyboard
focus outline is also retained for the local control.

The old delegates were as wide as the outer popup. With padding, the
reproduced desktop fixture had a 220-unit row in a 212-unit viewport.
Rows now follow the ListView width. When a synthetic device disappears
and the remaining model no longer needs a selector, the popup closes
and the selected index remains valid. Qt 6.12 offscreen/software reported
nine focused System Usage passes and three compact popup passes, with
no failures. Native keyboard and mouse selection remain in use.

## Paired System Usage ring

The [ring fixture](../../tests/qml/tst_usage_ring.qml) pairs the
preserved `SystemUsageCard` indicator and laboratory `UsageRing` on
the same card background. At 0, 60, 75 and 100 percent, all 24 segments
agree on position, rotation, size and declared color. Segment-center
RGB values agreed within two 8-bit values per channel. The lab now
uses the reference secondary alpha role and interpolates alpha
toward the active color. The hot accent and clamped synthetic values
remain explicit.

Direct source updates intermittently left the reference's segment
levels unchanged in the original offscreen measurement attempt. The
cause was not established. The paired temporal fixture stages the
new targets with motion disabled, then runs both existing sequential
animation groups from matched starting levels. It compares first,
middle and last segment traces within one adjacent 25 ms sample and
0.04 normalized progress. It requires actual intermediate progress,
ordered fill and drain, stable endpoints and correct interpolated
alpha. The lab's ordinary update path and reduced-motion settling are
checked separately.

Qt 6.12 offscreen/software reported 94 differential passes with the
known shadow skip, nine focused integrated passes, three compact
passes and sixteen disposable capture passes, with zero failures.

## Paired metric typography

The [metric fixture](../../tests/qml/tst_usage_metric.qml) compares
three synthetic rows with preserved `SystemUsageMetric`. Uppercase
labels use 8-unit bold Geist and the resolved muted text role. Values
use 9-unit medium Geist in the foreground role. The text gap is 4
units. Under the same card background, visible label and value ink
agreed within two red-channel levels.

A long value at 232 units elides before the ring while its label stays
visible. The laboratory keeps this compact behavior. Qt 6.12
offscreen/software reported 108 differential passes and the known
shadow skip, nine focused integrated passes, three compact passes and
sixteen disposable capture passes, with zero failures.
V32-05 is resolved for the documented laboratory selector and icon
contracts. Source SVG parity and full original widget raster are separate
visual evidence.

## Captures and bounds

Run `experiments/visual/preview/capture-system-usage.sh`. It renders fresh synthetic QML in a temporary environment, checks dimensions and positive visible content, and preserves previous references. Conditions: Qt 6.12, offscreen/software, scale 1, Geist when available, lab dark palette, 1280×720 logical scene; values and device names are fictitious. Scenes: [balanced](../../experiments/visual/preview/references/usage-balanced.png), [low](../../experiments/visual/preview/references/usage-low.png), [high](../../experiments/visual/preview/references/usage-high.png), [no GPU](../../experiments/visual/preview/references/usage-no-gpu.png), [Single](../../experiments/visual/preview/references/usage-single.png), [corrected record icon](../../experiments/visual/preview/references/usage-record-full-icon.png). Unscaled 106×106 detail regions: [0%](../../experiments/visual/preview/references/detail-usage-0.png), [25%](../../experiments/visual/preview/references/detail-usage-25.png), [50%](../../experiments/visual/preview/references/detail-usage-50.png), [60%](../../experiments/visual/preview/references/detail-usage-60.png), [75%](../../experiments/visual/preview/references/detail-usage-75.png), [100%](../../experiments/visual/preview/references/detail-usage-100.png). Open selector popups were rendered in the isolated Qt window and inspected: [disk selector](../../experiments/visual/preview/references/usage-storage-selector.png) and [GPU selector](../../experiments/visual/preview/references/usage-gpu-selector.png). An initial capture exposed the default light Qt popup; the local ComboBox styling was corrected to match the dark laboratory palette before these captures.

At 320 logical units the original-width capsule cannot fit; no unapproved compact policy was added. The card images and positive checks do not establish complete original/adapted raster equivalence, source icon identity or every font/backend combination. The preview has no production layer-shell, GPU acceleration or performance claim. Timing tests check selected transitions and endpoints, not frame-for-frame upstream equivalence. Keyboard selector interaction was exercised in the isolated Qt fixture, not in a compositor host. F6 opens the panel; F2–F5 and previous panels remain covered by regression tests. Control Center remains frozen.

## Baseline

Before changes main was clean and synchronized at `14c8187a2a9fa27f304aca922e3a37850d554c93`; Minflair was clean at the fixed revision. `python -m unittest discover -s tests -v` passed 10 Python tests; nested differential 47 passed with one pre-existing software-shadow skip, preview 62 passed. The known synthetic WidgetLoader `enabled` override warning remained. A skip does not establish shadow fidelity.

## Final verification

`python -m unittest discover -s tests -v` passed 11 Python tests; the nested differential suite had 47 passes, zero failures and one unchanged software-shadow skip; the preview suite had 71 passes, zero failures and zero skips. The known WidgetLoader `enabled` override warning remains. The isolated capture suite had 16 passes with no failures or skips. An earlier run failed the new static safety check because a literal `Process` search matched `Processor` in the source-derived CPU-name cleanup; the check was narrowed to QML `Process {` declarations and the final run passed. The Record Full test compares the two icons in their rendered scenes at equal selected colors, with positive visible pixels; an initial direct Canvas-only capture was inconclusive and was replaced. A skip is not a shadow pass.

## Keyboard selectors in short windows

The [compact test](../../tests/compact35/tst_access.qml) opens System
Usage at 320 × 360 logical units in both host routes. The original
stacked cards extended outside the scene. Adding a scroll viewport
made the lower selector reachable, but its popup still opened
below the short scene.

The [System Usage panel](../../experiments/visual/preview/panels/SystemUsage.qml)
now uses the available host height and scrolls the focused selector
into view. In a scrolling viewport, the [selector popup](../../experiments/visual/preview/panels/UsageCard.qml)
chooses the side with room for its rows and caps its height to
the available space on that side.

The compact case tabs from storage to the lower GPU selector, opens
the popup with Space, and selects Workshop GPU with Down and Enter.
It checks that the popup fits the scene and displays both rows, the
GPU selector remains reachable after a resize to 300 units high, and
reverse Tab reveals storage. The case passes in both routes at
scales 1, 1.25, 1.5 and 2 on Qt 6.12.1 offscreen/software.
