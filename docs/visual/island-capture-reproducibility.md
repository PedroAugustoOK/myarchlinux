# Island capture reproducibility — stage 36

## Scope and environment

This investigation addresses V32-02 only; it neither measures original-versus-adaptation fidelity nor approves Island Visual v1. The starting working tree was clean on `main` at `26a8138bb97a08a5200def7c6fe03822a4e4832e`, synchronized with `origin/main`. The read-only Minflair checkout was clean at `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. Before changes, the suite reported 13 Python passes, 47 differential Qt passes and one shadow skip, 113 existing integrated Qt passes, and 16 compact Qt passes, without failures; the known WidgetLoader property-cache warning and Wallpaper incubation messages remained.

Captures were generated with Qt/QtTest 6.12.0, Python 3.14.10 and ImageMagick 7.1.2-36 Q16-HDRI. Existing scripts use temporary HOME/XDG, an inaccessible session D-Bus, `LANG=C`, Qt offscreen/software, `QT_SCALE_FACTOR=1`, a 1280×720 logical scene and a 1280×720 PNG. The preview's background is `#292630`, the Island uses `#030107` and the synthetic theme is unchanged. The requested clock font is Geist and `fontInfo.family` reported Geist in instrumented runs; this does not establish the resolved font for every glyph. Fixtures specify synthetic values, a fixed clock and date; focus/hover and selected states are set as described in the existing QML fixtures. Animation policy is disabled in these static fixtures, but this does not disable the Loader's independent 150 ms fade.

## Method and controls

Run from the repository root, choosing a **new directory outside the visual laboratory**:

```sh
python experiments/visual/preview/audit36/repeat.py --runs 5 --output /tmp/island-capture-run
python -m unittest discover -s tests -p test_capture_reproducibility.py -v
```

`--groups music tray wallpaper calendar` selects suites; `--settle-loader` additionally probes an exact Loader-opacity condition plus one 50 ms frame interval. The tool makes a disposable copy of `experiments/visual`, instruments each selected fixture, and invokes the existing capture scripts. For each scene, it saves the normal image and another from the **same live scene 100 ms later**, in one process; five independent script executions supply the separate-process comparison. This extra capture can affect timing of subsequent fixture cases, so the result is an instrumented experiment, not a claim about every execution of an unmodified pipeline. Calendar is a control candidate, not assumed stable. Full-scene Music, Tray, Wallpaper and Calendar outputs are compared; detail crops and other pipelines are outside this experiment.

Results are written under group/run directories, preventing collisions between same-named outputs. `manifest.json` records the Git revision, dirty-tree flag, fixture SHA-256 hashes and tool versions, `capture.log` retains Qt and observed state, `results.json` contains both SHA-256 hashes, dimensions, byte equality, decoded RGBA equality, differing pixel count, exclusive right/bottom bounding box and maximum 8-bit channel delta. For nonzero differences the tool preserves an ImageMagick diagnostic image under `differences/`. It never writes to tracked reference images. It deliberately rejects PNG samples deeper than 8 bits rather than silently truncating them; ImageMagick decodes PNG to 8-bit RGBA, and no tolerance is applied.

The comparator's automated controls passed: identical PNG; one deliberately altered pixel at `[1,0,2,1]`; and an added PNG comment with identical decoded pixels but different bytes. An ImageMagick AE control produced `1 (0.166667)` for one opaque pixel changed in six, while one semitransparent changed pixel produced `0.25098 (0.0418301)`. Thus this build's printed AE can be fractional and its parenthesized value is normalized; the historical `374.893` cannot be treated as a count of differing pixels. This observation does not establish the full AE alpha-weighting formula. Direct RGBA comparison above supplies an integer count.

## Observed causes and fixture changes

