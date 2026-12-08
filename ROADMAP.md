# MyArchLinux Roadmap

This is the concise phase plan and current defect register. See [PROJECT_STATE.md](PROJECT_STATE.md) for the project snapshot and the [active round](docs/project/current-task.md) for the work to resume. The [visual audit](docs/visual/island-visual-v1-audit.md) and linked reports contain evidence. Historical register entries may be superseded by later stage updates. Priorities are impact classifications, not deadlines.

## Development phases

1. **Minflair reverse engineering — learning reference:** use the inspected source and behavior to study Quickshell and QML.
2. **Island Visual v1 — learning laboratory:** the preserved preview has experimental coverage of all eleven named panels. The [visual specification](docs/visual/minflair-visual-specification.md#current-island-visual-v1-evidence) summarizes the measured contracts and open review choices. The quality gate remains open.
3. **Project-owned Quickshell design — ready for review:** the [complete design index](docs/visual/straight-bar/completion/README.md) maps the straight bar and 19 preview surfaces to shortcuts and evidence. Review uses the [standalone Qt preview](README.md#run-the-straight-bar-preview).
4. **Arch Linux environment and integration — initial desktop session configured:** the [standalone Hyprland session](docs/project/arch-reinstall.md#try-the-myarch-hyprland-configuration) launches the bar and exposes the application launcher, theme and wallpaper galleries, the live monitor settings panel, and basic window and workspace controls. The [active round](docs/project/current-task.md) records verification and the next acceptance check. Physical Bluetooth discovery and reconnect diagnostics are deferred. The [nested pilot](docs/visual/straight-bar/runtime-pilots.md#run-the-nested-pilot-on-omarchy) remains available for the Omarchy workstation.
5. **Graphical login — owner concept pending review:** review the proposed greetd and Quickshell/Qt screen after the manual desktop and browser check. Use the [active round](docs/project/current-task.md) for the scope and next action.
6. **Performance, usability, reliability and maintenance — ongoing principles and future refinement:** claims require comparable measurements.

## Defect register

Statuses incorporate later updates to the historical audit; resolved means only the documented scope. The quality gate still contains a Stage 32-era V23-02 OPEN statement; the later Stage 35 compact-geometry update supersedes it. Evidence links describe the original observations and any subsequent updates.

| ID | Area and status | Priority | Dependency and next action |
|---|---|---|---|
| [V23-01](docs/visual/island-visual-quality-gate.md) | Notification body overflow: **resolved** | High (historical) | Preserve positive and negative bounds tests. |
| [V23-02](docs/visual/island-compact-geometry.md#stage-35--risk-based-compact-accessibility-validation) | Compact geometry: **resolved within the documented synthetic scope** | P1 historically | Selected offscreen checks passed at scales 1.25, 1.5 and 2. The later Calendar shell overflow at height 360 was [reproduced and corrected](docs/visual/island-compact-geometry.md#calendar-shell-at-height-360). Compositor and physical multi-output coverage remain separate. |
| [V23-03](docs/visual/island-icon-fidelity.md#stage-45--consolidated-icon-audit) | Icon fidelity: **partially resolved; active refinement concluded** | P2 | Acceptance of remaining deviations needs user review; resume only on a concrete priority defect or request. |
| [V23-04](docs/visual/island-control-music-experiment.md#v23-04-synthetic-cover-art) | Music artwork: **resolved for the synthetic cover** | P2 | Keep the private RHI mask controls and the software stand-in. |
| [V23-05](docs/visual/island-dashboard-experiment.md#paired-dashboard-composition) | Dashboard card fidelity: **partially resolved** | P2 | Paired card roles, contribution-grid fades, input and refresh positioning, and wide/vertical composition measured. The [wide raster samples](docs/visual/island-dashboard-experiment.md#wide-dashboard-raster-samples) quantify remaining differences. [Compact keyboard checks](docs/visual/island-dashboard-experiment.md#compact-dashboard-keyboard-controls) cover the grid, Updates button and quote. |
| [V23-06](docs/visual/island-transient-experiment.md#synthetic-artwork-replacement-demo) | Transient notification appearance/motion: **partially resolved** | P2 | Matched text, replacement and hover timing, pointer gestures, plus source and synthetic artwork masks validated. The extra app line, fixed artwork size and B-to-A direction are documented differences. |
| [V23-07](docs/visual/island-center-expansion.md#paired-island-host-handoff) | Motion and shadows: **partially resolved** | P2 | Shadows, pills, OSD capsule, logo, Music bars, track hover and title replacement, Usage ring, history empty and clear-all transitions, Clipboard removal, Dashboard quote replacement and host routing sampled. Wallpaper Loader recovery and compact input focus handoff have bounded evidence. Broader motion and physical runtime evidence remain separate. |
| [V23-08](docs/visual/island-visual-quality-gate.md) | Detail capture framing: **resolved** | Low (historical) | Preserve framing and timer-bar controls. |
| [V32-01](docs/visual/island-wallpaper-experiment.md#private-wayland-validation) | Wallpaper mask/gradient validation: **resolved in private CPU-RHI scope** | P2 | Keep software fallback and retain OpenGL/Vulkan controls. Physical GPU and production integration are outside this result. |
| [V32-02](docs/visual/island-capture-reproducibility.md) | Capture reproducibility: **partially resolved; investigation suspended** | P2 | Use A/B/C evidence policy; do not restart automatically. |
| [V32-03](docs/visual/island-tray-menu-experiment.md#v32-03-keyboard-navigation) | Tray keyboard navigation: **resolved in the synthetic preview** | P2 | Preserve the Qt key-event coverage. Compositor focus remains part of V32-04. |
| [V32-04](docs/visual/island-visual-v1-audit.md) | Runtime host, layer-shell and multi-output: **partially validated in isolation** | P2 | The [straight bar](docs/audits/2026-12-04-straight-bar-wayland-host.md#two-virtual-outputs-and-fullscreen) passed reservation, focus, fullscreen and removal checks with two virtual outputs at scales 1 and 2. The [launcher IPC](docs/audits/2026-12-04-straight-bar-wayland-host.md#launcher-command-across-output-replacement) passed repeat output replacement checks. The [panel IPC](docs/audits/2026-12-04-straight-bar-wayland-host.md#keyboard-entry-for-status-panels) passed keyboard entry and focus recovery checks. Island host integration and physical outputs remain separate. |
| [V32-05](docs/visual/island-system-usage-experiment.md#v32-05-selector-surfaces-and-popup-bounds) | System Usage selectors and icons: **resolved for the synthetic contract** | P2 | Keep popup bounds and lifecycle controls. Source SVG parity and whole-widget raster remain separate evidence. |
| [V32-06](docs/visual/island-visual-v1-audit.md) | Palette and typography: **partially resolved** | P3 | Paired transient and history notification, Dashboard (including the profile and contribution headers), System Usage, tray, Launcher search and results, Clipboard rows, Wallpaper cards and search, Calendar, OSD and Music progress, metadata, badges and [transport states](docs/visual/island-control-music-experiment.md#paired-music-transport-appearance) sampled. The measured Music differences are ready for owner review. |

## Proposed sequence

1. V23-05 — remaining Dashboard visuals and matched comparisons.
2. V23-06 — review the recorded synthetic differences before visual acceptance.
3. V23-07 — remaining component motion and effect evidence.
4. V32-06 — palette and typography.

Codex uses this provisional order, current evidence and the owner's authorized scope to select the next task. The GUI effect scope passed through a separate private Wayland route after the Stage 46 offscreen block. V32-02 is suspended. Broader V32-04 integration requires a separate decision. Island Visual v1 has not passed its [quality gate](docs/visual/island-visual-quality-gate.md#current-island-visual-v1-gate).
