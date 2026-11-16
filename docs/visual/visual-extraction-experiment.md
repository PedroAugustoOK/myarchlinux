# Visual extraction and differential validation

Reference Minflair commit `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, inspected 2026-11-15. [Laboratory and hashes](../../experiments/visual/README.md) · [GPLv3 decision](../decisions/0001-visual-reuse-gplv3.md). The reference files are unchanged, while the adapted files are experimental modified derivatives. No real shell or session was started. The upstream remote HEAD was also checked and matched the pinned commit at this inspection; no new revision was incorporated.

## Adaptations and dependencies

| Component | Original dependencies and actual purpose | Experimental changes and reason | Cost and risks |
|---|---|---|---|
| ConvexShape | QtQuick, QtQuick.Shapes `Shape`/`PathSvg`, QtQuick.Effects `MultiEffect`; Theme supplies fill, shadow and dark/light alpha; Constants supplies flare/radius/bezel and color duration; HyprlandService supplies shadow enabled/range; DisplayProfileService and SystemInfoService gate shadow. `qs.Core.Components` is imported, but no referenced type is used in this file. The path itself uses only arguments. | Remove Minflair singleton imports; expose resolved fill, shadow color/dark flag, compositor shadow, policy permission, range and color duration as inputs; default the prior size constants to 16/8 and duration to 250. The original `getPath` and Shape/PathSvg calculation are retained. | Callers now own updating all inputs. Literal defaults match inspected values, not automatically any future upstream theme/animation adjustment. Mapping dark alpha, game mode, power mode and shadow configuration is the integrator's duty. A missing/incorrect input can change appearance. Original could instead be retained with its services; isolated inputs reduce coupling at a real integration cost. |
| IslandBackground | QtQuick Rectangle and Effects via ThemedShadow; Theme background; Constants color duration; services determine shadow visibility, blur, spread and color. Default `content` aliases the slot's `data`. Color Behavior belongs here; pill expansion and size/radius animation belong to callers. | Replace the helper with its equivalent `RectangularShadow` structure and externally supplied background, shadow color, enabled/policy, range, spread and color duration; retain fill geometry, antialiasing, content alias and color Behavior. | Inlining one tiny shadow helper avoids importing whole services, but its equivalence under real renderer/effects remains unproven. The original helper is preserved separately for differential reference. Shadow clipping, alpha, animation interruption and GPU rendering need further tests. |

No Quickshell API is directly used by these two files; both do rely on QtQuick/Effects and Convex additionally Shapes. They do not establish independence from their **hosts**, layer-shell, services feeding inputs, or a future shell. `enableShadow=false` is not a general proof about shadow behavior. No fonts or SVGs are required by these two base components.

## Differential findings

`tests/qml/tst_visual_differential.qml` instantiates reference and modified objects in the same Qt Quick Test and compares:

- **Convex paths:** exact returned SVG path strings for eight tuples: standard, narrow/wide center, expanded center, asymmetric dimensions, very small geometry, and nonpositive width/height. This compares every generated coordinate and command within those inputs; the latter invalid extents both return empty. Very small positive or inconsistent parameters are *not* rejected by source and need not describe a valid/non-overlapping contour. Equality is not proof for all possible inputs, and there is no new parameter validator.
- **Convex raster:** 200×40 with shadow disabled, same default geometry and same black fill; then both colors changed to `#2e7799` and sampled after 350 ms. All sampled RGBA channels matched exactly under the same software backend, not merely a threshold.
- **Island raster:** 120×36 default radius, 90×48 with radius 8, a changed fill, and synthetic red child using the content slot. Both use shadow disabled. Sampled RGBA channels match exactly and the test checks nonempty output. Alias child count and parent dimensions also agree. These are generated synthetic tests, not screenshots of Minflair, and no image artifacts are published.

**Rendering scope:** Qt Quick Test `grabImage` on Qt 6.12.0, `QT_QPA_PLATFORM=offscreen`, `QT_QUICK_BACKEND=software`, no scale override, no fonts. QML logical dimensions and pixel loop are those in fixture; explicit device-pixel-ratio, compositor-specific scaling and GPU are not validated. Same-run, same-backend exact-pixel equality has no arbitrary threshold, but cannot show whether the software backend faithfully reproduces the live Qt scene graph. No samples with shadows enabled; color intermediate frames, interruptions and zero-duration Convex transition are not compared. The Island zero-duration color setting is sampled only after change, not a timing proof. Size/radius transition belongs to parent and is not exercised. Lifecycle is limited to test object creation and cleanup. Shadow shape/blur/spread/alpha, partial opacity, clipping, GPU/Wayland and real host behavior remain pending.

The initial raster equality appeared to pass, but a positive color assertion exposed that the test container was invisible and both captures were white. Those results were invalidated. After setting the container visible, the fixture checks for an actual blue Convex fill and pink Island fill in addition to exact comparison; the corrected comparisons pass. This is a test-fixture correction, not a modification of upstream code.

## Reuse recommendations

| Candidate | Recommendation | Evidence and conditions |
|---|---|---|
| ConvexShape | **SUITABLE WITH CONDITIONS** for continued experimentation, not production | Path equality for sampled cases and two same-backend rasters; preserve fill/geometry and verify shadows, animation, host input mapping and renderers before acceptance. |
| IslandBackground | **SUITABLE WITH CONDITIONS** for continued experimentation, not production | Sampled shadow-free capsules and content match; shadow helper was inlined, so validate effects and dynamic policy mappings before reuse. |

The experiment demonstrates a concrete reduction of direct upstream service coupling, not a proven performance improvement or complete time savings. Both variants require explicit input wiring and continued upstream-diff/license maintenance; reimplementation from scratch would need independent geometry and fidelity verification. Keeping originals with narrowly supplied theme/service inputs remains a valid alternative.

## Next candidates — qualitative, not permission to copy

1. **IslandLeftPill / CenterPill / RightPill:** high motion value, high state/service coupling and medium/high isolation risk; investigate one controlled interaction at a time after effects and host decisions.
2. **ConvexCenter:** high geometry/motion value and high loader/state coupling; compare its transitions after the basic Convex shadow is validated.
3. **SvgIcon and shared typography/buttons:** medium/high shared value but dependencies on font, Qt effects and asset rights; review individual provenance before copying.
4. **ConvexBar / IslandBar:** high composition value but high service and host coupling; postpone until smaller contracts and architecture are approved. No bulk extraction.

## Validation record

Run `python -m unittest discover -s tests -v`. Python 3.14.10, Qt/QtTest 6.12.0, offscreen/software, temporary HOME/XDG, nonexistent D-Bus endpoint, local stubs. Final run: 8 Python tests passed, 0 failed, 0 skipped; nested Qt Quick Test reported 21 passed, 0 failed, 0 skipped (including setup/cleanup). Earlier positive-color checks exposed the invisible-fixture issue and failed until the fixture was fixed; any skip of the QML test invalidates these results. QML emits an existing `WidgetLoader.enabled` override warning. The test copies the pinned, clean AppState/WidgetLoader from the checkout but tests the checked-in reference visual components; SHA-256 assertions protect the latter. Reference-file hashes, source revision and source-clean checks do not certify graphical assets, whole-project authorship, or actual installed appearance. No live session/configuration/services are accessed by the Qt fixture; separate existing tests operate only on temporary Git and filesystem fixtures.