In instrumented pre-change Tray runs, Loader opacity immediately around capture ranged from `0.9068` to `0.9983`, even with `animationsEnabled=false`. `IslandCenterPartial.qml` and `IslandRightPill.qml` implement separate Loader-opacity Behaviors. The Tray and Calendar same-process images changed after 100 ms in regions corresponding to their panel content, consistent with the fade. This is a demonstrated fixture state mismatch, not a reason to alter the normal animation. A Wallpaper same-process case differed in a 1×16-pixel rectangle at the search insertion cursor; the focused text input's blinking cursor is a separate temporal state.

The Music/Control, Tray, Calendar and Wallpaper capture fixtures now wait for their Loader opacity to equal **exactly** 1 before static capture. An initial `tryCompare` probe allowed a value of `0.9999997037`; the final fixture uses strict `===` instead. The Wallpaper fixture retains search focus, explicitly suppresses the blinking insertion cursor for these static captures, checks the scrolled selection/position and waits for instantiated software images to become ready. Existing motion tests and runtime QML are unchanged. The cursor setting describes these capture fixtures only; it does not change keyboard behavior in the preview.

## Results and interpretation

Each between-process pair compares a later run against run zero, not all pairwise combinations. Each same-process pair compares two samples of the same scene separated by 100 ms. Counts are pairs with **any** differing RGBA pixel, without tolerance; byte-only means PNG bytes differ but decoded RGBA pixels match.

| Group | Before: same-process / pairs | Before: between-process / pairs | After initial Loader/cursor stabilization: same-process / pairs | After initial stabilization: between-process / pairs |
|---|---:|---:|---:|---:|
| Music | 0 / 35 | 14 / 28 | 0 / 35 | 6 / 28 |
| Tray | 40 / 40 | 15 / 32 | 0 / 40 | 0 / 32 |
| Wallpaper | 5 / 35 | 4 / 28 | 0 / 35 | 5 / 28 |
| Calendar | 27 / 35 | 0 / 28 | 0 / 35 | 3 / 28 |

None of these pairs was byte-only: every observed byte difference in these particular samples also had RGBA differences. The metadata-only control proves the method can distinguish that other case. The initial after-run used approximate `tryCompare`; it is retained here as an intermediate experiment, not claimed as the final fix. An additional three-run probe with an extra 50 ms after the observable final value still produced between-process differences: Music 9/14, Wallpaper 5/14 and Calendar 5/14, while all same-process pairs were equal. Waiting longer is therefore not established as a fix.

For example, after the initial stabilization, two `music-empty.png` runs differed at 21,418 pixels within `[435,28,845,191]`, maximum 8-bit channel delta 46; their SHA-256 hashes were `a9303371628634668c61e7b851c6c4c41847d89a9b42e99b73499e8d86059b52` and `c23669662a30114ae03215318301149e1b3db07a171297beda04262a91883c91`. [Before: Tray root difference](../../experiments/visual/preview/audit36/evidence/before-tray-root-difference.png) and [after: Music difference](../../experiments/visual/preview/audit36/evidence/after-music-empty-difference.png) are diagnostic highlights, not approved visual references or raw screenshots.

The remaining between-process pixel differences are **unexplained**. Observable Loader opacity, displayed panel and dimensions, selected state where checked, clock font and declared environment do not by themselves prove complete scene-state equivalence. Neither the renderer, cache nor fonts have been established as the cause. Do not treat matching final property values as proof that identical pixels were rendered or classify this as renderer nondeterminism until the rest of the state and render timing are controlled. The historic source/lab differences, Wallpaper mask backend limitation V32-01, Music artwork V23-04 and Tray keyboard V32-03 are separate issues.

The final **strict-opacity** experiment also used five independent runs:

| Group | Same-process differing pairs | Between-process differing pairs | Byte-only pairs |
|---|---:|---:|---:|
| Music | 0 / 35 | 11 / 28 | 0 |
| Tray | 0 / 40 | 4 / 32 | 0 |
| Wallpaper | 0 / 35 | 13 / 28 | 0 |
| Calendar | 0 / 35 | 3 / 28 | 0 |

