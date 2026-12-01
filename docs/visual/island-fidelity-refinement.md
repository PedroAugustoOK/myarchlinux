# Island fidelity refinement — stage 16

This remains an experimental partial preview, not IslandBar or a shell. The reference is Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. Existing stage 15 references remain in `experiments/visual/preview/references/stage15/`. Source, license and hashes of all three new reference files are in the [laboratory inventory](../../experiments/visual/README.md); they were copied byte-for-byte on 2026-11-16. Upstream declares GPLv3 and the laboratory includes its license; no file-specific author notice was found. This does not establish rights to external SVGs or fonts.

## Prioritized changes and limits

1. **Logo:** `Core/Components/AnimatedMinflair.qml` supplies the original inline PathSvg and two Shape layers. The derivative keeps paths, colors, transforms, intro and periodic animations; theme, duration and policy data become explicit properties. The preview passes its animation setting without real services. Disabling animation while the intro is in progress explicitly stops and restores the final static transforms; this intentional deviation prevents an invisible logo in deterministic captures. The original and adapted static vectors, dimensions and rendered pixels were compared in Qt Quick Test, with a positive content check. Intro completion and disabling during intro were executed; the original periodic animation remains source-preserved but was not temporally compared. Changing the disable behavior is a small tradeoff for a reliably visible preview; it can be revisited if production requirements differ.
2. **Workspaces:** `Modules/Bar/Components/Workspaces.qml` mixes Hyprland operations and presentation. The preview implements only the compact visual contract: active 18×6, inactive 6×6, spacing 5, source-derived occupancy opacities, 250 ms width and 150 ms color/scale transitions. A five-item deterministic model and `J` selection have no compositor connection. The exact source visibility/count policy and live interaction are not reproduced. Tests cover dimensions, occupancy and interrupted animated selection; there is no pixel comparison with the complete original component.
3. **Right media:** `MiniCavaBars.qml` was inspected and preserved; the synthetic visualizer uses four 2-wide bars, gap 2, radius 1, controlled heights and the source's 100 ms OutQuad height behavior. No Cava, audio or MPRIS is accessed. Album art, control symbol and tray remain synthetic. `IslandMediaArt`, `SvgIcon` and `SystemTrayGroup` were inspected as needed; no `tune.svg`, `music.svg`, image, icon library or font was copied because the relevant external provenance remains unresolved. No claim is made that the synthetic children are pixel-identical to the originals.

## Evidence matrix

| Element | Status and evidence |
|---|---|
| Logo vector | SOURCE-PRESERVED in the reference and adapted path; GEOMETRY-VERIFIED and RASTER-VERIFIED in isolated software fixtures. Intro endpoints exercised; full temporal and periodic motion PENDING. |
| Workspaces | Source-derived partial geometry GEOMETRY-VERIFIED with synthetic state; SYNTHETIC model, original-component raster and exact live visibility policy PENDING. |
| Right visualizer | Source-derived dimensions and easing, SYNTHETIC levels and art; original-child raster and audio motion PENDING. |
| Left/right pills, clock, background | Existing adapted original and differential tests retained; center is partial source-contract composition. Complete Island and live-host fidelity PENDING. |
| Pill transitions | Existing three-target open, close and interrupted-transition tests pass; MOTION-VERIFIED only for tested state/endpoints, not frame-by-frame equivalence or FPS. |
| Shadows | PENDING: offscreen software independent shadow precondition remains unmet; the graphics-window capture has shadows disabled. No original/adapted OpenGL shadow comparison was performed. |

## Rendering and reproduction

`python -m unittest discover -s tests -v` uses isolated offscreen/software Qt 6.12.0. Nine Python tests passed; nested differential QML: 43 passed, 0 failed, 1 skipped (unobservable shadow); integrated preview QML: 11 passed, 0 failed, 0 skipped. An existing QML warning says the synthetic WidgetLoader `enabled` property overrides a base member. A skip is not a pass. `experiments/visual/preview/capture.sh` produces 16 validated images using fixed inputs, 1× scale and Geist resolved in that environment; half-progress frames are direct samples, not temporal proof. The captures do not represent real services or personal desktop content.

`experiments/visual/preview/graphics-probe.sh` opens one temporary normal window, captures its synthetic QML item, and exits. On the inspected Wayland session, Qt 6.12.0's attached `GraphicsInfo.api` reported OpenGL; the compositor chose a 940×1016 capture at display scale 1. Neither GPU identity nor hardware acceleration was established. It does not prove shadows or compare raster equality across renderers. See [Qt GraphicsInfo](https://doc.qt.io/qt-6.12/qml-qtquick-graphicsinfo.html) and [preview instructions](../../experiments/visual/preview/README.md). The full composition remains synthetic in important areas; compact widths can still overlap as previously documented. The earlier user report of smoothness is not a post-change benchmark.

## Paired logo motion

The [paired Qt fixture](../../tests/qml/tst_logo.qml) now samples both
preserved and adapted logo layers every 20 ms. The intro uses duration
factor 0.5 and a 75 ms stagger. It requires visible scale rise, a
main-star lead, overshoot of both shapes and exact settled transforms.
The periodic fixture uses equal 150 ms pauses and 360 ms rotations.
It checks intermediate counter-rotation, overshoot in both directions
and the static reset before the next cycle.

Both fixture durations are compressed to keep offscreen validation
bounded. Measured layer rotations agree within five degrees and scales
within 0.02. The existing static raster and the logo's lab-specific
reduced-motion and restart checks still apply. This compares the
individual component under matched inputs and does not measure
session startup, physical performance or rendered intermediate pixels.

The complete isolated suite reported 17 Python, 73 differential Qt,
146 integrated Qt and 16 compact Qt passes, zero failures and the
known differential software-shadow skip.
