# IslandLeftPill extraction — experimental

Reference: Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, `config/quickshell/Modules/Bar/Styles/Island/IslandLeftPill.qml`. The byte-identical reference and its SHA-256 are in [laboratory provenance](../../experiments/visual/README.md); it has no file-specific copyright header and the repository declares GPLv3. The upstream license is included in the experiment; see [decision](../decisions/0001-visual-reuse-gplv3.md). No third-party graphic assets were copied. Experimental adaptation is separately marked as modified.

## Responsibilities and contracts

The original root is IslandBackground; it needs three objects: `islandBar`, `islandComponents`, `centerPill`. Host supplies target/open/removing, idle dimensions/glyph/spacing, edge margin/pill gap, and `checkFinishClosing()`. Geometry service supplies dashboard target width/height/radius, content size and component; center item supplies x. `SettingsService.islandShowWorkspaces` controls content width; `Constants` controls padding and duration; `HyprlandService.enableAnimations` gates Behaviors. `AppState.toggleWidget("dashboard")` is emitted by the logo mouse handler. AnimatedMinflair and Workspaces draw the idle content; a conditional Loader creates dashboard content and optionally assigns its `widget` property. These are real source dependencies, not proof of runtime behavior with the real shell.

Width, height and radius interpolate from idle to panel dimensions via `openProgress`; x clamps to edge margin relative to center/gap. Source includes hover/target translation (-4,+4), clipped idle/expanded content with distinct opacity/scale thresholds on opening/removing, and a progress Behavior using expressive OutQuint for opening and normal OutCubic for removing. The closing animation callback calls the host's completion method. Initial/terminal geometry and moving QML objects are not full Wayland surface or keyboard-focus tests.

## Adaptation and fixture

The adapted file retains the original layout, formulas, Loader, click area, transforms and Behaviors. It replaces singleton values with six explicit properties (workspace visibility, animation enable, two durations and two paddings) and replaces the AppState signal call with `dashboardRequested()`. The host must map these inputs and event correctly; independent use is therefore conditional, not free of integration costs. It still depends on IslandBackground, layout, child components and the three host objects. Keeping the original with narrowly scoped services remains an alternative.

The existing Qt Quick Test runner registers tiny synthetic `AnimatedMinflair` (red rectangle) and `Workspaces` (fixed width) modules and uses a synthetic dashboard. These stand-ins are shared by original and adapted; they are **not visual replicas**, and cannot demonstrate fidelity of the original glyph, workspaces, dashboard or services. Background is original vs adapted IslandBackground; shadows disabled on both. No `IslandBar`, compositor, real socket, notification, original asset, application data or complete service was imported. Each host owns synthetic counters; tests destroy pills before hosts. Earlier fixture teardown destroyed hosts first and produced QML null-property warnings despite passes; destruction order was corrected. Original QML was not altered.

## Results and limitations

- With animations disabled, idle dimensions 36×36 radius 18 and progress values 0, 0.15, 0.5, 0.85 and 1 match for width, height, radius and center-relative position using target 192×122 radius 32. Both variants also match the independently calculated interpolation. A workspace stub of width 30 yields 71 idle width in both.
- Same-run offscreen/software raster comparisons are exact for idle, progress 0.5 and expanded; positive red synthetic logo and green synthetic dashboard checks avoid empty-image equivalence. These are composited synthetic captures, not live screenshots or a proof of real assets, hover appearance, alpha, effects, or full IslandBar fidelity.
- A synthetic mouse click emits original `AppState.toggleWidget("dashboard")` and adapted `dashboardRequested`; no real shell is controlled. Loader synthetic child appears and is disposed in the tested sequence.
- With animation enabled, opening reaches 1, an in-flight close is interrupted by reopening and both reach 1, then an uninterrupted close reaches 0 and the synthetic host receives matching completion counts. Timed waits establish endpoint behavior in this fixture, not identical intermediate frames/easing or behavior under every race; source provides nominal OutQuint/OutCubic and 500/250 ms defaults. Disabled animation sampling is geometric, not proof of all host behavior. Hover translation and actual multi-monitor, focus, styles and wayland remain PENDING. Qt's [PropertyAnimation](https://doc.qt.io/qt-6/qml-qtquick-propertyanimation.html) documentation describes durations and easing; [Loader](https://doc.qt.io/qt-6/qml-qtquick-loader.html) describes loading/lifecycle semantics.
- Shadow rendering remains the explicit earlier SKIP; no visual shadow equivalence is claimed. No standalone reference PNGs were produced; test captures exist in memory only.

**Recommendation: SUITABLE WITH CONDITIONS** for continued experiments, not production: sampled geometry, synthetic pixels, request and lifecycle endpoints match; fidelity of actual contents, shadow, temporal trajectory and real host integration remains unvalidated. We cannot yet conclude that this is cheaper overall than independent implementation; singleton coupling falls but host wiring, stubs, upstream tracking and GPL/provenance maintenance remain. A synthetic input is not evidence that a production provider can be removed.

## MCP and verification

No quickshell-named tool was exposed to the current agent session. A previous isolated Codex-client test remains valid but does not prove availability or allowlist enforcement here. No global trust or server configuration was changed; refer to [MCP diagnosis](codex-shadow-diagnostics.md). Python 3.14.10, Qt 6.12.0 and `python -m unittest discover -s tests -v` run with temporary HOME/XDG, offscreen/software and inert services. Final full suite: 8 Python tests passed, 0 failed, 0 skipped; nested Qt Quick Test reported 31 passed, 0 failed, 1 skipped (including setup/cleanup). The remaining skip is the shadow raster; the earlier WidgetLoader enabled override warning persists. Initial null-property teardown warnings were corrected by destroying pills before their synthetic hosts. No changes were made to installed Minflair or the active session.

## Stage 12 preview

A [partial integrated preview](../../experiments/visual/preview/README.md) uses the adapted component with synthetic host and content. Original/adapted differential evidence above remains unchanged; placeholders and shadows are not validated as Minflair visuals.

## Paired motion samples

The pinned original and adapted left and right fixtures start their
open/close animations in the same event turn. Each run samples progress
every 20 ms during the first 200 ms of the transition. At least two
changing interior samples are required per direction. The paired progress
must agree within 0.06, with monotonic reference motion. Endpoints and
the existing close-interrupt-reopen cases remain checked.

A deliberate negative control sets only the adapted left opening duration
to 100 ms against the reference 500 ms. The observed progress difference
must exceed 0.20 before completion. This demonstrates that the fixture
can distinguish a timing change even though both endpoints still agree.

The Qt 6.12 offscreen/software results apply to the matched synthetic host
inputs and the sampled intervals. They are not frame-rate, compositor
scheduling, whole-shell trajectory or pixel-raster claims. The integrated
center, physical output behavior and broader motion remain outside this
paired result.
