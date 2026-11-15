# Functional dependencies and visual architecture

Reference revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. SOURCE-CONFIRMED = inspected code, VERIFIED = read-only local observation, DOCUMENTED = upstream statement, HYPOTHESIS = plausible but untested, PENDING = unresolved. This is a bounded architectural model, **not complete reverse engineering**. No upstream code or assets are copied here.

## Graph model and coverage

The previous [dependency-edges.csv](dependency-edges.csv) remains unchanged as historical evidence. It mixes labels, granularity and type semantics, and includes duplicates such as `AppState`/`qml.AppState`; automatic aliasing could falsely merge instances and types. The separate curated [functional-nodes.csv](functional-nodes.csv) and [functional-edges.csv](functional-edges.csv) use stable IDs, node types, evidence/conditions/status/confidence and pinned revision. They are a **partial manual migration**, not a replacement or a claim that all 78 historical edges were verified. A component/type node denotes its source-level role, not each runtime instance. Edges point from the actor or consumer to the object of its action: READS/BINDS/INVOKES/SUBSCRIBES/LOADS/INSTANTIATES/SPAWNS and also WRITES/EMITS/PERSISTS. Thus a reverse traversal finds indexed actors, including writers and emitters; it does not prove they all fail if the target disappears. Do not treat every path as a causal dependency: conditions on separate edges may be mutually exclusive, state propagation and instance lifetimes may differ, and type-level cycles need not be runtime recursion.

`python tools/dependency_query.py state.app --reverse --depth 3` reports direct/transitive indexed actors and path-by-path evidence; omit `--reverse` to traverse outgoing relations. Depth is bounded 1–6, paths are simple except the closing edge of a cycle, and `--include-pending` includes pending edges. At the end of stage 4 the graph had 27 nodes and 36 edges, all source-confirmed, not a completeness metric; stage 5 extends it (see the core bar lifecycle audit). A source-level cycle `state.settings -> service.hypr -> state.settings` exists under different triggering conditions (`SettingsService.qml:478-480`, `HyprlandService.qml:109-112`); it is not proof of an infinite loop. Other cycles and hidden consumers are PENDING. Tests check forward/reverse traversal, cycle handling, endpoint and CSV integrity. Existing [AppState lexical index](appstate-references.csv) preserves 258 candidates; counts and classifications are automated, not semantic results.

### AppState reference review

The existing index contains 111 call, 110 read and 37 write **candidates**. Representative semantic checks demonstrate why labels cannot be accepted automatically:

| Candidate | Verified interpretation / evidence |
|---|---|
| `AppState.toggleWidget(...)`, `openWidget(...)` | Signal emissions, not ordinary method calls: declared signals and handlers `AppState.qml:53-54,313-318`; IPC emits them `shell.qml:23-36`. |
| `AppState.isWidgetOpen(...)` | Method call returning derived state (`AppState.qml:173-180`); textual invocation alone does not say which UI receives the result. |
| `AppState.barIslandWidth = ...` and `AppState.islandWidth = ...` | Writes to the same storage because of alias (`AppState.qml:17-20`, `IslandBar.qml:123-128`); counting two independent states would be wrong. |
| `Connections { target: AppState }` | Event subscription without `AppState.member` text (`WidgetLoader.qml:62-106`); absent from member index. |
| `onActiveWidgetChanged` | Implicit QML handler within singleton (`AppState.qml:295-312`), also absent from member index. |
| `islandClosing` checks | Binding/conditional reads vary by context; loader handles deferred opening (`WidgetLoader.qml:75-103`). |

Only these and the flows cited below were manually validated; the 258 occurrences were **not all individually classified**. Dynamic references, property dependencies in functions and aliases remain incomplete.

Coverage meanings: COMPLETE only when the indicated dimension is exhaustively verified; PARTIAL means some evidence; PENDING means not yet examined sufficiently; N/A means not applicable. This table is a ledger for the named elements, not a percentage of the whole repository. `C/R/D/U/T/E/L/X/S/V` = code inspected, responsibility, direct dependencies, direct users, transitive paths, events/state, lifecycle, external resources, side effects, execution validation.

