# Core widget and bar lifecycle: bounded vertical audit

Reference: Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`; paths and line numbers are in that tree. SOURCE-CONFIRMED means inspected at this revision; VERIFIED ISOLATED means original source executed with specified stubs; VERIFIED RUNTIME means an observation of the existing session; HYPOTHESIS means unproven; PENDING means not tested or not fully traced. The closed scope is ordinary bar widgets and nonexclusive standalone windows, the Convex/Island host path, their common notification layer, and the named state/service contracts. This audit does **not** claim exhaustive QML lifecycle, all failure paths, or multi-monitor behavior.

## Entry, state transition and teardown

SOURCE-CONFIRMED: Hyprland starts `qs` using `config/hypr/autostart.lua:1-10`. `shell.qml:23-36` exposes `widgets` IPC: toggle/open emit QML signals on AppState; close invokes `closeWidget`. `ShellModules.qml:15-80` creates per-ID WidgetLoaders for bar and drawer IDs, and `:82-129` uses nonexclusive loaders for settings, keybinds, package manager and pomodoro. Each WidgetLoader runs `rm -f /tmp/quickshell_<id>` on completion and enables its SocketServer on process exit (`WidgetLoader.qml:42-59,137-150`); an accepted connection emits toggle. The fixed socket paths and notification server mean a second full shell was not launched. A process exit handler enables the server regardless of the deletion command's exit code; actual bind errors/recovery are PENDING.

`AppState.qml:11-33,53-54` holds activeWidget, activeWidgetsList, focus flags, tray and bar/notification geometry. `toggleWidget` and `openWidget` are signals, consumed by internal handlers `:313-318`; `closeWidget` is a method. The transition depends on ID and style:

| Input / precondition | SOURCE-CONFIRMED transition | Consequence / limit |
|---|---|---|
| Open regular focus widget | `openWidgetInternal` removes previous focus IDs, retains bar IDs and assigns activeWidget (`AppState.qml:230-258`). | Focus widgets are launcher, clipboard, wallpaper, screenshot and powerMenu (`:32,63-69`). |
| Open bar widget | Replace IDs sharing `getSlot` and append new ID (`:183-202,260-274`). | Convex has left/dashboard, center/music-calendar-systemUsage, right/control-center-notifications-tray; Island's bar arbitration uses center. |
| Toggle open / closed | Close if `isWidgetOpen`, otherwise open (`:173-180,276-287`). Empty toggle closes all. | Setting `activeWidget` also triggers reconciliation (`:295-312`). |
| Standalone ID | AppState internal opening ignores it (`:230-232,281-282`). | Its nonexclusive WidgetLoader listens to same signal and owns `_isInternalActive` (`WidgetLoader.qml:62-106`). |
| Close regular | Remove ID from list, clear active and tray pin where applicable (`AppState.qml:204-228`). | `onActiveWidgetChanged` may further filter bar IDs; caller must not assume list and last active ID are independent. |
| Nonexclusive open while Island closing | Loader sets `_pendingOpen`; later `onIslandClosingChanged` activates; a further toggle cancels pending (`WidgetLoader.qml:62-103`). | Applies only while its Connection is enabled (`:105-106`). |

In `WidgetLoader.qml:15-20,25-40`, `_isActive` combines routing and exclusive/internal state. On open it activates `Loader` and sets its item `isOpen` immediately or on Loader.Ready (`:109-118`). On close it sets item `isOpen=false` and `_isClosing=true`; `fullyClosed` disables the Loader, clears internal state and calls `AppState.closeWidget` (`:121-132`). If the loaded type never emits that signal, the shown loader code has no independent timeout: continued allocation is a **source-derived conditional risk**, not a reproduced defect. `AppWindow.qml:31-43` hides and emits `fullyClosed` synchronously on close; `OverlayWindow.qml:56-63,74-98` can delay closing, but stops its close timer when reopened and has an immediate path when another focus widget takes over. `SidebarWindow.qml:65-95,198-215` includes animation and completion paths. Teardown and repeated-open interleavings across all component types remain PENDING.

VERIFIED ISOLATED: `tests/test_appstate_qml.py` runs **the unmodified AppState source at the pinned clean revision** with Qt 6 offscreen, inert Quickshell/SystemTray/Settings/Constants stubs, temporary HOME and invalid session D-Bus address. `tests/qml/tst_appstate.qml` verifies signal-driven Convex and Island slot behavior, coexistence of focus and bar widgets, replacement of focus widgets, rapid sequential toggles, standalone exclusion and aliases. A style change alone leaves both previously opened Convex slots in AppState until the next open reconciles the Island slot in this isolated fixture. This is **not** a claim about the full shell: real host Connections may close or modify state during a style change. Tests do not exercise real IPC, animation, Qt/Quickshell window types, signals from hosts, process failure, multi-monitor or asynchronous user interaction.

## Surface, component, service and state lifetimes

| Layer | SOURCE-CONFIRMED behavior | Unresolved |
|---|---|---|
| Surface | `shell.qml:64-89,126-141` creates metrics PanelWindow, BarOverlayWindow and ConvexDesktop; both latter `visible` bind to `settingsLoaded`; code comments describe keeping windows mapped after readiness. The metrics surface uses Top layer and Auto exclusion, except game mode Ignore. | Actual compositor mapping and Quickshell destruction/recreation observed during switch; behavior before settings loaded. |
| Convex component | ConvexDesktop is instantiated by root, its content is guarded by `isConvexMode`; `ConvexDesktop.qml:107-123,159-177` keeps a loader `active: true` for `ConvexBar` in the host's object tree. Its opacity/visibility and input mask vary (`:111-113,211-233`). | Exact Qt effective visibility/destruction across transition and game mode; do not equate hidden with unloaded. |
| Island component | `BarOverlayWindow.qml:336-348` instantiates `Bar`, setting `styleEnabled` to pill mode; `Bar.qml:52-69` activates a matching style Loader. Island pill target loaders are active according to `isTarget` (`IslandCenterPill.qml:244-263`, `IslandLeftPill.qml:107-120`). | Loader destruction ordering relative to Settings Connections on rapid style switch. |
| Services | Root explicitly creates one NotificationService and passes it to both hosts (`shell.qml:60-62,130-140`); AppState/SettingsService are singleton declarations. | Singleton creation/destruction is demand/engine dependent; style change alone is not proof they are recreated or retained in a tested session. |
| State | `SettingsService.barStyle` default convex; on changed after loading it schedules 500 ms save (`SettingsService.qml:34-40,191-225`). AppState widget/geometry state is in-memory; aliases share storage (`AppState.qml:11-25`). | Settings write failure and host-specific transition outcomes. |

### Style switch with a widget open

SOURCE-CONFIRMED: bar settings assigns `SettingsService.barStyle` (`BarSettings.qml:17-30`). `SettingsService.qml:437-453,478` normalizes loaded style and sets readiness after load; `onBarStyleChanged` schedules save only once ready. Missing/empty JSON schedules defaults; parse failure logs and falls back to balanced profile; the saver lacks a shown `onExited` check (`:458-478,489-491`). A write may fail without a shown UI acknowledgement; actual failure behavior PENDING.

`BarOverlayWindow.qml:33-83,309-313` reacts to style changes and stops/rebinds transition geometry; `Bar.qml:52-69` changes Loader activation based on style and host `styleEnabled`. `ConvexDesktop.qml:22-38,56-68` independently reacts to style and game mode. While IslandBar exists, `onBarIslandModeChanged` calls `closeImmediately()` when leaving Island and `updateContent(activeWidget)` when entering (`IslandBar.qml:304-325`). `closeImmediately` resets Island progress, target, and flags; its conditional `if (SettingsService.barIslandMode && isHostPanel)` limits when it clears activeWidget (`:227-239`). The ordering between Loader deactivation, this handler and host transitions is not established by static reading. Convex-to-Island with an open widget and the reverse are therefore **PENDING**, including preservation/closure of the widget and notification. No style change was made in the real session.

## Geometry, focus and animation contracts

`BarStyleConfig.qml:9-20,34-55` describes Convex frame/floating popups and Island pill/expandable host; Convex base height 40, Island height `Constants.islandBarHeight` (36 from constants), Island top margin 8, side margins 0. `barSurface` reserves the margin plus height after loading (`shell.qml:64-78`). This is layout/exclusion geometry, distinct from rendered shapes and interactive regions.

`BarOverlayWindow.qml:23-31,86-90,373-390` is a Quickshell Top PanelWindow with exclusion Ignore, focus only for an open focus-requiring Island host, and an input mask comprising pill bounds plus an expandable area. It uses `HyprlandFocusGrab`; when cleared, it checks `pidof slurp` and closes the active host only if slurp is not running (`:125-145`). Its outside-click area closes the host and calls `AppState.closeAllWidgets` (`:322-333`). `IslandBar.qml:21-23,44-80,132-155,268-285` exposes overlay bounds/focus, requests focus with 30/90 ms retry and forwards keys; panel widths/heights in each pill interpolate idle to target using `openProgress` (`IslandLeftPill.qml:14-37`). These are QML logical item/region values, not measured physical pixels.

`ConvexDesktop.qml:22-38,83-89,211-233` uses a full-surface PanelWindow, style-specific masks, fullscreen-dependent progress and keyboard focus grab. `ConvexPanels.qml:20-42,44-59` composes dashboard, right host and bottom drawer, with outside-click closure. `ConvexShape.qml:11-25,27-70,73-98` renders a generated path from measured left/center/right widths, using QtQuick Shapes and optional shadow. `IslandBar.qml:92-128` chooses a left/center/right target based on widget and media state and synchronizes idle dimensions through AppState aliases.

Island close sets `isRemoving` and `AppState.islandClosing`, sets all three pill target progresses to zero, then `checkFinishClosing` waits for all three zero before clearing target and shared flags (`IslandBar.qml:190-219`). Each pill's animation `onRunningChanged` calls that checker; e.g. `IslandCenterPill.qml:403-413`. When `HyprlandService.enableAnimations` is false, `close()` directly calls `finishClosing`, avoiding reliance on an animation completion. **HYPOTHESIS/PENDING:** `Constants.durationFactor` can also become zero in game/power-saver conditions while enableAnimations is true (`Constants.qml:27-33`); exact Qt zero-duration ordering and interaction with close completion must be tested, not inferred to be broken. A new target during closing sets `isRemoving=false` and flags back to open (`IslandBar.qml:163-187`); repeated transition races are not fully validated.

Only one monitor was observed previously. No explicit per-screen replicator was established in the inspected host files; no conclusion about the framework's default screen or hotplug can be drawn from that absence. Per-output globals, scale/resolution, input region transformation, hotplug and teardown remain PENDING and were not tested on the laptop.

## Notifications in both styles

`NotificationService.qml:386-413` tracks incoming notification, connects close/summary/body changes and calls update. `:71-80,153-240` groups selected messaging applications; `:242-302` creates NotificationData, updates active/history models, prunes active popups to one, excludes transients from history and caps history at 50. `NotificationData.qml:22-57,95-150` differentiates transient status, DND/urgency, lock/obscuration and popup progress; hidden popup is not necessarily deleted history. Action delivery and collision with another notification server remain PENDING.

`ConvexNotifLayer.qml:4-11` and `IslandNotifLayer.qml:4-10` both extend `BaseNotifLayer` with different scope and Convex flag. `BaseNotifLayer.qml:18-29` derives current data and size (380 plus flare width; min height differs by style), `:51-90` distinguishes active-list removal from dismissing transient/closed objects, and `:104-149` manages hover locks and double-buffered contents. `:152-167` hides/scales popup as a host opens. `:170-187` includes a removal fallback timer tied to `Constants.animExpressive`, including zero-duration conditions, because animation callbacks may not occur when disabled. `IslandCenterPill.qml:17-20,387-413` prioritizes active notifications over OSD and integrates removal animation; `IslandBar.qml:259-265` publishes notification dimensions and activity to AppState. `NotificationData.qml:27-33` uses different obscuration tests for Island and Convex. Full positioning and action invocation for all hosts, and transitions on style change, remain PENDING.

## Shared responsibilities, visual and portability contracts

| Responsibility | Category | Evidence and contract to preserve |
|---|---|---|
| Choice and settings readiness | SHARED | `SettingsService.qml:34-40,437-453,478`; async readiness and change/save semantics. |
| Frame and continuous bar shape | CONVEX ONLY | `ConvexShape.qml:27-98`, `ConvexDesktop.qml:125-135`; logical widths and frame masks drive drawing and interaction. |
| Pill target and content loaders | ISLAND ONLY | `IslandBar.qml:92-128`, `IslandCenterPill.qml:244-263`; target, contents, progress and cleanup. |
| Widgets, focus and notifications | SHARED WITH DIFFERENT BEHAVIOR | AppState slot routing, ConvexPanels and Island hosts above; shared data with different spatial/closing behavior. |
| IPC and operational services | SHARED | `shell.qml:23-36`, `WidgetLoader.qml:137-150`; routing must not assume only one presentation. |
| Multi-output, failure and reload behavior | UNRESOLVED | No safe dynamic multi-monitor or server-conflict test. |

`Constants.qml:9-33` combines size/typography tokens and animation durations dependent on HyprlandService, DisplayProfileService and power state; it is not purely visual. `Theme.qml:11-44,68-74,121-147` combines palette derivation, settings and persistence. `SvgIcon.qml:15-18,28-60` consumes font scaling, Constants, QtQuick MultiEffect and `Quickshell.shellDir/assets`; `ConvexShape` consumes Theme, Constants, shadow and game/power services. Island background/pills consume Theme, shared metrics, active state and MPRIS/notifications. These components mix presentation, behavior and integration: plausible isolation boundaries are data/geometry inputs, theme tokens, interaction outputs, and completion contracts, but a design or rewrite has not been approved.

Portability: ConvexShape MODERATE to HIGH (Qt Shapes/Effects, project theme and service conditions); IslandBar and ConvexDesktop HIGH (global state, host semantics, Quickshell/Hyprland, child graph); SvgIcon MODERATE (asset resolver, font scale, Qt effects and theme context). Lower coupling is not permission to copy. README credits Tabler MIT, Material Symbols Apache-2.0, Simple Icons CC0, external themes GPLv3 (`README.md:325-336`), while CLI declares GPL-3.0-only (`cli/Cargo.toml`); classes in some SVGs imply third-party origin but do not establish each asset's provenance. Fonts, individual SVGs, generated palettes and redistribution terms still require review.

## Reverse impact and readiness

| Element | Known direct actors/dependencies | Change impact / contract to preserve; confidence |
|---|---|---|
| AppState | IPC emitters, loader subscribers, Island and Convex readers/writers; SettingsService and SystemTray | Widget and tray coordination affected; preserve signals, slot policy, aliases and notification state. Source-confirmed relationships, complete impact PENDING. |
| WidgetLoader | ShellModules creates it; AppState, Quickshell Process/SocketServer, loaded component | Standalone windows/socket clients affected; preserve timing and `fullyClosed` handshake. Medium due to dynamic paths. |
| SettingsService | bar settings writes; bar/hosts read; HyprlandService and persistence | Style and startup readiness affected; preserve normalization and load/save error semantics. Medium. |
| HyprlandService | bar, shape and Constants; Hyprland/`hyprctl`/Python | Focus/fullscreen/animation and settings behaviors affected; preserve state and event contracts. Medium. |
| NotificationService | shell instantiates/passes; both hosts and NotificationData | Server, active/history and DND impacted; retain model and object lifecycle, not only visual data. Medium. |
| ConvexDesktop | shell creates; ConvexBar/ConvexPanels, AppState and Quickshell | Frame/panels/focus lost if removed; preserve exclusion/mask/geometry and service handoff. Medium. |
| BarOverlayWindow | shell creates; Bar, AppState, WlrLayershell and focus grab | Island presentation, input/focus and outside dismissal affected. Medium. |
| ConvexBar / IslandBar | desktop or Bar loader hosts; theme/state/widget services | Respective style and interactions lost; retain geometric and notification contracts on substitution. Medium. |
| Theme / Constants | both styles and many components; service-dependent token computation | Visual identity and transition timing affected; separate pure tokens from state-dependent values only after tracing consumers. Medium. |

Future MyArchLinux functional needs: REQUIRED = choice of Convex and Island, Hyprland, and configurable behavior implied by confirmed project goals; media, notification policy, metrics, GitHub integration and game mode remain UNDECIDED. AppState/SettingsService ISOLATE and bar implementations INVESTIGATE are proposals, not authorizations. A future design needs explicit state arbitration, host/surface and input geometry, asynchronous readiness, animation-independent completion, and external integration failure contracts. It is not yet ready for a final implementation decision: widget transitions in real hosts, output handling, source-level consumers and asset rights remain incomplete.

User decisions that materially change architecture, to resolve later: (1) notification history/DND and server policy; (2) media/MPRIS integration and player selection; (3) which widgets and metrics are needed continuously versus on demand; (4) multi-monitor behavior and which screen hosts each panel; (5) optional game mode and external theme/application integration. No choice is made here.

## Coverage and validation

| Scoped flow | Source | Isolated actual source | Live session | Remaining |
|---|---|---|---|---|
| AppState signal/slot arbitration | SOURCE-CONFIRMED | VERIFIED ISOLATED selected sequences with stubs | PENDING | all IDs/interleavings and real integrations |
| WidgetLoader open/close/socket | SOURCE-CONFIRMED main path | PENDING | PENDING | error, interruption and missing-signal cases |
| Style switch with open widget | SOURCE-CONFIRMED partial | AppState-only style change | PENDING | host/Loader event ordering, focus, notifications |
| Island close and zero durations | SOURCE-CONFIRMED branches | PENDING | PENDING | game/power zero duration, interruption |
| Common notifications | SOURCE-CONFIRMED partial | PENDING | PENDING | actual server/actions/competition and all visual states |
| Multi-monitor | SOURCE-CONFIRMED partial | PENDING | one monitor previously observed | per-output ownership, hotplug/scale |

`PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tests -v` exercises the isolated QML fixture, graph integrity/traversal and previous temporary filesystem/Git fixtures. Only the AppState test executes original QML; mocks and offscreen execution limit the conclusions. Graph is incomplete and mixed relationship types are not all failure dependencies; use `--types READS,BINDS` to filter or inspect each condition, and do not treat reverse paths as proof of safe removal. The existing security issues (unverified sudoers rule, dry-run pull, XDG divergence, non-transactional backup, MPRIS kill branch and asset provenance) remain open. No privileged command, live installer, session modification or full shell test was run.
