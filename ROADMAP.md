# MyArchLinux Roadmap

This is the concise phase plan and current defect register. See [PROJECT_STATE.md](PROJECT_STATE.md) for the project snapshot and the [active round](docs/project/current-task.md) for the work to resume. The [visual audit](docs/visual/island-visual-v1-audit.md) and linked reports contain evidence. Historical register entries may be superseded by later stage updates. Priorities are impact classifications, not deadlines.

## Development phases

1. **Minflair visual reverse engineering — ongoing:** source and behavior have been investigated, but effects and other questions remain.
2. **Visual specification and experimental validation — current:** Island Visual v1 has experimental coverage of all eleven named panels; the quality gate remains open. Research and specification overlap.
3. **Project-owned shell — future:** incremental implementation requires explicit authorization and an approved architecture; Quickshell/QML remain under evaluation.
4. **Arch Linux environment and integration — future:** service, application and system integration require separate authorization and decisions.
5. **Performance, usability, reliability and maintenance — ongoing principles and future refinement:** claims require comparable measurements.

## Defect register

Statuses incorporate later updates to the historical audit; resolved means only the documented scope. The quality gate still contains a Stage 32-era V23-02 OPEN statement; the later Stage 35 compact-geometry update supersedes it. Evidence links describe the original observations and any subsequent updates.

| ID | Area and status | Priority | Dependency and next action |
|---|---|---|---|
| [V23-01](docs/visual/island-visual-quality-gate.md) | Notification body overflow: **resolved** | High (historical) | Preserve positive and negative bounds tests. |
| [V23-02](docs/visual/island-compact-geometry.md#stage-35--risk-based-compact-accessibility-validation) | Compact geometry: **resolved within synthetic experimental scope** | P1 historically | Keep compositor and physical multi-output limitations separate. |
| [V23-03](docs/visual/island-icon-fidelity.md#stage-45--consolidated-icon-audit) | Icon fidelity: **partially resolved; active refinement concluded** | P2 | Acceptance of remaining deviations needs user review; resume only on a concrete priority defect or request. |
| [V23-04](docs/visual/island-control-music-experiment.md#v23-04-synthetic-cover-art) | Music artwork: **resolved for the synthetic cover** | P2 | Keep the private RHI mask controls and the software stand-in. |
| [V23-05](docs/visual/island-dashboard-experiment.md#v23-05-update-status-states) | Dashboard card fidelity: **partially resolved** | P2 | Contribution wheel and fades plus update-status states validated. Profile and quote details and matched raster remain open. |
| [V23-06](docs/visual/island-transient-experiment.md#v23-06-replacement-motion) | Transient notification appearance/motion: **partially resolved** | P2 | Replacement roles and timing validated in the synthetic preview. Compare body appearance and matched reference motion; preserve V23-01 fix. |
| [V23-07](docs/visual/codex-shadow-diagnostics.md#private-wayland-island-shadow-comparison) | Motion and shadows: **partially resolved** | P2 | Island shadow samples validated on both private RHI backends. Convex layers and broader motion remain open. |
| [V23-08](docs/visual/island-visual-quality-gate.md) | Detail capture framing: **resolved** | Low (historical) | Preserve framing and timer-bar controls. |
| [V32-01](docs/visual/island-wallpaper-experiment.md#private-wayland-validation) | Wallpaper mask/gradient validation: **resolved in private CPU-RHI scope** | P2 | Keep software fallback and retain OpenGL/Vulkan controls. Physical GPU and production integration are outside this result. |
| [V32-02](docs/visual/island-capture-reproducibility.md) | Capture reproducibility: **partially resolved; investigation suspended** | P2 | Use A/B/C evidence policy; do not restart automatically. |
| [V32-03](docs/visual/island-tray-menu-experiment.md#v32-03-keyboard-navigation) | Tray keyboard navigation: **resolved in the synthetic preview** | P2 | Preserve the Qt key-event coverage. Compositor focus remains part of V32-04. |
| [V32-04](docs/visual/island-visual-v1-audit.md) | Runtime host, layer-shell and multi-output: **pending separate authorization** | P2 | Define isolated runtime tests and output ownership without touching active session. |
| [V32-05](docs/visual/island-system-usage-experiment.md#v32-05-icon-refinement) | System Usage selectors and icons: **partially resolved** | P2 | Device marks and chevrons validated locally. Full selector styling and upstream raster differences remain open. |
| [V32-06](docs/visual/island-visual-v1-audit.md) | Palette and typography: **open** | P3 | Measure comparable colors and font metrics before changing roles. |

## Proposed sequence

1. V23-06 — remaining transient notification appearance and matched motion.
2. V23-05 — remaining Dashboard cards.
3. V32-05 — remaining System Usage selector styling.
4. V23-07 — Convex layers and broader motion.
5. V32-06 — palette and typography.

Codex uses this provisional order, current evidence and the owner's authorized scope to select the next task. The GUI effect scope passed through a separate private Wayland route after the Stage 46 offscreen block. V32-02 is suspended. V32-04 requires a separate runtime-integration decision. Island Visual v1 has not passed its [quality gate](docs/visual/island-visual-quality-gate.md).