| Element | Inventoried | C | R | D | U | T | E | L | X | S | V | Principal gaps |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| AppState | COMPLETE | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PENDING | all writers, race transitions and dynamic consumers |
| WidgetLoader | COMPLETE | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PENDING | socket failure and rapid toggles |
| SettingsService | COMPLETE | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PENDING | complete default/write failure and consumers |
| HyprlandService | COMPLETE | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PENDING | monitor events and read/write failures |
| NotificationService | COMPLETE | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PENDING | bus-owner conflict; notification action delivery |
| MprisService / AudioService | COMPLETE | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PENDING | full player selection and audio devices |
| SystemStats | COMPLETE | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | VERIFIED | observed process only, not failure behavior |
| Convex / Island | COMPLETE | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PENDING | complete composition, multi-monitor, focus and transitions |
| Theme / assets | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PENDING | PARTIAL | PARTIAL | PARTIAL | PARTIAL | PENDING | per-asset provenance and actual rendering |

## Functional flows

### Widgets and focus

SOURCE-CONFIRMED: an IPC `widgets.toggle/open` or socket connection emits `AppState` signals (`shell.qml:23-36`, `WidgetLoader.qml:137-150`). `onToggleWidget` and `onOpenWidget` enter internal functions (`AppState.qml:276-287,313-318`). Ordinary `isWidgetOpen` uses `activeWidget` and `activeWidgetsList`, whereas standalone windows are excluded (`:173-180`); Convex maps dashboard/center/right slots while Island maps bar widgets to center for arbitration (`:183-202`). Focus widgets replace other focus widgets without automatically closing bar widgets, while bar widgets replace same-slot occupants (`:230-274`). Closing clears tray pin and list membership (`:204-228`); changes to `activeWidget` also reconcile the list (`:295-312`). Different writers and an automatic handler are a possible ordering hazard, not a demonstrated race.

`WidgetLoader.qml:15-20` routes bar-handled widgets to style hosts and uses a separate internal flag for nonexclusive windows. `:25-40` activates a Loader on open and sets `isOpen=false` on close; `:121-128` deactivates it only after `fullyClosed`, then clears state. While Island is closing, eligible standalone openings are deferred via `_pendingOpen`; another toggle can cancel that pending open (`:62-106`). On construction, a process deletes a named `/tmp` socket and activates SocketServer on exit, and destruction deactivates the server (`:42-59,137-150`). **PENDING:** interleavings of multiple signals, missing `fullyClosed`, failed socket deletion/server bind and process lifetime need isolated tests. Do not launch a second full shell on the active session.

### Notifications

`NotificationService.qml:386-413` receives Quickshell `NotificationServer` events, marks them tracked, connects close/summary/body updates and routes them to `handleNotificationUpdate`. Selected messaging applications are grouped by application-name matching (`:71-80,153-240`); new objects are created as `NotificationData` (`:242-249`), non-transient items go to history, active popups are pruned to one and history is capped at 50 (`:22-30,265-302`). DND gates popups, with special urgency handling in the notification update path. Closing/removal destroys objects and removes list entries (`:63-69,91-118`). `NotificationData.qml:22-57,95-150` derives obscuration from style and widget states; progress expiry hides a popup, while locks and obscuration pause/reset or restart progress. Popup disappearance is distinct from removal from history. Both style hosts pass the service into downstream notification UI (`ConvexPanels.qml:15,49`, `IslandComponents.qml:23,116-125`); notification center reads and clears history (`NotificationCenter.qml:15-34,83-98`). PENDING: exact notification-action routing, all close/expiry paths and another daemon owning the notification bus; do not disrupt the live server.

### Media, audio and system

Quickshell MPRIS model creates delegates that register/unregister players and react to track/state (`MprisService.qml:384-396`); active metadata feeds Island and music UI. Playing position is notified every second only while playing (`:373-380`); shuffle/loop can fall back to `playerctl` (`:43-85`). Search for `killConfiguredPlayer` across `config/quickshell` found one call at `MusicPlayerControls.qml:75-80`: branch tests right mouse button while a player exists; the helper derives a configured binary and invokes `killall -9` (`MprisService.qml:285-310`). The shown `MouseArea` lacks an explicit `acceptedButtons`; whether the right-click branch is reachable in the actual Qt/runtime configuration is PENDING. No process was killed.

PipeWire audio source state and pending microphone restoration live in `AudioService.qml:11-14,32-60`; repeated 250 ms retries stop after two stable checks (`:103-129`). Playback controls use the active MPRIS player (`MusicPlayerControls.qml:61-82`). `SystemStats.qml:37-62,94-150` starts an interval-driven Python daemon and parses JSON; SystemUsage and lock UI consume values. `SystemInfoService.qml:173-210` uses power-supply uevents and 60-second fallback; Wi-Fi's visible control performs 2-second status checks (`WifiControl.qml:77-103`). These source intervals are conditional, not measured cost. Package update, game mode, recording, other network paths and all error handling remain PARTIAL; source alone does not establish what is essential to MyArchLinux.

## Convex and Island: composition, lifetime and interaction