For example, `tray-menu-second.png` differed at 2,672 pixels within `[530,34,738,259]`, and `wallpaper-empty.png` at 1,700 pixels within `[138,30,1141,169]`. Exact Loader-opacity checks, rather than a tolerance, did **not** eliminate between-process differences. Sampled same-process stability is useful but does not demonstrate cross-process stability. These observations leave **V32-02 PARTIALLY RESOLVED / P2**: two temporal fixture causes were addressed, while remaining pixel differences need further state/render investigation. No tolerance has been used to hide them. Results apply only to this environment and these instrumented cases, not to other Qt versions, devices, backends, scales, animation trajectories or original Minflair equivalence.

The next investigation should compare the complete effective ancestor opacity/transforms and rendered frame state immediately before grab, plus image readiness and focus/hover for the remaining divergent pairs, with the same controlled inputs across processes. It should not change the renderer or assets absent evidence. The five-run strict experiment preceded an additional assertion that the Wallpaper input has active focus; a separate two-run Wallpaper check exercised that assertion without changing the rendered state. The fixture cursor policy must be considered when comparing with older Wallpaper captures. Historical references, original Minflair source, the frozen Control Center implementation and the functional desktop were not modified.

## Final verification

`python -m unittest discover -s tests -v` completed with **14 Python passes**, **47 differential Qt passes and one known shadow skip**, **113 integrated Qt passes**, and **16 stage-35 compact Qt passes**; no failures. The known WidgetLoader warning and Wallpaper incubation QINFO remain. Each of the five final capture-pipeline processes per group exited successfully: the Music/Control fixture reported 15 Qt passes per run, Tray 10, Wallpaper 9 and Calendar 9. The standalone comparison controls passed. The diagnostic's final pre-grab state logging and manifest were separately exercised with two Calendar processes; they are instrumentation, not an additional claim of universal repeatability.

## Stage 37 — visual-state snapshots and render synchronization

### Baseline and method

The initial tree was clean on `main` at `00ce9095eceb3a59058542c40b56bbe1267ef184`, matching the fetched remote; the read-only Minflair checkout was clean at the pinned revision. The baseline had 14 Python passes, 47 differential Qt passes with the known shadow skip, 113 integrated and 16 compact Qt passes, no failures, and the existing WidgetLoader warning. The previous stage's results above remain historical.

`audit36/repeat.py` remains the single RGBA comparator. Its optional `--snapshot` instrumentation logs JSON immediately before each grab in the disposable fixture copy. It records the active item's ancestor chain through the scene: normalized QML type and object name, geometry, implicit size, opacity, visibility, clipping, scale, rotation, z, mapped origin and two mapped basis vectors, estimated ancestor-opacity product, Loader status, open progress, focus, hover where exposed, selection, scroll and selected child geometry/font/image state. The basis mapping captures the effect of explicit transforms without serializing QML transform objects or memory addresses. An array position identifies a node within that chain, not a globally stable item identity. Values are JSON numeric values without deliberate rounding. Selected children are inspected, not the whole scene graph; missing properties and internal renderer state are not evidence of equivalence.

Snapshots are stored by group, run, scenario and capture phase; `results.json` lists deterministic recursive property differences alongside pixel counts, bounding boxes and hashes. `--priority` runs only `music-empty`, `tray-menu-second`, `wallpaper-empty` and `calendar-three`, directly invoking the same Qt fixture in an isolated temporary HOME/XDG/offscreen process rather than the full capture script. `--original` uses the uninstrumented fixture; `--snapshot-extra` adds another state snapshot to expose timing perturbation. `--region --snapshot` crops each **full-scene capture** using the mapped bounds of the panel; it requires an axis-aligned unit transform and rejects unsupported transforms. It does not independently render an isolated component. A negative test verifies rejection of a non-unit transform; separate controls verify exact JSON comparisons, a tiny numeric change, string change, missing association, RGBA differences and metadata-only changes.

Reproduce with new output directories outside the lab:

