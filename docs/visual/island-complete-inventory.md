# Island component inventory and visual roadmap — stage 24

## Scope and evidence

Static inspection of Minflair commit `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, especially `config/quickshell/Modules/Bar/Styles/Island/IslandComponents.qml` (lines 25–235), `IslandBar.qml` (lines 13–23, 92–160, 240–285), all three pill implementations and the named content files. The clean reference checkout was read only; no original panel, personal data, desktop or service was executed. Source findings are not runtime observations. All paths below are relative to `config/quickshell/Modules/` in the [pinned tree](https://github.com/t4lentles5/minflair/tree/d2d47d005932455ba5dadf82d7b7fec48c0d0ad6/config/quickshell/Modules); line numbers refer to that revision. Laboratory findings refer to `experiments/visual/preview/PreviewScene.qml` at MyArchLinux `9d85cf3`. Earlier evidence and its limitations remain in the [visual quality gate](island-visual-quality-gate.md), [assets inventory](visual-assets-and-licenses.md), and linked experiment reports. This is a complete inventory of the **registered Island panel IDs**, not proof of all reachable code paths or full fidelity.

## Routing, focus and common geometry

`IslandComponents.getComponent` registers exactly the eleven named IDs below plus the dynamic `systemTray_` prefix. Unknown IDs return null. In Three-Pill, dashboard targets left. With `showMediaOnRight`, music targets right and control center targets center; otherwise those targets swap. Calendar, the other named panels and tray menus target center. Single mode maps any nonempty requested panel to center, but this routing alone does not make an unknown ID loadable. `showMediaOnRight` uses mode `music`, or `auto` plus an active player with nonempty title or artist: the variable named `hasPlayingMedia` is **not** itself proof of playback (`IslandBar.qml:17–19`). The lab follows the same separation between available metadata and playback for its synthetic model.

Common panel geometry: `sizeLg=16` on each side, `size3Xl=32` target radius; loaded positive implicit width/height plus twice padding. Width fallback is rounded idle content +24 rounded up to even; height fallback is 36. Screenshot and powerMenu use zero padding and radius `sizeSm=12`; empty panel also has zero padding and half fallback height radius. `getContentWidth/Height` subtract padding. These are logical units, not guaranteed physical pixels. The tray wrapper clamps **content** to 220–340 × 120–380 before the ordinary external padding. Actual layout constraints and compact viewport clipping require testing, not assumed automatic responsiveness.

All pills interpolate idle-to-loaded width, height and radius with `openProgress`; their inner content fades/scales, with different thresholds while removing, and a Loader is released after closure. Animations use `durationFactor` and can be disabled by animation, game-mode or power-profile conditions; default fast/normal/slow/expressive are 150/250/350/500 ms at factor 1, not universal runtime measurements. Center and right smooth loaded dimensions late in opening; source and prior reports contain more conditions. Hover translates the pill and its direction differs. Full trajectories and interruption equivalence are still pending.

`AppState` defines launcher, clipboard, wallpaper, screenshot and powerMenu as focus widgets; `IslandBar.needsFocus` identifies the same five. The center Loader calls `triggerFocus`; the host requests reset/initial focus and retries with 30/90 ms timers, forwards keys, and handles Escape while open. Individual components handle more keys. This is source behavior; actual layer-shell keyboard focus, loss/reacquisition and multiple outputs are **runtime pending**, not validated by the standalone window.

### How requests arise

The source Hyprland keybind file declares socket requests for all eleven named IDs (including calendar), and `Core/Windows/WidgetLoader.qml:137–155` has a socket callback emitting `AppState.toggleWidget`; `shell.qml:25–29` forwards toggle/open signals. Whether a socket is active and a binding is installed in a live session is not established by a declaration. Actual verified visual source entry points are logo → dashboard (`IslandLeftPill.qml:77`, `IslandCenterPill.qml:294`), clock → calendar (`IslandClock.qml:103`), and right artwork → music or controlCenter (`IslandMediaArt.qml:122–124`); Single cava → music (`IslandCenterPill.qml:323`); SystemTrayGroup constructs tray IDs on interaction. `NotificationsButton` exists in shared bar code but its presence is **not proof** that it is visible in the Island composition. The launcher also routes internal widget entries through `AppState.openWidget`; see `Launcher/LauncherContent.qml:317`. Other menu, IPC and service triggers have not been exhaustively traced.

## Registered panel coverage

`PARTIAL` and `SYNTHETIC` denote coverage rather than a fidelity score. No absent component below is silently counted as covered by a generic fallback. Suggestions are proposals, except the explicit frozen Control Center and independent-panel direction. Focus is the source host's `needsFocus` classification, not a claim that other controls cannot accept pointer/keyboard input.

| Exact ID / source entry | Visual responsibility; trigger and target | Source content geometry / motion / focus | Dependencies and potential side effects | Lab coverage / evidence; gaps; proposed direction and priority |
|---|---|---|---|---|
| `dashboard` — `Dashboard/DashboardContent.qml` | Profile, contribution grid, updates and quote; logo / declared socket; left → center Single | Two content-derived columns, padding 16/radius 32; standard pill motion; no special host focus | GitHub, updates and quote data; upstream actions may navigate or update; service-coupled, sensitive | **PARTIAL, SYNTHETIC**; [dashboard](island-dashboard-experiment.md); assets and child fidelity incomplete. **ADAPT, medium** after missing high-value panels. |
| `controlCenter` — `ControlCenter/ControlCenterContent.qml` | Tiles, sliders, performance and Wi-Fi/Bluetooth pages; right art or declared socket; right if no media-on-right, otherwise center | min 500 content width, content height; internal horizontal page transitions; standard padding/radius; no special host focus | network, Bluetooth, audio, brightness and power services/actions; sensitive | **PARTIAL, SYNTHETIC, DEFERRED**; [assessment](island-control-music-experiment.md). Frozen provisional design; **REVIEW/REPLACE direction, deferred**. |
| `notificationsCenter` — `NotificationCenter/NotificationCenter.qml` | History grouped by application, header count/mute/clear, scroll, expand/collapse and empty state; declared socket; center | 400×450 content, standard padding/radius; clear/empty/list transitions; no special host focus | notification history, current time, icons; clear and mute affect service; sensitive | **MISSING**: a transient popup is not history; synthetic groups feasible. **ADAPT, high** for coherent notification experience. |
| `music` — `Music/MiniMusicWidget.qml` | Artwork, metadata, progress, controls and bars; right art/Single visualizer or declared socket; right with media-on-right, otherwise center | 410 content width, height from row; standard padding/radius; bar/progress/hover motion; no special host focus | MPRIS, artwork, Cava/audio; playback/seek/process actions sensitive | **PARTIAL, SYNTHETIC**; [assessment](island-control-music-experiment.md). Substitute glyphs, artwork and mask remain. **ADAPT, medium**. |
| `calendar` — `Calendar/CalendarWidget.qml` | Month header, weekdays and Qt MonthGrid; clock or socket; center | 320 content width, implicit height; standard padding/radius; month navigation; no special host focus | current time, theme and locale; no agenda integration established | **IMPLEMENTED — VISUAL, SYNTHETIC INPUT**; original-adapted selected static raster [evidence](island-calendar-experiment.md), runtime and broader locales pending. **REUSE, low**. |
| `systemUsage` — `SystemUsage/SystemUsageContent.qml` | Hardware status cards; declared socket; center | width 650, content height; segmented visual animations; standard padding/radius; no special host focus | `SystemStats` CPU, RAM, disks, GPU; monitoring reads system data; service-coupled | **MISSING**; deterministic fixtures can supply values, including absent GPU. **ADAPT, medium**, pending product scope. |
| `launcher` — `Launcher/LauncherContent.qml` | Search, selected results, secondary actions and empty state; declared socket / internal entries; center | 640 width, up to 7 rows of 44 + spacing, dynamic expanded actions; list transitions; **focus** | desktop entries, Quickshell/Hyprland, external search and process execution; operationally sensitive | **MISSING**; fictitious results isolate visuals, keyboard/focus and list lifecycle are substantial. **REVIEW/ADAPT, high** for keyboard-first design; own launcher policy undecided. |
| `clipboard` — `Clipboard/ClipboardContent.qml` | Search, text/image entries, selection/delete/clear and empty state; declared socket; center | 640 width; up to 7 rows of 44; dynamic height, list and clear animations; **focus** | `ClipboardService` reads history, copies/deletes/clears; sensitive personal data | **MISSING**; inert text and synthetic images feasible. **REVIEW/ADAPT, high**, after launcher focus/list fixture. |
| `wallpaper` — `WallpaperSelector/WallpaperSelectorContent.qml` | Search and horizontal selected cards, scroll and empty state; declared socket; center | four 240×162 cards with 16 spacing = 1008 content width; +32 host = 1040 default; animated scroll; **focus** | filesystem, `Process` and wallpaper/theme actions; sensitive | **MISSING**; synthetic images feasible but crop/license must be explicit; narrow viewport policy unresolved. **REVIEW/ADAPT, medium**. |
| `screenshot` — `ScreenCapture/ScreenCaptureContent.qml` | Action strip: full/delayed/area/window/OCR/record; declared socket; center | 64×48 per option, width changes with recorder state, no host padding, radius 12; action/selection states; **focus** | `RecorderService`, detached screenshot script and Wayland/process access; highly sensitive | **MISSING**; inert action model possible, no screen capture. **REVIEW/ADAPT, medium**. |
| `powerMenu` — `PowerMenu/PowerMenuContent.qml` | Horizontal lock/suspend/logout/reboot/shutdown and confirmation; declared socket; center | five 64×48 options initially, no host padding, radius 12; confirmation opacity/scale; **focus** | detached `Process` commands can change session, power, audio; highly sensitive | **MISSING**; visually reproduce only with inert intents; never run original. **REVIEW/ADAPT, medium**. |
| `systemTray_` + index — `Bar/Widgets/SystemTray/TrayMenu.qml` via `IslandComponents.qml:203–235` | Titled menu, separators, submenus/back and scroll; tray item click; center | wrapper clamps 220–340 × 120–380, then normal padding/radius; submenu slide/fade; no special host focus | Quickshell SystemTray item/menu handles and application actions; sensitive | Idle tray **SYNTHETIC** only; expanded menu **MISSING**. Fictional menu tree feasible. **REVIEW/ADAPT, medium**. |

In `SystemUsageContent.qml:24–56`, comments label rows differently from actual children: first is Storage + Memory; second CPU + conditional GPU. `SystemUsageCard` supplies segmented visuals and animations; CPU temperature/frequency, RAM GiB and disk/GPU values are data-driven. A source comment is not evidence of runtime card order. No live metrics were read.

## Other visible states and idle elements

| Element / source | Trigger, visual contract and laboratory coverage | Suggested next evidence |
|---|---|---|
| AnimatedMinflair / `Core/Components/AnimatedMinflair.qml` | Left logo or Single center; path geometry and selected static render verified; adapted vector and periodic motion are present. | Temporal frame comparison remains partial; preserve source/provenance. |
| Left pill / workspaces / `IslandLeftPill.qml` | Logo plus optional synthetic workspace indicators; hover/pressed widths and selection tested, no Hyprland state. | Real occupancy policy and cross-renderer motion pending. |
| Center / IslandClock / `IslandCenterPill.qml`, `IslandClock.qml` | Dynamic clock/date and conditional Single logo/cava, hover and panel animation; adapted synthetic clock, center partial. | Full original composition and motion not established; live time remains outside lab. |
| Right pill / media art / mini bars / tray | Mode and metadata determine control/art; playback gates mini bars; optional tray. The lab uses synthetic artwork, controls, mini bars and tray. | Resolve icon provenance, mask and absent tray-menu behavior; no MPRIS or real tray. |
| IslandBackground / shadows / transforms | Shared pill fill/radius, opacity, clipping, translation and scale. Background derivative exists; software shadow positive control did not render and test is skipped. | Isolated supported-renderer shadow and equivalent-motion evidence; no claim of GPU acceleration. |
| Notification popup / `IslandNotifLayer.qml`, `BaseNotifLayer.qml` | Center transient driven by active notifications, distinct from history center; nominal width 380, dynamic content height; hover pauses, replacement/drag/dismiss and timeout. Lab synthetic partial; stage 23 bounds fix and negative control. | Original/adapted equivalent raster and intermediate motion pending; see [transient report](island-transient-experiment.md). |
| Progress/discrete OSD / `IslandCenterPill.qml`, `Core/Services/OsdService.qml` | Center transient; progress 260 wide, discrete content-derived; progress normally 1500 ms, discrete 2000 ms. Notification takes visual priority; panel expansion suppresses transient presentation. Lab synthetic partial. | Full timing and source-equivalent raster pending; no real audio/brightness. |
| Recording indicator / `IslandClock.qml:108`, `Bar/Components/RecordingIndicator.qml` | Clock row loads `RecordingIndicator`; running state changes width/opacity with transitions, shows recording duration and stop interaction. `RecorderService` drives it. | **MISSING** in lab; proposal **REVIEW**, synthetic state only; do not initiate or stop recording. |
| Media state | MPRIS metadata can alter right capsule choice and playback changes the bars. | Lab separates synthetic availability/playback; actual state transitions remain pending. |

A temporary notification is not `notificationsCenter`; OSD is not a loaded panel. A recording indicator is separate from the screenshot action strip. Notification priority, panel suppression and timers are covered only by the existing laboratory scenarios, not all live runtime races.

## Resources, provenance and operational separation

Selectively reused original GPLv3 visual code is approved under [decision 0001](../decisions/0001-visual-reuse-gplv3.md); preserved original copies and hashes are listed in [assets and licenses](visual-assets-and-licenses.md) and experiment reports. Individual SVG/icon, image, font and artwork rights are separate: Minflair references `SvgIcon`, user/application icons, media and wallpaper images, and masks/effects; many individual external icon origins remain unresolved. Geist is not redistributed by this inventory; lab rendering may fall back. The lab's artwork, icons, tray, notifications and content are synthetic or substitutes, not evidence of equivalence. No new third-party asset was copied. For future fixtures use project-created or individually licensed resources and record the origin, exact revision/hash and modifications before distribution.

**Visual-only** geometry can often be isolated; all four existing panel presentations are **synthetic-friendly** but partial except the stronger bounded calendar evidence. The missing entries above are generally **service-coupled** and can be adapted with explicit inert data; notification history, launcher, clipboard, wallpaper, screenshot, power and tray are also **operationally sensitive**. Imports alone are not proof that every capability is exercised. Fixtures must remove process calls and real data consumers rather than merely hiding their UI. No assertion is made that an import is the complete dependency graph.

## Product direction and priorities

The confirmed direction is separate Network, Bluetooth, Audio, Display and Agents panels with shared presentation infrastructure; it does not require plugin manifests, discovery, event bus or a production host. The current Minflair Control Center stays provisional and frozen. The appearance and precise function of independent panels are not approved by this inventory. Proposals for each original component in the table are not user decisions; MISSING identifies absence, DEFERRED means an explicit present scope freeze, and neither implies NOT APPLICABLE. No original panel is declared not applicable without a product decision.

Priorities balance user value and visual impact, reusable source geometry, fixture cost, keyboard interaction, service risk and ability to capture evidence:

1. **High:** notification history center, launcher and clipboard. Center closes a major distinction from already-present popup; launcher and clipboard matter to keyboard use. Launcher and clipboard are separate milestones because focus, list actions and privacy-sensitive operations need independent validation.
2. **Medium:** inert Power Menu and Screenshot action strips (small geometry but high action risk); system usage (fixtures and optional GPU); tray menu (nested navigation); wallpaper (very wide layout and assets); then focused Music and Dashboard visual refinements. Their precise ordering needs scope approval. Existing Calendar should not be rewritten.
3. **Deferred:** Control Center refinement and all operational services. Recording indicator requires a separate decision and synthetic-only visual fixture. Compact layout policy and visual comparison with original need evidence rather than arbitrary resizing.

## Proposed incremental roadmap — not automatic execution

The old assumption that stages 30–31 could cover every missing panel underestimates keyboard navigation, fixture isolation and image assets. Prompt numbers are suggested checkpoints, not a schedule or authorization to advance:

- **25:** Notification Center source-grounded synthetic composition and popup/center lifecycle distinction, with independent geometry and evidence; no notification daemon.
- **26:** launcher visual fixture and keyboard focus/navigation, without application execution or network search; decide reuse vs own product layout.
- **27:** clipboard synthetic list/selection/empty states, no clipboard access; reuse proven focus fixture where appropriate.
- **28:** inert Power Menu and Screenshot action-strip geometry and confirmation, provided scope is approved; no executable actions.
- **29:** System Usage with deterministic CPU/memory/disk/GPU fixtures, no monitoring.
- **30:** tray-menu synthetic tree, nested navigation and scroll; no real tray.
- **31:** wallpaper visual selector using rights-cleared synthetic artwork; explicitly address its 1040-unit default width.
- **32 onward:** separate passes for Music, Dashboard, idle and transients, recording indicator if chosen, then motion/compact composition and final quality review. Expand or reorder based on validated issues; do not treat 33 as a deadline. Independent panels and operational host/services require separate decisions.

## Island Visual v1 gate

A future visual v1 requires: (1) an explicitly approved scope covering each included original component and documenting deliberate omissions/replacements; (2) source-grounded width, height, padding, radius, alignment and clipping across declared logical viewports; (3) reviewed fonts, colors, icons, masks, shadows and asset rights; (4) measured or comparable entry, exit, intermediate and interruption motion; (5) synthetic hover, click, keyboard and gestures where relevant; (6) open/close/reopen/destruction with no stale state; (7) coherent Three-Pill/Single and transient priority; (8) positive-control tests and reproducible captures with backend, font and scale; and (9) preserved source revision, hashes, license and adaptation notes. Visual v1 does not require live services or imply production, layer-shell, multi-monitor or security readiness. No percentage is justified.

## Validation

Before edits, main was clean and synchronized at `9d85cf3feaec2a551f0bfe2d225826e00c6fafc9`; Minflair checkout was clean at the pinned SHA. Reexecuted `python -m unittest discover -s tests -v` in the controlled Qt 6.12 offscreen/software test environment: 9 Python tests passed; nested differential 47 passed, 0 failed, **1 skipped** (software shadow raster), preview 33 passed, 0 failed, 0 skipped. The known `WidgetLoader` `enabled` override QWARN remains. These are laboratory tests, not verification of any newly inventoried live panel. No QML, screenshot or session configuration was changed in this investigation.

### Stage 25 update

The stage 24 table above is a historical baseline. `notificationsCenter` now has a **PARTIAL, SYNTHETIC** source-derived laboratory implementation; its current evidence and unimplemented details are in the [stage 25 experiment](island-notification-center-experiment.md). No other missing inventory entry was implemented.

### Stage 26 update

The launcher entry above records the stage 24 baseline. It now has a **PARTIAL, SYNTHETIC** keyboard-focused laboratory implementation; see the [launcher experiment](island-launcher-experiment.md) for evidence and limitations. It is not an operational launcher.

### Stage 27 update

The historical Clipboard entry above is superseded by a **PARTIAL/SYNTHETIC** keyboard and visual fixture. See the [Clipboard experiment](island-clipboard-experiment.md). It is not a clipboard service and does not access real history.

### Stage 28 update

The historical Power Menu and Screenshot entries above are now **PARTIAL/SYNTHETIC** visual fixtures with no executable system actions. The source-derived geometry, keyboard checks and limitations are in the [action menu experiment](island-action-menus-experiment.md).

### Stage 29 update

The earlier System Usage entry is a historical baseline. It now has a **PARTIAL/SYNTHETIC** source-derived four-card laboratory composition; see the [System Usage experiment](island-system-usage-experiment.md). No operational monitor was implemented.

### Stage 30 update

The historical `systemTray_` menu entry above now has **PARTIAL/SYNTHETIC** local presentation and identity routing; see the [tray menu experiment](island-tray-menu-experiment.md). It remains independent of the real SystemTray and is not an operational integration.

## Stage 31 update

The earlier **MISSING** classification for `wallpaper` records the stage-24 inventory. The laboratory now has an inert synthetic implementation; see the [assessment](island-wallpaper-experiment.md) for software mask substitution, unverified graphics-backend effect fidelity and the 1040-unit compact-width limitation. This completes experimental representations of the named panels, not validation of Island Visual v1 or any production service.

## Stage 32 consolidated audit

Current experimental coverage for all eleven named IDs, the dynamic tray menu and transient/idle elements is consolidated in the [Island Visual v1 audit](island-visual-v1-audit.md). The stage-24 MISSING entries above are historical. The current implementations remain PARTIAL/SYNTHETIC, with compact-width defect V23-02 open and backend, motion and runtime evidence still incomplete. Control Center remains provisional and frozen.