`shell.qml:64-89,126-151` supplies an exclusive-area metrics panel plus overlay and Convex desktop surfaces. The comment says bar windows remain mapped after settings load; game mode modifies the exclusion behavior. The actual `BarOverlayWindow.qml:336-348` instantiates `Bar` with `styleEnabled: root.isPill`, while `Bar.qml:52-88` dynamically activates one of its style loaders. Therefore in this host the active visible bar content is Island when pill mode is active. Separately, `ConvexDesktop.qml:12-29,159-177` is a PanelWindow with a permanently `active: true` loader for ConvexBar once that desktop object exists; its mode, visibility, masks and content are distinct. A mapped PanelWindow does not imply every hosted component has identical lifetime. Neither style switch nor a global singleton's survival was tested dynamically.

| Responsibility | Category | Evidence / consumer / impact |
|---|---|---|
| Choice and shared settings | SHARED | `BarSettings.qml:17-30`, `Bar.qml:12-17`; changing style affects both host routing and geometry. |
| Visual sections | SHARED WITH DIFFERENT BEHAVIOR | `ConvexBar.qml:30-80` uses shared left/right sections and Convex center; Island uses three pill components (`IslandBar.qml:175-187`). Removing a section affects bar controls, not necessarily the other host identically. |
| Frame, floating popups | CONVEX ONLY in style table | `BarStyleConfig.qml:9-20` marks frame/floating popups for Convex; actual popup lifecycle spans other windows. |
| Expandable pill host | ISLAND ONLY in style table | `BarStyleConfig.qml:16-20`, `IslandBar.qml:92-128` route panels by target and media. |
| Widget state, notification data | SHARED WITH DIFFERENT BEHAVIOR | `AppState.qml:183-202`; `NotificationData.qml:27-33`; a state change affects both styles through different rules. |
| Layer-shell and keyboard focus | SHARED WITH DIFFERENT BEHAVIOR | `BarOverlayWindow.qml:23-31,86-90,373-390`; `ConvexDesktop.qml:22-38,83-89`; masks and focus grabs participate in interaction. |
| Animation | SHARED WITH DIFFERENT BEHAVIOR | Island close waits on three pill progress values before clearing state (`IslandBar.qml:190-219`); Convex has fullscreen transitions (`ConvexDesktop.qml:27-28,203-204`). Turning off animations changes transition paths, not just decoration. |
| Multi-monitor and hotplug | UNRESOLVED | Static search for screen/Variants found no explicit per-screen replication in the inspected bar paths; this is not proof of Quickshell's default screen behavior. `hyprctl -j monitors` returned one active monitor locally. No hotplug/resolution changes performed. |

`BarStyleConfig.qml:34-55` sets Convex height 40, Island height from `Constants` and top margin 8, side margin 0. Panel reservation and input masks are separate from content geometry (`shell.qml:64-89`, `BarOverlayWindow.qml:373-390`). `ConvexDesktop` additionally tests focused workspace fullscreen and uses a focus grab (`:22-38,83-89`). Per-output creation, focused-output changes, notification placement, full animation interruption and behavior after display removal remain PENDING.

## Visual identity and provenance

| Element | Evidence and consumers | Origin/license and portability limits |
|---|---|---|
| Size and animation tokens | `Constants.qml:9-33`: 2–48 size scale; Island idle height 36; animation durations 100–500 ms scaled by Hyprland, game and power state. Bar geometry and widgets consume them. | Project code; timings couple visual motion to state and power behavior. |
| Palette, alpha, shadow | `Theme.qml:11-44,68-74,121-147`: default dark/light colors and derived overlay/border/shadow, persisted/generated variants. `ConvexShape` and controls use Theme. | Project code; theme also runs processes and persistence, so it is not only presentation. |
| Typography | `SettingsService.qml:23-27` defaults to Geist and JetbrainsMono NF; `Constants.qml:9` binds font family. Font applier crosses application boundaries. | Font package origins/versions and licensing not individually verified; not all fonts are bundled. |
| SVG icons | `Core/Components/SvgIcon.qml:28-60` loads shell asset SVG and can recolor via QtQuick `MultiEffect`; `assets/capture.svg` has Tabler class; `assets/gpu.svg` has Lucide class. | Upstream README:325-336 credits Tabler MIT, Material Symbols Apache-2.0, Simple Icons CC0, and external themes GPLv3; per-file provenance is not established, and Lucide-marked assets require separate license verification. |
| Convex shape and Island pills | `ConvexShape.qml`, `IslandBackground.qml`, `IslandBar.qml`; shapes, geometry and animations couple to style and state. | Reuse is not yet authorized; determine provenance, GPL obligations and independent asset licenses before copying. |
| Screenshots and previews | `assets/*.webp`, `*.png` in upstream checkout | Their creation/provenance and reuse conditions are unresolved. |

