# Project State — Current Handoff

For the exact work to resume, read the [active round](docs/project/current-task.md)
on the published default branch and follow the [workflow](docs/project/CHATGPT.md).
Codex selects, plans, executes and reviews the work within the owner's authorized
scope.

## Current phase

MyArchLinux is an experimental, isolated **Island Visual v1** Qt Quick laboratory.
The project aims at a cohesive, minimal, modular, keyboard-focused and maintainable
Linux desktop environment that can progressively replace Omarchy in daily use.
It is not a production shell or necessarily a complete Linux distribution.

The [private Wayland probe](docs/visual/island-wallpaper-experiment.md#private-wayland-validation)
validated Wallpaper effects on CPU-backed OpenGL and Vulkan. Prompt 46,
published in `41adfc4`, documents the earlier direct offscreen block.
Use the published branch head for the current repository revision.
Minflair visual source is pinned to `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`.
The [visual specification](docs/visual/minflair-visual-specification.md#current-island-visual-v1-evidence)
collects the measured contracts and differences for owner review.

## Status and boundaries

- V23-02 compact geometry: **resolved within the declared synthetic-window scope**.
  [Music host keyboard reach](docs/visual/island-control-music-experiment.md#compact-music-host-keyboard-reach) covers three routes.
  [Offscreen scale 2](docs/visual/island-compact-geometry.md#offscreen-compact-geometry-at-scale-two) and
  [fractional scales](docs/visual/island-compact-geometry.md#offscreen-compact-geometry-at-fractional-scales) cover selected bounds and input checks.
- V23-03 icon fidelity: **partially resolved; active refinement concluded**;
  remaining visual differences are proposed for acceptance, not user-approved.
- V23-04 Music artwork: **resolved for the synthetic cover** on private
  CPU-backed OpenGL and Vulkan, with the software stand-in retained.
- V23-05 Dashboard cards: **partially resolved** after paired quote
  typography, contribution color, update status,
  [profile header](docs/visual/island-dashboard-experiment.md#paired-dashboard-profile-header-roles) and profile sections,
  [wide and vertical composition](docs/visual/island-dashboard-experiment.md#paired-dashboard-composition),
  [contribution-grid fades](docs/visual/island-dashboard-experiment.md#paired-contribution-grid-edge-fades),
  the [contribution header](docs/visual/island-dashboard-experiment.md#paired-contribution-card-header),
  [nested wheel routing](docs/visual/island-dashboard-experiment.md#paired-contribution-wheel-routing),
  [refresh position](docs/visual/island-dashboard-experiment.md#paired-contribution-refresh-position),
  and [composition surfaces](docs/visual/island-dashboard-experiment.md#paired-dashboard-composition-surfaces).
- V23-06 transient notifications: **partially resolved** after the synthetic
  height, urgency markers, [matched title/body rendering](docs/visual/island-transient-experiment.md#matched-notification-text-evidence),
  paired replacement timing, [hover pause](docs/visual/island-transient-experiment.md#paired-transient-hover-timing),
  [horizontal drag](docs/visual/island-transient-experiment.md#paired-transient-horizontal-drag) and
  [upward drag](docs/visual/island-transient-experiment.md#paired-transient-upward-drag). The
  [extra application line](docs/visual/island-transient-experiment.md#application-label-layout-evidence)
  is a measured laboratory difference. The
  [synthetic artwork demo](docs/visual/island-transient-experiment.md#synthetic-artwork-replacement-demo)
  has private hardware-independent RHI and offscreen software evidence.
- V23-07 motion and shadows: **partially resolved** with
  [matched Island and Convex shadows](docs/visual/codex-shadow-diagnostics.md#private-wayland-convex-layer-comparison)
  and paired side- and center-pill motion,
  logo motion, [compact input handoff](docs/visual/island-center-expansion.md#compact-latest-panel-input-focus), OSD capsule, the
  [Music visualizer](docs/visual/island-control-music-experiment.md#paired-music-visualizer-motion),
  [Music track hover](docs/visual/island-control-music-experiment.md#paired-music-track-hover-motion),
  [Music title replacement](docs/visual/island-control-music-experiment.md#paired-music-title-typewriter-motion),
  [notification history fades](docs/visual/island-notification-center-experiment.md#paired-notification-history-empty-fade) and
  [clear-all](docs/visual/island-notification-center-experiment.md#paired-notification-history-clear-all-motion),
  [Clipboard text removal](docs/visual/island-clipboard-experiment.md#paired-clipboard-text-removal-motion),
  and [Dashboard quote replacement](docs/visual/island-dashboard-experiment.md#paired-dashboard-quote-replacement-motion).
- V32-01 Wallpaper masks and gradients: **resolved in the private CPU-RHI
  scope** using OpenGL and Vulkan controls plus three matched aspect cases.
- V32-02 capture reproducibility: **partially resolved; investigation suspended**.
- V32-03 tray keyboard navigation: **resolved in the synthetic preview**.
  [Qt keyboard and focus evidence](docs/visual/island-tray-menu-experiment.md#v32-03-keyboard-navigation).
- V32-05 System Usage: **resolved for the synthetic selector contract**,
  with [device marks and popup bounds](docs/visual/island-system-usage-experiment.md#v32-05-selector-surfaces-and-popup-bounds)
  validated in Qt.
- V32-06 palette and typography: **partially resolved** for the sampled
  transient text,
  [notification history text](docs/visual/island-notification-center-experiment.md#paired-notification-history-text-roles),
  Dashboard and System Usage roles,
  [tray rows](docs/visual/island-tray-menu-experiment.md#paired-tray-row-text-roles),
  [Launcher search](docs/visual/island-launcher-experiment.md#paired-launcher-search-text-and-focus)
  and [result rows](docs/visual/island-launcher-experiment.md#paired-launcher-result-text-roles),
  [Clipboard text rows](docs/visual/island-clipboard-experiment.md#paired-clipboard-text-row-roles),
  [Wallpaper cards](docs/visual/island-wallpaper-experiment.md#paired-wallpaper-card-title-and-border-roles)
  and [search](docs/visual/island-wallpaper-experiment.md#paired-wallpaper-search-text-and-focus),
  [Calendar pointer roles](docs/visual/island-calendar-experiment.md#paired-calendar-pointer-and-hover-roles),
  progress and discrete OSD, and
  [Music progress roles and compact interaction](docs/visual/island-control-music-experiment.md#paired-music-progress-interaction),
  including [pointer mapping and focused keyboard input](docs/visual/island-control-music-experiment.md#compact-music-seek-mapping-and-keyboard),
  and [Music metadata](docs/visual/island-control-music-experiment.md#paired-music-metadata-text-roles).
- The [Island Visual v1 gate](docs/visual/island-visual-quality-gate.md#current-island-visual-v1-gate)
  remains open for visual review. The [roadmap](ROADMAP.md) tracks independent defects.
- Fixtures use synthetic data, fictitious identities and inert actions in isolated
  Qt Quick windows. No real services or production shell are authorized here.
- Preserve the functional desktop, Hyprland, SSH, personal files and configuration.
  The experimental Control Center is provisional and frozen; future specialized
  panels are independent and remain unimplemented.
- Do not import assets with unresolved rights, overwrite historical captures,
  or change the active compositor/session without explicit authorization.
- User approval remains required for production shell/system integration,
  operational or destructive actions and unapproved architecture decisions.

## Validation baseline

The [compact input focus round](docs/visual/island-center-expansion.md#compact-latest-panel-input-focus)
has the latest complete suite counts. The
[validation guide](docs/project/CHATGPT.md#validation-environments)
records the measured timings and 40/75/45-second suite deadlines. The known software-shadow skip, WidgetLoader
property-cache warning and [Wallpaper incubation messages](docs/visual/island-wallpaper-experiment.md#bounded-wallpaper-loader-lifecycle-diagnostic) remain.
Nested Qt and Python counts describe their respective suites.

The [notification artwork probe](docs/visual/island-transient-experiment.md#synthetic-artwork-replacement-demo)
reported seventeen passes each on private CPU-backed OpenGL and Vulkan, with
zero failures or skips. [Capture reproducibility](docs/visual/island-capture-reproducibility.md)
has a separate evidence policy.

The reduced run without external Minflair inputs reported **16 Python passes,
3 Python skips, 148 integrated Qt passes and 16 compact Qt passes**, with zero
failures. The differential Qt suite requires the pinned checkout.
Run `python -m unittest discover -s tests -v` and report actual passes and skips.

The developer directs Codex CLI on the development notebook over SSH from the
desktop workstation. Codex publishes work and review in Git. SSH may be
headless. Inspect each runner's isolation and graphical capabilities.

## Continuity

The Quickshell MCP was already enabled and its version-list tool responded.
REA 7.0.0 was installed separately in a user-local versioned directory and
registered with Codex; a direct MCP handshake listed 274 tools. Restart Codex
to discover it in a new session. Its doctor reports registration drift and
missing optional analysis engines; the bundled investigation skill was not
installed. npm lifecycle scripts were disabled, so optional native features
have not been validated. Removal: `codex mcp remove rea`, then, after checking
for consumers, remove the versioned `~/.local/share/myarchlinux/rea-7.0.0`
directory. The registration uses the current versioned Node executable; moving
or removing that runtime requires updating the registration.

The private Wayland route can support bounded work on Music artwork and
shadows. Installing components or accessing the functional desktop requires
separate authorization. The previous loop handoff is preserved in Git
at `d591c6e:STATE.md`.

## Essential references

- [Agent instructions](AGENTS.md), [roadmap and defects](ROADMAP.md),
  [project principles](docs/decisions/0002-project-principles-and-scope.md),
  [GPLv3 visual reuse](docs/decisions/0001-visual-reuse-gplv3.md),
  and [ChatGPT workflow](docs/project/CHATGPT.md).
- [Visual v1 audit](docs/visual/island-visual-v1-audit.md),
  [capture evidence policy](docs/visual/island-capture-reproducibility.md),
  [wallpaper masks](docs/visual/island-wallpaper-experiment.md),
  [shadow diagnostics](docs/visual/codex-shadow-diagnostics.md), and
  [preview laboratory](experiments/visual/preview/README.md).
- The complete former root `PROJECT_STATE.md` at technical commit
  `b5a929440dbe66c868780dc1647634f25c205374` is preserved byte-for-byte in
  [stages 01–45](docs/history/stages-01-45.md): 50,390 bytes, SHA-256
  `b442667c7c83f7304bbf115acad61763b6f5c5368052c117d9a3f917f18d1285`
  for both original and archive. Relative links inside that unchanged archive
  resolve from its new directory and may no longer target their original files;
  interpret them relative to the original root path instead.