```sh
python experiments/visual/preview/audit36/repeat.py --priority --snapshot --region --runs 5 --output /tmp/island37-regions
python experiments/visual/preview/audit36/repeat.py --priority --snapshot --sync-render --request-frame --runs 5 --output /tmp/island37-frames
python experiments/visual/preview/audit36/primitives.py --runs 5 --output /tmp/island37-primitives
```

### Qt behavior and instrumentation limits

Qt 6.12's [TestCase documentation](https://doc.qt.io/qt-6.12/qml-qttest-testcase.html) describes `grabImage`, `waitForPolish` and `waitForRendering`; it does not promise that equal QML properties imply equal scene-graph state. The installed `QtTest/TestCase.qml` delegates `grabImage` to `qtest_results`. The [Qt 6.12.0 implementation](https://github.com/qt/qtdeclarative/blob/v6.12.0/src/qmltest/quicktestresult.cpp) calls `QQuickWindow::grabWindow()` then crops using the item's local x/y and size. It also implements `waitForRendering` by waiting for a subsequent `frameSwapped` signal. A direct `grabImage()` of a nested panel therefore cannot be assumed to use mapped scene coordinates: an initial component-grab probe was invalidated and is not used as evidence. The mapped full-scene crops above preserve the original rendered composition, but are not an independent item render.

In the synthetic offscreen/software Music probe, `waitForPolish(scene)` returned true while `waitForRendering(scene)` timed out when no frame was requested. In the minimal primitive fixture, the static initial sample likewise returned false; after enabling an image, it returned true. These observations are consistent with the source's wait for a future signal, not proof of a backend defect. A further diagnostic explicitly calls `QQuickWindow.update()`, waits for polish across the window and then waits for the next `frameSwapped`. This remains a diagnostic experiment, not a global render-loop change or a proven synchronization fix; other Qt backends and actual compositor behavior were not tested.

### Observations and intervention

Five instrumented full-pipeline executions gave the following between-process categories (each later run compared with run zero); all listed state comparisons were equal for the instrumented subset:

| Group | Pixels differ / pairs | Snapshot differs / pairs |
|---|---:|---:|
| Music | 16 / 28 | 0 / 28 |
| Tray | 5 / 32 | 0 / 32 |
| Wallpaper | 5 / 28 | 0 / 28 |
| Calendar | 7 / 28 | 0 / 28 |

All corresponding same-process second samples had equal pixels and snapshots. In the priority cases, one Music pair differed at 21,418 pixels, `[435,28,845,191]`, max channel delta 46; Tray differed at 2,672 pixels, `[530,34,738,259]`, max 40; Wallpaper differed at 1,700 pixels, `[138,30,1141,169]`, max 32. Their instrumented snapshots had zero property differences. The priority Calendar case did not diverge in that five-run sample; other Calendar captures did. [Music snapshot and comparison](../../experiments/visual/preview/audit36/evidence/stage37-music-snapshot.json) preserve a specific mapped example; its 21,418 changed pixels all lie in the extracted 410×163 panel region. A common changed Music color was `(166,126,244,255)` versus `(167,126,245,255)`; this pattern motivates, but does not establish, a compositing or quantization hypothesis.

A separate minimal Rectangle/Text fixture, with an additional synthetic Image case, produced zero differing pixels in four comparisons to the first of five processes per case. This constrains the tested primitive compositions only: it does not reproduce the complete Island hierarchy, animation lifecycle or scene graph. Font family Geist was observed for the selected clock text; glyph fallback and all other rendered nodes were not exhaustively inspected.

A controlled diagnostic temporarily set the loaded item's opacity to 0.5 and immediately restored its original value before grabbing; this can break a QML binding and was confined to a disposable fixture. It did **not** eliminate cross-process differences (Music 3/4, Wallpaper 2/4); it is not a product correction. On separate five-process priority runs, original fixtures produced Music 1/4 and Wallpaper 4/4 differing pairs; the existing instrumented repeat produced Music 1/4 and Wallpaper 0/4; an additional snapshot produced Music 0/4 and Wallpaper 2/4. Tray and Calendar were 0/4 in these short priority runs. These are small uncontrolled-frequency samples, not evidence that logging causes or fixes the difference. The full-pipeline sample above did reproduce Tray and other Calendar cases.