Upstream README states GPL v3 for the project (`README.md:325-327`); `cli/Cargo.toml` specifically declares GPL-3.0-only for the CLI. Avoid inferring every asset's license or version from that declaration. Third-party theme repositories and fonts need individual review; this is evidence inventory, not legal advice.

Portability is relative: a generic `QtQuick` primitive with explicit data can be LOW, but no examined production component is asserted fully independent. `SvgIcon` is MODERATE/HIGH because it uses Quickshell shellDir, SettingsService scaling, Constants and Qt effects. `ConvexBar`, `IslandBar`, `BarOverlayWindow` and `ConvexDesktop` are HIGH: shared singletons, dynamic hosts, Quickshell windows, Wayland focus/masks and services cross presentation, behavior and integration. Isolating them requires explicit geometry, state, event, resource and lifecycle contracts; this is analytical, not an approved implementation.

## Decision and reverse-impact assessment

Functional requirements use REQUIRED only for confirmed goals. Implementation labels are proposals, not approval.

| Element | Functional need | Proposed treatment | Removal / substitution contracts / scenario D |
|---|---|---|---|
| AppState | REQUIRED for widget coordination as behavior, not this specific code | ISOLATE | A: widget routing/geometry/tray consumers break. B: preserve signal and slot semantics, aliases and state notifications. C: coordinate transition ordering and tray identity. D: removing a consumer may reduce one reference but not prove singleton removable. |
| SettingsService | REQUIRED for configurable styles as behavior | ISOLATE | A: style and other settings fail. B: preserve defaults, async load, save and readiness. C: coordinate orchestration with external integrations. D: removing one settings UI does not remove startup dependencies. |
| HyprlandService | REQUIRED compositor integration, exact features UNDECIDED | ISOLATE | A: fullscreen/layout and controls affected. B: preserve raw event and apply/read contracts. C: coordinate live state vs persisted config. D: remove consumers only after checking other bar/settings readers. |
| WidgetLoader | REQUIRED for some equivalent widget hosting; original mechanism UNDECIDED | INVESTIGATE | A: standalone windows and socket paths affected. B: preserve open/close/fullyClosed and IPC. C: coordinate delayed close and socket ownership. D: removing a widget may eliminate one loader/socket, not global infrastructure. |
| NotificationService | UNDECIDED | INVESTIGATE | A: notification center, hosts and server affected. B: preserve model/object lifecycle, DND, grouping and dismissal. C: synchronize data and visual lifetime. D: removing one visual host need not remove system notification service. |
| MprisService | UNDECIDED | INVESTIGATE | A: music UI and Island media decisions affected. B: retain active-player selection and metadata/control semantics. C: coordinate player model and position. D: absence of one widget does not prove MPRIS unused. |
| SystemStats | UNDECIDED | INVESTIGATE | A: metrics/system and lock identity consumers affected. B: preserve static and live data contracts. C: separate snapshot and streaming carefully. D: remove all consumers only after checking lock and settings. |
| Shared style constants / theme | REQUIRED for equivalent visual coherence, exact implementation UNDECIDED | ISOLATE | A: styles and geometry break. B: preserve sizes, colors and animation semantics. C: coordinate theme generation and host geometry. D: removing one style still leaves shared dependencies in the other. |
| Node provisioning | UNDECIDED | REMOVE CANDIDATE | Consumer chain not fully audited; no authorization to remove. |

## Validation and outstanding work

VERIFIED: clean local/remote starting state at `8667ad2`; pinned Minflair checkout unchanged; one active monitor via read-only IPC. No new resource benchmark was run: the prior ten-second observation is documented in [security audit](2026-11-15-security-qml.md) and is insufficient to attribute costs or claim optimizations. Three earlier isolated contract tests and graph query tests are runnable with `PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tests -v`; the dry-run test operates on a local fixture, not the real checkout. Graph edges are inspected examples, not exhaustive reachability, and any inferred transitive path is conditional.

Critical PENDING: classify remaining lexical AppState references semantically; enumerate all dynamic instances and event paths, including service unavailability and user actions; complete Convex/Island trees and output/hotplug behavior; obtain verified per-asset licenses and visual resources; close operational dry-run, XDG, backup and package-consumer gaps. Battery sudoers state remains inaccessible without separately approved privileged inspection; no sudo attempted. No removal or replacement has been approved or performed.
