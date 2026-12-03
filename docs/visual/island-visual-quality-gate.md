# Island Visual v1 quality gate

## Current Island Visual v1 gate

The gate remains open for owner review. This reading uses the published
laboratory at `3aeb0778985a686b313361ada1526b24167305e9` on
2026-12-01, with subsequent [Music badge](island-control-music-experiment.md#paired-music-player-badge-roles)
and [transport](island-control-music-experiment.md#paired-music-transport-appearance)
comparisons. The Stage 23 and Stage 32 sections retain the findings
from their respective revisions. The [roadmap](../../ROADMAP.md#defect-register)
carries the current defect statuses.

| Stage 32 exit criterion | Current laboratory evidence | Remaining work or decision |
|---|---|---|
| Critical clipping, bounds and compact access | V23-01 has a notification-body negative control. V23-02 passed the synthetic 320–1920 logical viewport matrix in both modes and selected clipped-control checks at 1×. The bounds matrix and selected input cases also pass at observed offscreen ratios 1.25, 1.5 and 2. | The declared coverage applies to the measured windows and interaction cases. Physical scaling and output ownership are part of a separate runtime decision. [Compact validation](island-compact-geometry.md#stage-35--risk-based-compact-accessibility-validation), [fractional scale](island-compact-geometry.md#offscreen-compact-geometry-at-fractional-scales), [scale two](island-compact-geometry.md#offscreen-compact-geometry-at-scale-two) |
| Input, priority and lifecycle | Synthetic interaction covers target handoff, Loader cleanup and interruption, transient priority, tray keyboard, and System Usage popup teardown. The latest queued input panel receives typing at 320 units. Music Tab reaches the Slider in all three compact routes. Wallpaper recovers a ready card and working query after teardown. | The host and native-slider differences are owner review choices. Wallpaper incubation messages still occur in bounded tests with successful reopening. Broader runtime focus remains V32-04. [Handoff](island-center-expansion.md#compact-latest-panel-input-focus), [Loader recovery](island-wallpaper-experiment.md#bounded-wallpaper-loader-lifecycle-diagnostic), [tray](island-tray-menu-experiment.md#v32-03-keyboard-navigation), [selectors](island-system-usage-experiment.md#v32-05-selector-surfaces-and-popup-bounds), [Music input](island-control-music-experiment.md#compact-music-host-keyboard-reach) |
| Source-relative typography, palette, icons and assets | Targeted comparisons cover local labels, card content, roles and reviewed mark groups. The review draft includes observed Dashboard surfaces and input behavior, search and disabled-text contrast, and Wallpaper border roles. | Record which visual differences the owner accepts and which require refinement. Resolve individual third-party asset rights before distribution. [Measured differences](minflair-visual-specification.md#measured-differences-for-owner-review), [icon assessment](island-icon-fidelity.md#stage-45--consolidated-icon-audit), [asset provenance](visual-assets-and-licenses.md) |
| Mask and shadow raster controls | The private CPU-backed OpenGL and Vulkan probe validates sampled Wallpaper, Music artwork, notification artwork and Island/Convex effects with controls. The software raster shadow check still has a precondition skip. | The CPU-RHI results cover the declared renderer and assets. Hardware and compositor-level behavior remain open. [Wallpaper probe](island-wallpaper-experiment.md#private-wayland-validation), [shadow assessment](codex-shadow-diagnostics.md#private-wayland-convex-layer-comparison) |
| Representative temporal sampling | Selected pill, transient and host trajectories, Music track and title motion, history fades and clear-all, quote replacement and Clipboard removal have measured interior samples. | V23-06 and V23-07 remain partial. The inside upward gesture, history clear-all arrival policy and measured motion or layout differences remain review choices. [Current evidence](minflair-visual-specification.md#current-island-visual-v1-evidence), [upward drag](island-transient-experiment.md#paired-transient-upward-drag), [history clear](island-notification-center-experiment.md#paired-notification-history-clear-all-motion) |
| Inert behavior and reproducible evidence | The laboratory runs isolated tests and captures with synthetic inputs. The A/B/C capture policy distinguishes repeatable pixels, qualitative comparisons and insufficient evidence. | V32-02 remains suspended. Use each fixture's evidence class and renderer. The user retains authorization for real service and runtime integration. [Capture policy](island-capture-reproducibility.md#evidence-policy-and-disposition), [approved scope](../decisions/0002-project-principles-and-scope.md) |

The owner reviews the [measured visual differences](minflair-visual-specification.md#measured-differences-for-owner-review)
before visual acceptance and identifies which choices to keep and which
to refine. The latest Music comparison calls for a decision on side-button
hover and disabled styling and on the visual treatment of disabled Play.
V32-04 remains a separate decision for
layer-shell focus, output ownership, physical scale and compositor
behavior. Bounded synthetic measurements can continue while these
decisions are pending.

## Stage 23 baseline

This is an experimental quality baseline, not a declaration of production readiness or the end of Island refinement. Source reference: Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. The pinned `BaseNotifLayer.qml:22–28` specifies 380 width with zero Island flare, content height + 12×2 + 4, minimum 36; `IslandCenterPill.qml:36–53` gives radius 20 and interpolation. Original references and GPLv3 hashes are preserved in the [laboratory inventory](../../experiments/visual/README.md). No source or asset was copied in this stage.

### Confirmed notification defect

A controlled Qt 6.12 offscreen/software fixture using Geist measured the stage 22 short notification immediately after creation: capsule height **52**, body height **28**, app/title/message painted heights **12/16/13**, message bottom at **y=53**, and timer track starting at **y=50**, all mapped to the notification layer. The text therefore exceeded its body and overlapped the progress track. The separate premeasurement Column was `visible: false`, so its effective child visibility and positioner geometry could be zero or stale; the rendered ColumnLayout still displayed the actual text. Sequence-dependent measurements also showed stale heights after content changed. This establishes a real defect in the controlled fixture; it does not prove the exact cause of an independently viewed user screenshot that was not available for inspection here.

`NotificationBody.qml` now computes its implicit height from the actual displayed texts' implicit heights at their allocated widths, with explicit preferred text heights. The icon's source-inspired sizing still uses the 296-wide auxiliary measurement, now transparent rather than invisible so it participates in layout. The capsule width, source-derived padding, radius, timer track and motion code remain unchanged. After correction the same short case measured capsule **69**, message bottom **55** and track start **67**; the two-line example measured capsule **82**, message bottom **68** and track start **80**. The app label and fixed-width icon premeasurement are existing lab adaptations, not original-pixel claims. No binding-loop warnings were observed in the test environment.

The `NotificationGeometry` Qt tests map text and icon bounds into common ancestors, check Qt `paintedHeight` against the allocated body and progress-track boundary with a 0.5 logical-pixel rounding allowance, verify one-line title elide, two-line body elide, short/long/title-only/critical, Geist and Noto Sans, Single, active-slot sizing and interrupted replacement. A deliberately 8-unit-high clipped fixture fails the same bounds predicate and passes when restored to its measured height. This is a negative control, not production behavior. Prior lifecycle, gestures, priority and OSD tests remain in the integrated suite.

## Captures

The prior [short full scene](../../experiments/visual/preview/references/stage22/notification-short.png) is preserved alongside the [corrected full scene](../../experiments/visual/preview/references/notification-short.png). New unscaled 1× detail captures include [short](../../experiments/visual/preview/references/detail-notification-short.png), [long](../../experiments/visual/preview/references/detail-notification-long.png), [critical](../../experiments/visual/preview/references/detail-notification-critical.png), [replacement](../../experiments/visual/preview/references/detail-notification-replacement.png), [progress OSD](../../experiments/visual/preview/references/detail-osd-volume.png) and [discrete OSD](../../experiments/visual/preview/references/detail-osd-caps.png). `capture-transient.sh` renders a clipped viewport of the synthetic scene with 8-unit margin, rather than grabbing the translated capsule directly, which would cut off its bottom edge. It checks text/surface-positive pixels and the notification timer bar inside the frame, then validates fresh PNG dimensions. The crops use Qt 6.12 offscreen/software, 1×, Geist and synthetic content; no resizing or image filtering is applied. This is a geometry/rendering check, not OCR or an original-versus-adapted raster comparison.

## Fidelity matrix

`VERIFIED` means only the stated evidence under tested conditions; `PARTIAL`, `SYNTHETIC` and `PENDING` are not passes for untested features. Earlier detail is in the existing component reports.

| Component | Geometry | Appearance | Motion | Interaction | Provenance and next action |
|---|---|---|---|---|---|
| IslandLeftPill | VERIFIED selected differential cases | PARTIAL | PARTIAL endpoints | VERIFIED synthetic | Original/adapter; evaluate full host. |
| IslandCenterPartial | PARTIAL source contracts | PARTIAL | PARTIAL | VERIFIED synthetic | Partial derivative; compare real composition. |
| IslandRightPill | VERIFIED selected cases | PARTIAL | PARTIAL endpoints | VERIFIED synthetic | Original/adapter; real child assets pending. |
| AnimatedMinflair | VERIFIED static | VERIFIED static raster in isolated fixture | PARTIAL intro/periodic | PARTIAL | Original/adapter; temporal comparison pending. |
| IslandClock | VERIFIED selected formats | VERIFIED isolated cases | PENDING full host | VERIFIED synthetic | Original/adapter; font and live time remain inputs. |
| Workspaces | VERIFIED selected compact dimensions | SYNTHETIC | PARTIAL | VERIFIED synthetic clicks | Source-derived partial; real policy pending. |
| Single Island | VERIFIED selected geometry | PARTIAL | PARTIAL | VERIFIED synthetic | Reuses logo/clock; original full render pending. |
| Dashboard | VERIFIED source layout metrics | SYNTHETIC/PARTIAL | PARTIAL | PARTIAL | Original layout plus lab cards; finish assets and compare. |
| Calendar | VERIFIED selected geometry | VERIFIED static differential raster | PARTIAL | VERIFIED synthetic | Original/adapter; broader locales/renderers pending. |
| Music | VERIFIED selected geometry | SYNTHETIC/PARTIAL | PARTIAL | VERIFIED synthetic | Source references; artwork mask/icons pending. |
| Control Center | VERIFIED selected geometry | SYNTHETIC/PARTIAL | PARTIAL | VERIFIED synthetic | Provisional/frozen; independent panel direction below. |
| Notification | VERIFIED bounds in stated cases | SYNTHETIC/PARTIAL | PARTIAL | VERIFIED synthetic cases | Partial derivative; original raster and exact motion pending. |
| OSD | VERIFIED selected dimensions | SYNTHETIC/PARTIAL | PARTIAL | VERIFIED synthetic cases | Source-contract derivative; icon and full runtime pending. |

## Defect register

| ID / priority | Symptom and evidence | Status, proposed action and validation |
|---|---|---|
| V23-01 / high | Short notification text exceeded body and timer bounds (measured above). | Fixed; retain negative-control and font-metric bounds tests. |
| V23-02 / high | At 320 logical units expanded panels overlap or exceed viewport; existing capture/tests. | Open; decide host compact policy later, then test 320–1920 without silently changing source geometry. |
| V23-03 / medium | Music/Control Center use substitute glyphs and source SVG provenance is unresolved. | Open; verify individual asset rights or select explicit licensed substitutes, then compare rendered geometry. |
| V23-04 / medium | Music artwork is a synthetic gradient; original image/mask behavior is absent. | Open; use rights-cleared local synthetic image and validate mask in supported backend. |
| V23-05 / medium | Dashboard child cards are partial synthetic implementations and lack some original details. | Open; use source-checked fixture and targeted comparison before further refinement. |
| V23-06 / medium | Notification icon, extra app line, icon premeasurement and crossfade stagger differ from upstream. | Open; compare equivalent source/adapter content and intermediate frames before claiming fidelity. |
| V23-07 / medium | Full original-versus-adapted motion, shadow policies and real Wayland host are not established. | Pending; design isolated renderer/host tests; existing software-shadow skip is not a pass. |
| V23-08 / low | Full-scene captures made text details hard to inspect; direct item grab omitted translated bottom. | Fixed for selected cases with unscaled scene-region captures and timer-bar pixel check. |

## Independent panel clarification

The user confirmed: **MyArchLinux will favor independent, specialized panels for Network, Bluetooth, Audio, Display and Agents, with shared presentation infrastructure and without requiring a comprehensive plugin architecture.** The stage 22 interpretation of these as detailed pages under one Control Center was incorrect and is retained only as historical context in the amended [transient report](island-transient-experiment.md). Theme, opening/closing contracts, common visual elements and eventual services may be shared; internal layout, dimensions, animation and navigation can differ. This direction does not authorize implementation of the production host, services, dynamic discovery, manifests, event bus or third-party plugin API. The current Minflair-derived Control Center is provisional and its visual refinement remains frozen.

Read-only verification of the official Omarchy `quattro` branch on 2026-11-17 resolved commit `c3c8acf1ef376d19c400464eab9bc382a8667c6f`. At that revision, independent QML entry files begin with `Panel {` for [network](https://github.com/omacom/omarchy/blob/c3c8acf1ef376d19c400464eab9bc382a8667c6f/shell/plugins/panels/network/Panel.qml), [Bluetooth](https://github.com/omacom/omarchy/blob/c3c8acf1ef376d19c400464eab9bc382a8667c6f/shell/plugins/panels/bluetooth/Panel.qml), [audio](https://github.com/omacom/omarchy/blob/c3c8acf1ef376d19c400464eab9bc382a8667c6f/shell/plugins/panels/audio/Panel.qml), [monitor](https://github.com/omacom/omarchy/blob/c3c8acf1ef376d19c400464eab9bc382a8667c6f/shell/plugins/panels/monitor/Panel.qml), and [agents](https://github.com/omacom/omarchy/blob/c3c8acf1ef376d19c400464eab9bc382a8667c6f/shell/plugins/agents/Panel.qml). This is a source observation at that commit, not a claim about every Omarchy version or permission to copy its code/assets.

## Verification and limitations

Baseline at `fa1226c9041e83cc5be32edbc22aa439d1dbc6d2`: `python -m unittest discover -s tests -v` passed 9 Python tests; the nested differential suite reported 47 passes and one software-shadow skip, and the preview suite 26 passes. After this change the same command passed 9 Python tests; differential reported 47 passes and one unchanged skip, and preview reported 33 passes, with no failures. The known synthetic `WidgetLoader` override warning remains. The transient capture command reported 16 passes with no failures or skips. A skip is not evidence that shadows rendered.

Qt layout polish may complete after a synchronous content replacement: an immediate same-turn height read can still reflect the previous content until the layout updates. Bounds tests and detail captures check the settled layout; they do not prove that every intermediate animation frame is free of overlap. Original/adapted equivalent-condition notification raster and motion comparisons, GPU identity, hardware acceleration and real Wayland composition remain unverified. The user's reported desktop screenshot was not available in this workspace; the independently reproduced clipping above establishes a defect in the controlled laboratory case, not the exact cause of that screenshot.

### Stage 26: Launcher

Launcher coverage is **PARTIAL/SYNTHETIC**: selected geometry, isolated window keyboard/focus, inert actions and QML captures have evidence in the [Launcher experiment](island-launcher-experiment.md). Original raster, full motion, every pointer interaction, compositor focus and operational services remain pending. This supplements rather than changes the preceding component classifications.

### Stage 27: Clipboard

Clipboard coverage is **PARTIAL/SYNTHETIC**: source-derived text/image geometry, isolated keyboard focus, synthetic deletion and captured rendering have bounded evidence in the [Clipboard experiment](island-clipboard-experiment.md). Equivalent original raster and motion, real clipboard services and layer-shell focus remain pending.

### Stage 28: action menus

Power Menu, Screenshot and their shared ActionMenu have **PARTIAL/SYNTHETIC** visual and interaction evidence; source SVGs, exact tooltip appearance, temporal comparison and layer-shell focus remain pending. See the [action menu experiment](island-action-menus-experiment.md).

### Stage 29: System Usage

System Usage coverage is **PARTIAL/SYNTHETIC**: source-derived row and 24-segment geometry, selected animation endpoints and Qt synthetic captures are documented in the [System Usage experiment](island-system-usage-experiment.md). Original raster comparison, exact source assets/selectors, all animation trajectories and operational services remain pending. The Record Full icon was corrected as a local geometric substitute; prior captures remain historical.

### Stage 30: tray menus

Expanded tray menus have **PARTIAL/SYNTHETIC** evidence for bounded geometry, mouse navigation and captured local fixtures. Exact upstream raster/motion, source assets and real SystemTray integration remain pending; see [tray menu experiment](island-tray-menu-experiment.md).

## Stage 31 wallpaper matrix

| Dimension | Evidence | Remaining limit |
|---|---|---|
| Geometry | 1008 × 216 content and 1040 × 248 capsule tested; compact widths sampled | clipping/overlap policy not designed |
| Appearance | software QML captures show synthetic images, title, selection and rounded corners | pre-masked substitute; original MultiEffect GPU raster not validated |
| Interaction | Qt window focus, search, keyboard and synthetic click tested | compositor/layer-shell focus and full interaction matrix remain pending |
| Motion | source-derived scroll and border transitions | comprehensive temporal and interruption comparison pending |
| Safety | fixed local asset IDs and inert in-memory selection | not a wallpaper manager |

## Stage 32 consolidated gate — not ready

The [Stage 32 Island Visual v1 audit](island-visual-v1-audit.md) expanded the scope of the matrix above while preserving its original observations. It includes every named panel, idle composition, tray, transient and OSD with six-dimensional evidence, a prioritized defect register and exit criteria. V23-01, V23-08 and the stage-29 Record Full icon correction remain resolved; compact geometry V23-02 was still open at Stage 32. An isolated stage-32 probe measures the 1040-wide wallpaper capsule outside compact viewports. Software wallpaper masking is a documented substitute; shadow, compatible-backend mask and full motion comparisons remain pending. The 373-file [capture inventory](island-capture-inventory.csv) distinguishes historical and unestablished current evidence. Neither the baseline's shadow skip nor successful synthetic-window focus implies a production pass.