No production QML, animations, original source or historical PNGs were changed. Snapshots equal with pixels different means only that the **recorded** properties matched; it does not prove a renderer bug. Remaining possibilities include unobserved child/scene-graph state and render or composition state. Neither opacity intervention, extra logging, scene-item polish nor a requested frame has yet established a causal correction. V32-02 remains **PARTIALLY RESOLVED / P2**; Visual v1 remains unapproved.

The final window-level polish/requested-frame probe completed in all five processes for each priority group: both checks reported true. Between-process pixel differences nevertheless remained in Music **1/4** and Wallpaper **2/4**; Tray and Calendar were **0/4**. All recorded snapshots matched. Thus this documented synchronization is observable, but is not sufficient to close V32-02 in these samples.

| Contract | Result | Evidence or restriction |
|---|---|---|
| Instrumentation | PASS, scoped | Selected ancestors and children, effective mapped geometry and opacity are captured; the graph and renderer internals are not exhaustive. |
| State comparison | PASS | Exact recursive comparison and scenario/phase association have positive and negative controls. |
| Rendering | PARTIAL | Qt source and frame signals examined; requested frames and window polish were observed, but did not eliminate divergence. |
| Isolation | PARTIAL | Mapped regions retain full composition; simple separate primitives were stable. The full panel was not independently rendered under equivalent conditions. |
| Causality | PARTIAL | No new root cause established; temporary opacity intervention and logging changes did not prove a fix. |
| Stability | FAIL in tested scope | Between-process RGBA differences persist in priority Music and Wallpaper, and other cases in the larger run. |
| Pixels | PASS | Exact RGBA comparison, pixel count and bounds with no tolerance; metadata-only control retained. |
| Regression | PASS within existing tests | Full isolated suite and targeted capture checks are reported below; no runtime UI changes. |
| Safety | PASS within lab | Temporary synthetic Qt windows, isolated HOME/XDG and inaccessible D-Bus; no live desktop services. |

Recommended next work: inspect the software scene-graph composition/render-node opacity or pixel format path using an isolated, version-matched Qt probe, or compare equivalent source and rendered frame state with a verifiable barrier. Treat render-node caching/quantization as a hypothesis until independently demonstrated; do not alter global opacity, assets, the backend or the UI to force equivalence.

Final isolated verification: **15 Python tests passed**, including two comparator-control methods; **47 differential Qt tests passed with the existing one shadow skip**, **113 integrated Qt tests passed**, and **16 compact Qt tests passed**, with no failures. The pre-existing WidgetLoader property-cache warning and Wallpaper incubation QINFO remain. The primitive and priority capture experiments are separate from these totals. The failed no-frame `waitForRendering` probe is an observed diagnostic result, not a suite pass or a reason to force a production change.

## Stage 38 — bounded software composition investigation

### Baseline and environment

The starting `main` was clean at `34978333e75ac201be6004164742529165d8fc57`, synchronized with the fetched remote; the read-only Minflair checkout was clean at the pinned revision. Baseline: 15 Python passes; 47 differential Qt passes with one known software-shadow skip; 113 integrated and 16 compact Qt passes; no failures. The pre-existing WidgetLoader warning and Wallpaper incubation messages remained. Experiments used Qt/QtTest 6.12.0, offscreen/software, scale 1, Python 3.14.10, ImageMagick 7.1.2-36 Q16-HDRI, `LANG=C`, temporary HOME/XDG and inaccessible D-Bus. Only synthetic images and states were used.

### Relevant composition and pixel path

