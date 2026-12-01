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

## Status and boundaries

- V23-02 compact geometry: **resolved within the declared synthetic-window scope**.
- V23-03 icon fidelity: **partially resolved; active refinement concluded**;
  remaining visual differences are proposed for acceptance, not user-approved.
- V23-04 Music artwork: **resolved for the synthetic cover** on private
  CPU-backed OpenGL and Vulkan, with the software stand-in retained.
- V23-05 Dashboard cards: **partially resolved** after the contribution grid,
  update status, quote motion, profile geometry and
  [synthetic profile loading](docs/visual/island-dashboard-experiment.md#v23-05-profile-loading) refinements.
- V23-06 transient notifications: **partially resolved** after the synthetic
  height, urgency markers, [matched title/body rendering](docs/visual/island-transient-experiment.md#matched-notification-text-evidence)
  and [paired replacement timing](docs/visual/island-transient-experiment.md#paired-replacement-trajectories).
- V23-07 motion and shadows: **partially resolved** with
  [matched Island and Convex shadows](docs/visual/codex-shadow-diagnostics.md#private-wayland-convex-layer-comparison)
  and paired [side-pill](docs/visual/island-left-pill-experiment.md#paired-motion-samples)
  and [center-pill motion](docs/visual/island-center-expansion.md#paired-center-pill-motion).
- V32-01 Wallpaper masks and gradients: **resolved in the private CPU-RHI
  scope** using OpenGL and Vulkan controls plus three matched aspect cases.
- V32-02 capture reproducibility: **partially resolved; investigation suspended**.
- V32-03 tray keyboard navigation: **resolved in the synthetic preview**.
  [Qt keyboard and focus evidence](docs/visual/island-tray-menu-experiment.md#v32-03-keyboard-navigation).
- V32-05 System Usage: **resolved for the synthetic selector contract**,
  with [device marks and popup bounds](docs/visual/island-system-usage-experiment.md#v32-05-selector-surfaces-and-popup-bounds)
  validated in Qt.
- V32-06 palette and typography: **partially resolved** for the sampled
  notification roles. The broader palette comparison remains open.
- Island Visual v1 is **not approved as complete**. See the [roadmap](ROADMAP.md)
  for independent defects, priorities and proposed sequence.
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

The notification text probe reported twelve passes each on private
CPU-backed OpenGL and Vulkan, with zero failures or skips.

The paired notification-motion round reported 17 Python, 55 differential Qt,
145 integrated Qt and 16 compact Qt passes, zero failures and the known
software-shadow skip.

The System Usage selector round reported 17 Python, 47 differential Qt,
145 integrated Qt and 16 compact Qt passes, zero failures and the known
software-shadow skip.

The notification urgency round reported 17 Python, 47 differential Qt,
143 integrated Qt and 16 compact Qt passes, zero failures and the known
software-shadow skip. The focused geometry and disposable capture fixtures
reported eight and sixteen passes respectively.

At the notification height correction `fded6a0`, the isolated full suite
reported 17 Python, 47 differential Qt, 142 integrated Qt and 16 compact Qt
passes, with no failures and the known direct-offscreen software-shadow skip.
The subsequent Dashboard status refinement passed its focused integrated,
compact and capture checks.

The V23-06 replacement-motion round reported 17 Python, 47 differential Qt,
141 integrated Qt and 16 compact Qt passes with zero failures and the known
differential software-shadow skip.

The V32-03 delivery reported 17 Python, 47 differential Qt, 140 integrated Qt,
and 16 compact Qt passes with zero failures and the known differential
software-shadow skip. See the [tray report](docs/visual/island-tray-menu-experiment.md#v32-03-keyboard-navigation).

Stage 46 initial and final runs matched the complete 17 / 47 / 138 / 16 baseline,
with the same one software-shadow skip and no failures. The isolated capability
probe is separate and did not demonstrate OpenGL.

The complete Stage 45 notebook audit reported **17 Python**, **47 differential Qt**,
**138 integrated Qt** and **16 compact Qt** passes, zero failures and one known
software-shadow skip; the documentation-only Stage 45.1 rerun matched those counts.
The sum **218** combines nested reported passes; it is not
218 independent cases. The WidgetLoader property-cache warning, Wallpaper
incubation/context-destruction QINFO and capture nondeterminism remain known.

At `1667cb8`, a reduced run without the external Minflair inputs reported
**14 Python passes, 3 Python skips, 138 integrated Qt passes and 16 compact Qt
passes**, with no failures. The differential Qt suite did not run. The exact
inputs and skip conditions are in the [validation guide](docs/project/CHATGPT.md#validation-environments).
Run `python -m unittest discover -s tests -v`; report actual passes and skips.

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
