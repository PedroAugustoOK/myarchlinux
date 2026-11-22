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
