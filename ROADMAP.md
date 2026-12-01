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
| [V23-04](docs/visual/island-control-music-experiment.md) | Music artwork: **open** | P2 | V32-01 mask evidence; compare rights-cleared synthetic artwork. |
| [V23-05](docs/visual/island-dashboard-experiment.md) | Dashboard card fidelity: **open** | P2 | Map high-visibility source contracts and compare bounded fixtures. |
| [V23-06](docs/visual/island-transient-experiment.md#v23-06-replacement-motion) | Transient notification appearance/motion: **partially resolved** | P2 | Replacement roles and timing validated in the synthetic preview. Compare body appearance and matched reference motion; preserve V23-01 fix. |
| [V23-07](docs/visual/island-visual-v1-audit.md) | Motion and shadows: **open; validation incomplete** | P2 | Compatible backend, sampled trajectories and interruption tests; software shadow skip remains. |
| [V23-08](docs/visual/island-visual-quality-gate.md) | Detail capture framing: **resolved** | Low (historical) | Preserve framing and timer-bar controls. |
| [V32-01](docs/visual/island-wallpaper-experiment.md) | Graphical mask/gradient validation: **open; Stage 46 environment blocked** | P2 | Isolated Qt Quick Test observed software despite OpenGL request; establish compatible backend and positive/negative controls; retain software fallback. |
| [V32-02](docs/visual/island-capture-reproducibility.md) | Capture reproducibility: **partially resolved; investigation suspended** | P2 | Use A/B/C evidence policy; do not restart automatically. |
| [V32-03](docs/visual/island-tray-menu-experiment.md#v32-03-keyboard-navigation) | Tray keyboard navigation: **resolved in the synthetic preview** | P2 | Preserve the Qt key-event coverage. Compositor focus remains part of V32-04. |
| [V32-04](docs/visual/island-visual-v1-audit.md) | Runtime host, layer-shell and multi-output: **pending separate authorization** | P2 | Define isolated runtime tests and output ownership without touching active session. |
| [V32-05](docs/visual/island-system-usage-experiment.md) | System Usage selectors and icons: **open** | P2 | Compare selector bounds, inputs and rights-reviewed visual fixtures. |
| [V32-06](docs/visual/island-visual-v1-audit.md) | Palette and typography: **open** | P3 | Measure comparable colors and font metrics before changing roles. |

## Proposed sequence

1. V32-01 — safely assess an isolated graphics backend and masks; stop that experiment if unavailable.
2. V23-04 — Music artwork after suitable mask evidence.
3. V23-07 — shadows, effects and motion.
4. V23-06 — transient notification fidelity.
5. V23-05 — Dashboard.
6. V32-05 — System Usage.
7. V32-06 — palette and typography.

Codex uses this provisional order, current evidence and the owner's authorized scope to select the next task. V32-01 remains blocked in the environment tested in Stage 46. V32-02 is suspended. V32-04 requires a separate runtime-integration decision. Island Visual v1 has not passed its [quality gate](docs/visual/island-visual-quality-gate.md).