The Music fixture's declared scene background is `#292630`, Island background `#030107`, artwork gradient endpoints `#765091` and `#30243e`, foreground `#d1d1d1`, and accent `#a77ef5`. The artwork is rounded with antialiasing, overlays a glyph, and shares a clipped content hierarchy with text and controls. The recorded stage-37 priority snapshot showed a 164×164 artwork at `[435,28]` with integer mapped origin, unit basis, and unit opacity in the **instrumented** chain. This does not establish integer coordinates, opacity or state of every descendant or scene-graph node. The actual pixel after rasterization, blending and antialiasing is not automatically identical to any declared source color.

The [Qt 6.12 Quick Test implementation](https://github.com/qt/qtdeclarative/blob/v6.12.0/src/qmltest/quicktestresult.cpp) obtains a `QImage` through `QQuickWindow::grabWindow()`, exposes channel samples from that image and saves it through `QImageWriter`. The [Qt PNG handler](https://github.com/qt/qtbase/blob/v6.12.0/src/gui/image/qpnghandler.cpp) handles several formats directly and converts rows for other formats. The [QImage documentation](https://doc.qt.io/qt-6.12/qimage.html) defines premultiplied formats, but the specific in-memory `QImage::format()` and any intermediate conversions for these captures were not exposed by the QML test API and were not established. No extra C++ application was introduced. Both sampled PNGs had IHDR depth 8 and color type 2 (RGB); after ImageMagick decoding to 8-bit RGBA their alpha values were all 255. That does not rule out intermediate transparency or premultiplication.

Five independent processes per priority case additionally logged two `QuickTestImageObject` pixel-channel samples **before** `save()`. All 20 such samples across Music and Wallpaper matched their corresponding decoded PNG pixels. Music `[447,28]` varied between `[117,80,144,255]` and `[118,80,145,255]`; `[646,35]` varied between `[77,74,83,255]` and `[96,94,99,255]`. Wallpaper `[142,30]` varied between `[27,24,32,255]` and `[27,24,33,255]`; `[216,45]` varied between `[79,77,84,255]` and `[102,101,104,255]`. Thus differences at these particular points already existed in the Qt-exposed image before PNG encoding; this does not identify whether they arose in scene state, rendering, `grabWindow`, image copying or the channel accessor. It does not prove a defect in Qt or exclude conversion issues at other pixels.

### Exact pixel distribution and spatial observations

With five independent priority runs, Music differed from run zero in **2/4** pairs and Wallpaper in **1/4**; all same-process repeated pairs and selected snapshots matched. No tolerance was applied. For one representative Music pair, **21,418** pixels differed, bounds `[435,28,845,191]`, max channel difference **46**. Of those, **19,593** had maximum per-pixel channel delta exactly 1, and **1,825** had a delta greater than 1. Changed channel counts were R 12,646; G 8,149; B 13,715; A 0. Using the snapshot's artwork rectangle as a spatial partition, 18,005 delta-1 and 7 greater-than-1 pixels were inside it; 1,588 delta-1 and 1,818 greater-than-1 pixels were outside. The broad artwork distribution includes the gradient, whereas the greater deltas occur mainly in metadata/control regions. This is spatial correlation, not a classification of every pixel by QML node.

For one Wallpaper pair, **1,700** pixels differed, bounds `[138,30,1141,169]`, max channel difference **32**: 302 pixels had max delta 1 and 1,398 exceeded 1. Changed channel counts were R 1,658; G 1,668; B 1,651; A 0. An approximate search-bar rectangle contained 232 delta-1 and 768 greater-than-1 pixels; the remaining gallery/empty-state area contained 70 and 630 respectively. No sampled alpha values differed. A common Music color changed from `(167,126,245,255)` to `(166,126,244,255)` at 1,618 pixels, including a uniform accent fill; differences are therefore not confined to rounded edges. The presence of channel deltas greater than 1 prevents treating the result as generic one-level quantization noise. [Recorded histograms and hashes](../../experiments/visual/preview/audit36/evidence/stage38-summary.json) preserve these examples. Alpha, RGB, borders and all channels remain part of the exact comparison.

### Minimal compositions and controlled intervention

The existing primitive fixture was extended with four static scenes: an opaque uniform field; fixed alpha overlays; a rounded gradient; and a reduced Music-like gradient, clipped card, text and control. Three-process initial and five-process follow-up runs were identical in all four variants (0/2 and 0/4 differing pairs, respectively). The earlier two primitive/image controls also remained identical. A representative alpha-overlay interior captured `(118,88,173,255)` over the declared backgrounds; this is a measured result, not an assertion about Qt's color-space or rounding algorithm. The reduced scene does not include every Loader, layout, render node or lifecycle condition of the Island; its stability does not establish universal software-renderer determinism.

A single intervention changed only the two Music artwork gradient stops to the same `#54406a` value **in a disposable laboratory copy**, preserving the functional component and the rest of the composition. In five processes, one of four comparisons differed: **4,418** pixels, max channel delta **46**; 2,600 pixels had max delta 1 and 1,818 exceeded 1. The corresponding artwork region contained 1,012 one-level changes; outside it were 1,588 one-level and 1,818 larger changes. In the sampled original divergent pair, the artwork region had 18,012 changes and the outside region had the same 3,406 distribution. This intervention demonstrates that replacing the gradient changes the spatial distribution of these sampled differences, but it did **not** eliminate them or establish the root cause; the intermittent rates and changed visual input prevent a causal claim about the renderer. The unmodified Music run above independently reproduced the original condition. No runtime correction or asset replacement was justified.

Reproduce with fresh output directories outside the laboratory:

```sh
python experiments/visual/preview/audit36/primitives.py --runs 5 --output /tmp/island38-primitives
python experiments/visual/preview/audit36/repeat.py --priority --groups music wallpaper --snapshot --region --runs 5 --output /tmp/island38-scenes
python experiments/visual/preview/audit36/repeat.py --priority --groups music wallpaper --snapshot --sample-pixels --runs 5 --output /tmp/island38-presave
python experiments/visual/preview/audit36/repeat.py --priority --groups music --snapshot --region --probe-flat-artwork --runs 5 --output /tmp/island38-flat
```

The `--sample-pixels` option checks each logged pre-PNG sample against the corresponding decoded PNG and records the values. `--probe-flat-artwork` is limited to the Music priority case, copies the lab first, and records before/after source hashes. The exact comparator now reports per-channel and per-pixel-maximum absolute-delta histograms; a new two-pixel control verifies counts including alpha and a multi-level channel change. No tolerances were added.

### Evidence policy and disposition

* **A — deterministic evidence:** a specific fixture, state and declared environment whose decoded pixels matched over the stated repetitions (for example these four minimal scenes over five processes). Exact comparison is valid only within those tested conditions; it is not a universal promise across Qt versions or machines.
* **B — visually comparable, non-deterministic evidence:** a specific documented fixture with observed or intermittent pixel divergence, including the priority Music and Wallpaper cases here. Use for qualitative inspection and measured geometry when backed by layout/property tests; do not use as an exact golden image. Other scenarios require their own evidence before classification.
* **C — insufficient evidence:** historical or other captures without adequately documented revision, fixture state or rendering conditions. Reproduce them under controlled conditions before using them to assert fidelity. A committed PNG alone does not establish determinism.

The investigation did not identify a root cause or justify a functional change. **V32-02 remains PARTIALLY RESOLVED / P2.** This bounded investigation can stop: other visual work may proceed using the evidence policy above while exact golden comparisons for category B remain deferred. No global renderer, animation, Music/Wallpaper component, Control Center, original Minflair file or historical reference was modified. V32-01 and other Visual v1 gates remain separate.

Final isolated suite: **16 Python passes**, **47 differential Qt passes with one known shadow skip**, **113 integrated Qt passes** and **16 compact Qt passes**, with no failures. The existing WidgetLoader warning and Wallpaper incubation messages remain. The separate minimal and priority capture experiments are not included in these suite counts.
