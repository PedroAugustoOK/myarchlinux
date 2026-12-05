# Project State — Current Handoff

For the exact work to resume, read the [active round](docs/project/current-task.md)
on the published default branch and follow the [workflow](docs/project/CHATGPT.md).
Codex selects, plans, executes and reviews the work within the owner's authorized
scope.

## Current phase

MyArchLinux has two isolated Qt Quick experiments. **Island Visual v1** contains
the Minflair study and is awaiting visual review. The [straight top bar](experiments/visual/straight-bar/preview-26px.png)
explores the project's own visual direction in a resizable window.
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
  [Calendar keyboard navigation](docs/visual/island-calendar-experiment.md#compact-calendar-keyboard-navigation)
  covers compact month transitions in both host routes.
  [Grouped notification children](docs/visual/island-notification-center-experiment.md#compact-keyboard-access-to-grouped-notifications)
  are reachable by Tab at 320 × 360 in both routes. Enter and Space
  toggle the focused body, and closing the group restores header focus.
  The [resize check](docs/visual/island-notification-center-experiment.md#focus-during-history-viewport-resize)
  keeps the focused child visible through a shorter viewport and text reflow.
  [Delete](docs/visual/island-notification-center-experiment.md#keyboard-dismissal-of-a-grouped-notification)
  dismisses the focused synthetic child and keeps focus on the group header
  or Mute when no group header remains.
  [Pending removals](docs/visual/island-notification-center-experiment.md#pending-removals-across-regrouping)
  survive delegate rebuilding and preserve newly arrived entries.
  [Short Clipboard viewport](docs/visual/island-clipboard-experiment.md#keyboard-navigation-in-a-short-viewport)
  keeps the selected row visible through resizing and reaches its local
  intent by keyboard in both compact routes.
  [Short Launcher actions](docs/visual/island-launcher-experiment.md#keyboard-actions-in-a-short-viewport)
  stay reachable at 320 × 220, including the selected action in a row
  taller than the visible list.
  The [short bounds inventory](docs/visual/island-compact-geometry.md#short-viewport-inventory)
  found a 7-unit Calendar shell overflow at height 360.
  [Adaptive Calendar padding](docs/visual/island-compact-geometry.md#calendar-shell-at-height-360)
  keeps the full month grid and shell visible at both measured widths.
  The [short Wallpaper gallery](docs/visual/island-wallpaper-experiment.md#short-gallery-keyboard-bounds)
  fits the selected card and title at 320 × 220 and keeps the
  keyboard selection visible through resize and search.
- V23-03 icon fidelity: **partially resolved; active refinement concluded**;
  remaining visual differences are proposed for acceptance, not user-approved.
- V23-04 Music artwork: **resolved for the synthetic cover** on private
  CPU-backed OpenGL and Vulkan, with the software stand-in retained.
- V23-05 Dashboard cards: **partially resolved** with paired
  [composition and surfaces](docs/visual/island-dashboard-experiment.md#paired-dashboard-composition-surfaces),
  text, compact contribution input evidence and
  [wide raster samples](docs/visual/island-dashboard-experiment.md#wide-dashboard-raster-samples).
  A [paired review capture](docs/visual/island-dashboard-experiment.md#wide-dashboard-review-capture)
  shows both settled fixtures. [Compact keyboard checks](docs/visual/island-dashboard-experiment.md#compact-dashboard-keyboard-controls)
  cover the contribution grid, Updates button and quote in both host routes.
- V23-06 transient notifications: **partially resolved** with paired
  [text and replacement](docs/visual/island-transient-experiment.md#matched-notification-text-evidence),
  artwork and gesture evidence. The extra app line and upward gesture
  are among the [measured review choices](docs/visual/minflair-visual-specification.md#measured-differences-for-owner-review).
- V23-07 motion and shadows: **partially resolved** with
  [CPU-RHI shadow controls](docs/visual/codex-shadow-diagnostics.md#private-wayland-convex-layer-comparison),
  paired component transitions and
  [compact Loader and input evidence](docs/visual/island-center-expansion.md#compact-latest-panel-input-focus).
  [History header keyboard checks](docs/visual/island-notification-center-experiment.md#compact-history-header-keyboard-controls)
  cover focus and synthetic clear-all arrival handling. [Group chevron
  rotation](docs/visual/island-notification-center-experiment.md#paired-group-chevron-rotation)
  has paired expand and collapse samples. [Individual removal](docs/visual/island-notification-center-experiment.md#individual-notification-removal)
  has paired motion evidence and a laboratory repeat-click guard.
  [Compact group keyboard access](docs/visual/island-notification-center-experiment.md#compact-notification-group-keyboard-toggle)
  covers a partially clipped header and expansion in both routes.
  [Paired child clipping](docs/visual/island-notification-center-experiment.md#paired-notification-group-child-clipping)
  covers geometric reveal during group expansion and collapse at equal
  synthetic child heights. The [timing follow-up](docs/visual/island-notification-center-experiment.md#reveal-timing-and-fixture-layout)
  traced a larger opening gap to the fixture's unsettled column target.
  The stabilized comparison repeats the endpoints and sub-unit sampled
  exposure gaps. [Paired reversals](docs/visual/island-notification-center-experiment.md#reversing-a-partially-exposed-child)
  preserve the current height at the second toggle and settle towards the
  new endpoint in both directions.
  [Dashboard busy animation](docs/visual/island-dashboard-experiment.md#paired-dashboard-busy-animations)
  covers the Updates mark and profile ring. The profile ring's
  restart after returning from an unavailable state differs from the
  source's continued rotation.
- V32-01 Wallpaper masks and gradients: **resolved in the private CPU-RHI
  scope** using OpenGL and Vulkan controls plus three matched aspect cases.
- V32-02 capture reproducibility: **partially resolved; investigation suspended**.
- V32-03 tray keyboard navigation: **resolved in the synthetic preview**.
  [Qt keyboard and focus evidence](docs/visual/island-tray-menu-experiment.md#v32-03-keyboard-navigation).
  [Long menus in short windows](docs/visual/island-tray-menu-experiment.md#long-tray-menus-in-short-windows)
  retain the parent row in view after returning from a submenu.
- V32-05 System Usage: **resolved for the synthetic selector contract**,
  with [device marks and popup bounds](docs/visual/island-system-usage-experiment.md#v32-05-selector-surfaces-and-popup-bounds)
  validated in Qt. [Short-window selectors](docs/visual/island-system-usage-experiment.md#keyboard-selectors-in-short-windows)
  reveal the focused card and keep the popup within the compact viewport.
- V32-06 palette and typography: **partially resolved** for the
  [sampled component roles](docs/visual/minflair-visual-specification.md#current-island-visual-v1-evidence).
- The [Island Visual v1 gate](docs/visual/island-visual-quality-gate.md#current-island-visual-v1-gate)
  is awaiting the owner's review of the [measured visual differences](docs/visual/minflair-visual-specification.md#measured-differences-for-owner-review).
  The [roadmap](ROADMAP.md) tracks independent defects.
- The [straight top bar preview](docs/project/current-task.md) is ready for
  review at 26 logical units with the Arch mark before the workspaces and the
  date before the time. Run `experiments/visual/straight-bar/run.sh` from the
  repository root in a graphical session. Click the clock or press `T` to
  switch the time format.
- Press `F2` to open the centered [app launcher](experiments/visual/straight-bar/preview-launcher-centered.png).
  The bar's Wi-Fi and Bluetooth icons open separate [Wi-Fi](experiments/visual/straight-bar/preview-wifi.png)
  and [Bluetooth](experiments/visual/straight-bar/preview-bluetooth.png) previews.
  The panels use fictitious data and local actions.
- The [straight bar host](docs/audits/2026-12-04-straight-bar-wayland-host.md)
  passed single-output reservation and keyboard focus checks in private Hyprland.
  Its [workspace numbers](docs/audits/2026-12-04-straight-bar-wayland-host.md#read-only-workspace-state)
  follow the isolated compositor's active and occupied workspaces. They
  [activate workspaces on click](docs/audits/2026-12-04-straight-bar-wayland-host.md#workspace-activation)
  and support keyboard activation in the Qt preview. The
  [clock](docs/audits/2026-12-04-straight-bar-wayland-host.md#local-clock) reads
  local date and time, with both display formats verified in isolation.
  The [run guide](README.md#try-the-experimental-bar-in-hyprland) lists
  config-path launch, IPC and stop commands and the opt-in adapter settings.
- [Two virtual outputs and fullscreen](docs/audits/2026-12-04-straight-bar-wayland-host.md#two-virtual-outputs-and-fullscreen)
  confirmed a single reservation, panel placement, launcher focus restoration
  and recovery after output removal. The [launcher IPC command](docs/audits/2026-12-04-straight-bar-wayland-host.md#launcher-command-across-output-replacement)
  now has configuration lifetime. The [opt-in repository probe](docs/audits/2026-12-04-straight-bar-wayland-host.md#repeat-the-output-recovery-check)
  verifies that command and the reservation after output replacement.
- The [status panel IPC command](docs/audits/2026-12-04-straight-bar-wayland-host.md#keyboard-entry-for-status-panels)
  provides a keyboard-bindable entry point in the experimental host. Private
  Hyprland checks verified overlay switching and input recovery after Escape.
- The [Wayland launcher](docs/audits/2026-12-04-straight-bar-wayland-host.md#launcher-surface-and-keyboard-focus)
  opens centered, takes keyboard focus and restores it to the previous window
  in private Hyprland. An opt-in [disposable profile](docs/audits/2026-12-04-straight-bar-wayland-host.md#desktop-entry-launcher-in-a-disposable-profile)
  also lists desktop entries and starts a graphical test app. The default
  launcher uses fixtures. The [launcher-only pilot](README.md#try-just-the-launcher-in-hyprland)
  launches graphical desktop entries in the active notebook Hyprland session
  without adding a bar reservation. The Omarchy workstation has separate
  validation pending.
- [Wi-Fi and Bluetooth](docs/audits/2026-12-04-straight-bar-wayland-host.md#wireless-panel-surfaces)
  open as separate surfaces in the private host. The
  [read-only Wi-Fi pilot](docs/audits/2026-12-04-straight-bar-wayland-host.md#read-only-networkmanager-wi-fi-pilot)
  reads NetworkManager radio state, the active connection and cached access
  points. A [loader failure](docs/audits/2026-12-04-straight-bar-wayland-host.md#adapter-import-failure)
  reports the unavailable integration. The [read-only Bluetooth pilot](docs/audits/2026-12-04-straight-bar-wayland-host.md#read-only-bluez-bluetooth-pilot)
  reads the default BlueZ adapter and groups connected and known devices.
  Both pilots are opt-in. The visual preview uses synthetic fixtures.
- The [Volume panel](experiments/visual/straight-bar/preview-volume.png) adds
  synthetic device selection, mute and separate output, input and app levels.
  [Private Wayland and keyboard evidence](docs/audits/2026-12-04-straight-bar-wayland-host.md#volume-panel).
  The [opt-in PipeWire pilot](docs/audits/2026-12-04-straight-bar-wayland-host.md#private-pipewire-volume-pilot)
  verifies live device selection, mute and output/input levels on a private
  server using virtual nodes. An [explicit adapter load failure](docs/audits/2026-12-04-straight-bar-wayland-host.md#pipewire-adapter-import-failure)
  now reports PipeWire as unavailable and disables the device controls.
- The [Monitors panel](experiments/visual/straight-bar/preview-monitors.png)
  provides local drafts for two fictitious displays and applies each
  independently. [Private Wayland and keyboard evidence](docs/audits/2026-12-04-straight-bar-wayland-host.md#monitors-panel).
  The [opt-in Hyprland pilot](docs/audits/2026-12-04-straight-bar-wayland-host.md#read-only-hyprland-monitors-pilot)
  reads active outputs, pixel dimensions, scale and focus.
- The [IA panel](experiments/visual/straight-bar/preview-agent.png) shows
  the agent and subscription states without a provider connection.
  [Private Wayland and keyboard evidence](docs/audits/2026-12-04-straight-bar-wayland-host.md#ia-panel).
- The [system tray](experiments/visual/straight-bar/preview-tray.png) uses
  the single `<` glyph as an interactive disclosure and shows an empty
  preview. [Private Wayland and keyboard evidence](docs/audits/2026-12-04-straight-bar-wayland-host.md#system-tray-disclosure).
  Its [opt-in StatusNotifier pilot](docs/audits/2026-12-04-straight-bar-wayland-host.md#private-statusnotifier-tray-pilot)
  lists registered entries and forwards primary activation in a private bus.
  [Native tray menus](docs/audits/2026-12-04-straight-bar-wayland-host.md#native-statusnotifier-menus)
  open from the corresponding entry and close with the tray. The tray now
  [reports an adapter import failure](docs/audits/2026-12-04-straight-bar-wayland-host.md#statusnotifier-adapter-import-failure)
  in explicit StatusNotifier mode.
- The visual preview uses synthetic data, fictitious identities and inert actions.
  The isolated desktop-entry probe is approved for a disposable compositor and
  data profile. The owner granted authority for integration rounds. Continue with a bounded
  plan and reversible checks.
- Preserve the functional desktop, Hyprland, SSH, personal files and configuration.
  The experimental Control Center is provisional and frozen; future specialized
  panels are independent.
- Do not import assets with unresolved rights, overwrite historical captures,
  or change the active compositor/session without explicit authorization.
- Preserve recovery paths when integrating with the existing desktop or services.

## Validation baseline

The [repository test command](docs/project/CHATGPT.md#validation-environments)
now discovers the [straight-bar Qt suite](docs/audits/2026-12-04-straight-bar-wayland-host.md#straight-bar-qt-suite-discovery).
The complete short Wallpaper run reported 24 Python passes, with 171 differential
Qt passes and one skip, 153 integrated Qt passes, 35 compact Qt passes,
and 23 straight-bar Qt passes. The known software-shadow skip, the [pinned
WidgetLoader warning](docs/visual/island-center-expansion.md#widgetloader-warning-provenance)
and [Wallpaper incubation messages](docs/visual/island-wallpaper-experiment.md#bounded-wallpaper-loader-lifecycle-diagnostic) remain.
Nested Qt and Python counts describe their respective suites.
The [differential process deadline](docs/project/CHATGPT.md#validation-environments)
is 55 seconds after a measured 39.824-second run approached the previous
40-second limit.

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
