# Project state

Last updated: 2026-11-16. Foundation, five bounded Minflair audits and a sixth-stage architecture proposal are documented; the proposal awaits user review and implementation has not started.

## Updated project vision — user direction for stage 7

MyArchLinux is intended as a cohesive, minimal, modular, keyboard-focused Arch Linux environment that progressively replaces Omarchy for daily use, not merely a shell or dotfiles collection. Minflair is the primary visual reference; Omarchy is a later usability and functionality reference, including possible packages/AUR, themes, wallpaper, launcher, Omasnap, Wi-Fi and Bluetooth; Frameshell remains a complementary future functional reference. Those capabilities are investigation topics, not approved implementation. Quickshell/QML remain under evaluation.

The user set this order: (1) visual reverse engineering of Minflair; (2) MyArchLinux visual specification; (3) incremental own shell; (4) Arch environment development/integration; (5) performance, usability and maintenance refinement. Prior architecture remains a proposal pending approval. Do not implement the shell or begin a broad Omarchy/Frameshell audit in this stage.

## Confirmed decisions

Hyprland compositor; Arch Linux initial development base; Minflair primary visual reference; Frameshell later functional reference; Quickshell under evaluation; Convex and Island are initial bar targets. Default applications and integrations are undecided. The user approved selective Minflair visual code reuse, minimal adaptation, comparative testing and GPLv3 for the future shell in Prompt 08; see [decision](docs/decisions/0001-visual-reuse-gplv3.md). The exact version-only/or-later formulation, final distribution composition, assets and architecture remain undecided. No full shell implementation or removal is approved in this phase.

## Verified state

Private GitHub repository: https://github.com/PedroAugustoOK/myarchlinux (main). Existing separate MyArch work was not modified. On the laptop, Minflair checkout is clean and shallow at `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`; GitHub upstream main returned the same SHA at inspection. This is not proof that all installed files came from that revision. The installed Quickshell tree matches the checkout except for an extra frame directory; Hyprland configuration has differences and extra files. See [initial audit](docs/audits/2026-11-15-minflair-initial.md) and [initial graph](docs/audits/dependency-edges.csv) for methods, evidence, versions, runtime snapshot and limitations.

## Completed and in progress

Foundation, recovery notes, initial GitHub synchronization, environment and installed-tree inspection, initial operational and architectural mapping, preliminary classifications and typed graph. No original installation was modified. The audit is incomplete: full CLI/shell call chains, runtime lifecycles, transitive consumers, graph cycles, complete inventory, license provenance and safe tests remain pending. All classifications are proposals, not approved decisions. `update --pull --dry-run` can pull according to source; do not execute it on the live checkout. Settings JSON may contain a token; never collect or publish it.

## Second-stage operational findings

See [operational architecture, comparison, effects and validation](docs/audits/2026-11-15-operational-architecture.md) and the expanded dependency graph. Rust and shell provide separate install/update pipelines; bootstrap delegates to Rust, but historical invocation on this laptop is unknown. Selection disables future application rather than removing installed files. Backup covers selected files, not a complete system rollback. A local-only isolated Git fixture confirmed the installed built binary advances a checkout with `update --pull --dry-run` before failing on a deliberately missing package list; later phases and binary build provenance remain unverified. A separate isolated fixture verified that Rust CLI and Python helper resolve different preference paths with non-default XDG_CONFIG_HOME; live consequences remain unverified. The observed Python metrics child serves system usage, settings and lock-screen consumers in source. Additional operational removals are proposals only.

## Third-stage security and QML findings

See [security and QML audit](docs/audits/2026-11-15-security-qml.md), [service inventory](docs/audits/qml-services.csv), and [AppState reference index](docs/audits/appstate-references.csv). The installed battery helper is user-writable; access to the sudoers directory was denied, so an active unsafe rule is not confirmed. Do not test privilege escalation. Three isolated tests reproduce XDG path divergence, the local Git dry-run pull, and partial file-merge restoration; neither changes the live install. Main state routing and several service and bar paths are mapped, not exhaustive. One short process sample is documented with limitations. No removal or rewrite approved.

## Fourth-stage functional and visual findings

See [functional and visual architecture](docs/audits/2026-11-15-functional-visual.md), [curated nodes](docs/audits/functional-nodes.csv) and [curated edges](docs/audits/functional-edges.csv). Previous graph and lexical index remain intact; the curated graph is a partial manual migration, not exhaustive. Use `python tools/dependency_query.py state.app --reverse --depth 3` for conditional indexed paths; traversal does not establish safe removal. ConvexDesktop independently hosts a continuously active Convex loader, while the bar overlay enables its Bar content for pill mode. One monitor was observed; multi-monitor behavior remains unverified. MPRIS force-kill appears in a right-click branch whose actual reachability is unverified. No components removed or rewritten.

## Fifth-stage bar lifecycle findings

See [core bar lifecycle](docs/audits/2026-11-15-core-bar-lifecycle.md). The pinned original AppState is now tested with Qt6 offscreen and inert service stubs; selected slot, signal, alias and repeated-toggle behavior passed. This is not a test of live hosts or full style switching. ConvexDesktop keeps a Convex loader active while its host exists; the Island host uses conditional loaders and has explicit close completion and notification fallback paths. Loader/surface ordering, style changes with open widgets, real notification service failures, zero-duration transitions and multi-monitor remain pending. The expanded graph and query type filter remain an incomplete evidence index. No changes to Minflair or user session were made.

## Sixth-stage proposal — awaiting approval

Read [functional scope](docs/architecture/functional-scope-proposal.md), [critical contracts and validation](docs/architecture/critical-contracts-validation.md) and [architecture proposal and roadmap](docs/architecture/architecture-proposal.md). The recommended direction is a bounded Quickshell/QML evaluation and project-owned contract-guided composition; neither is accepted. Initial content, widget switch policy, multi-monitor policy, notifications/media and visual reuse require user decisions. This remains a proposal; do not begin implementation without user approval.

Original AppState and WidgetLoader were run together with inert Quickshell process/socket/window substitutes and a synthetic child. A stale `fullyClosed` signal after reopen causes the original loader to unload in that fixture; real component reachability remains unverified. Seven Python tests and nested Qt Quick Test reported zero skips in this environment; see validation report for exact command, versions, warning and limits. Previous sudoers, dry-run, XDG, backup, MPRIS and licensing risks remain open.

## Seventh-stage visual specification — partial, awaiting review

See [visual specification and coverage](docs/visual/minflair-visual-specification.md) and [priority asset provenance](docs/visual/visual-assets-and-licenses.md). The current priority is a source-grounded visual identity specification for Convex and Island before implementation; Omarchy is a later usability and functional reference, not investigated in this stage. The architecture proposal remains unapproved. The original Convex `getPath` is tested offscreen at selected points with inert stubs; eight cubic segments are source-confirmed and isolated-tested. Seven Python tests and nested Qt Quick Test (16 passes including setup/cleanup, zero skips) passed. No screenshot was made, so rendered appearance, actual font/theme, animation timing, complete geometry, multi-output and live host interactions remain pending. Original assets were not copied. Font package licenses were inspected locally, while individual icon provenance is largely unresolved. The battery sudoers, dry-run, XDG, backup and MPRIS risks above remain open.

## Eighth-stage visual extraction — experimental, not production

See [extraction report](docs/visual/visual-extraction-experiment.md), [laboratory and provenance](experiments/visual/README.md), and [GPLv3 decision](docs/decisions/0001-visual-reuse-gplv3.md). ConvexShape and IslandBackground have faithful reference copies and small adapted derivatives; original ThemedShadow is included only for the reference fixture. The originals are hash-checked. Eight sampled Convex path cases match exactly, and shadow-free same-backend raster cases match with positive fill checks. Initial image comparisons accidentally captured an invisible container; these were discarded and the fixture corrected. Shadow, GPU/Wayland, animation timing and production host integration remain pending. Components are conditionally suitable for experimentation, not approved for production. No Minflair installation or session was modified.

## Ninth-stage MCP and fidelity — partial

See [MCP and fidelity validation](docs/visual/mcp-and-fidelity-validation.md). `quickshell-mcp` 2.17.0 is installed in an isolated user-cache venv and was actually contacted over stdio; documentation, compatibility and static QML calls succeeded. A restrictive project config was written, but `codex mcp get` did not discover it and project trust was not configured; Codex loading and allowlist enforcement remain unverified. No global Codex server changed. Qt Live Preview MCP deferred; no compatible target/server confirmed. Island shadow property/policy comparisons and translucent composite tests passed; a positive shadow pixel probe was skipped because no shadow appeared in the software fixture. This does not validate shadow fidelity. IslandLeftPill assessed, not copied; original files preserved. Prior GPL, sudoers, dry-run, XDG, backup and MPRIS concerns remain open.

## Tenth-stage Codex and shadow diagnostics — bounded

See [Codex and shadow diagnostics](docs/visual/codex-shadow-diagnostics.md). `tools/codex_mcp_probe.py` starts the installed Codex app-server with a temporary Codex home and a synthetic trusted project holding the same project config: it connects quickshell-mcp, exposes exactly the nine allowed tools and performs real PanelWindow and synthetic QML validation calls. This verifies client filtering in the isolated Codex session, not trust or tool availability in the user's actual session; no global trust changed. In the software/offscreen fixture the original shadow is active, visible and parameterized; an independent visible red RectangularShadow also captured white while a same-geometry red Rectangle rendered. This supports a renderer/capture limitation but does not establish its exact internal cause. Shadow pixel equivalence remains skipped. Reference files and production session were unchanged; no larger component extracted. Qt preview MCP remains deferred.

## Eleventh-stage Island pill experiment — bounded

See [IslandLeftPill experiment](docs/visual/island-left-pill-experiment.md). The pinned original and minimal adapted derivative are compared with a synthetic host, logo, workspaces and dashboard in Qt offscreen/software. Geometry at five progress points, selected shadow-free pixels, a click request, loader lifecycle and animation endpoints were tested. No real assets, complete bar, actual compositor or real dashboard are represented. Shadows and temporal frame fidelity remain pending. The current agent session has no exposed quickshell MCP tools; isolated Codex verification from stage 10 remains valid but is not proof of actual-session loading. No source installation or session was modified.

## Twelfth-stage partial Island preview — experimental

A normal-window [preview and capture instructions](experiments/visual/preview/README.md) use the adapted left pill and background, with explicitly synthetic center, right, logo, workspaces and dashboard. `experiments/visual/preview/run.sh` opens it; Space/click, W, A and Esc control the lab. Five tracked PNGs are synthetic offscreen/software QML renders, not screenshots of the installed Minflair. Automated layout, click, expansion, interruption and resize tests run without a compositor; shadows and full host/animation fidelity remain unvalidated. The Minflair session and configuration were not changed. No production shell or Prompt 13 started.

## Thirteenth-stage Island clock — experimental

User reported the stage-12 preview animations are fluid; preserve that feedback without treating it as a benchmark. [IslandClock experiment](docs/visual/island-clock-experiment.md) documents the original and adapted clock, partial idle-only center, reference hash, tests, screenshots and missing recording/notifications/OSD. No full IslandCenterPill was extracted. The active session exposes the nine restricted quickshell MCP tools and a Qt Text documentation call succeeded. Preview S/D/H toggle seconds/date/12-hour; marker click opens only, Space toggles. At width 320 the expanded left bounds overlap center; no unapproved geometry correction was made. Shadows remain unvalidated, and all production shell decisions remain pending.

## Fourteenth-stage Island right pill — experimental

See [right pill experiment](docs/visual/island-right-pill-experiment.md). The original IslandRightPill is hash-preserved and a minimally adapted derivative is integrated in the preview. Media art, controls, visualizer and tray are synthetic; there is no MPRIS/SystemTray connection. R toggles right panel, M cycles control/paused/playing, T toggles tray. A local host closes one side before opening the other; the disabled-animation transition edge was corrected and tested. Geometry, selected pixels and endpoints were compared in isolated fixtures; real effects, temporal fidelity and original child appearance remain pending. Stage-13 captures are retained. No production shell or Prompt 15 started.

## Fifteenth-stage center expansion — experimental

See [center expansion assessment](docs/visual/island-center-expansion.md) and [preview](experiments/visual/preview/README.md). The preview now has a partial original-contract center, reused clock/background and synthetic calendar; C or clock click toggles it. Host closes before switching left/center/right and maps dashboard/calendar/controlCenter-or-music to the target. Tested cases cover progress formulas, endpoint animation and six target pairs, interruption and replacing a pending target; this does not establish all races or full original center fidelity. Center at width 320 can overlap a playing-width right pill. Stage-14 captures were preserved; shadows and real services remain pending. No shell or Prompt 16 started.

## Next priorities

Review the experimental visual extraction with the user; validate shadow effects, host integration, live-equivalent rendering, motion and resources in a safely isolated environment before claiming visual fidelity or production readiness. Seek user approval for scope, visual fidelity and architecture before implementation. When authorized, resolve critical host/animation and multi-output tests in a disposable compositor, and review asset provenance. Preserve the operational security gaps; do not use sudo without explicit authorization. Keep source, isolated, runtime, hypotheses and decisions distinct.

## Recovery on a fresh Arch installation

1. Install Git using the Arch package manager and install Codex CLI following current official OpenAI instructions; authenticate GitHub and Codex separately.
2. Clone the private repository using authorized GitHub credentials and enter it.
3. Read AGENTS.md, this file, the audit documents and Git history before resuming.
4. Check `git status -sb`, `git log -5 --oneline` and the remote branch; continue recorded pending work rather than repeating completed investigations.
5. Git does not preserve ignored or untracked files, unpushed changes, credentials, or complete system state. Maintain a separate secure backup of unversioned data and verify remote synchronization before reinstalling.

## Stage 16 — Island fidelity refinement

The experimental preview now uses an adapted original AnimatedMinflair vector and source-derived synthetic workspace indicators and equalizer geometry. The user reported earlier animations fluid; post-change performance has not been benchmarked. Three additional GPLv3 reference files and hashes are preserved; no external assets were copied. Offscreen tests compare the original and adapted logo statically and exercise intro and disabling animation. The workspace and media models remain synthetic and are not full upstream implementations. A short-lived normal Qt 6.12 window reported GraphicsInfo.OpenGL and captured only the QML item; GPU and hardware acceleration were not established. Shadows remain pending. Read [fidelity assessment](docs/visual/island-fidelity-refinement.md) and [preview instructions](experiments/visual/preview/README.md) before continuing. No shell or real services were added.

## Stage 17 — consolidated Island preview

The experimental Island is **READY WITH LIMITATIONS** as a visual reference, not production-ready. Workspace click-to-host and animation-interruption coverage now catches and fixes a stuck intermediate width. A normal Qt 6.12 window reported GraphicsInfo.OpenGL; an isolated original/adapted IslandBackground shadow comparison matched for one controlled parameter set with visible exterior pixels. Software shadow comparison remains skipped and broader effects are pending. The QML preview and user session remain separate. Candidate Quickshell host contracts and unapproved architecture decisions are documented in [readiness](docs/visual/island-consolidation-readiness.md). No real PanelWindow or services were created.

## Stage 18 — Single Island preview

The experimental preview offers Three-Pill and Single modes. The latter reuses the adapted logo, clock and synthetic visualizer with source-derived dynamic geometry. Explicit synthetic media availability and playback are separate; panel intent and visual target are separate. Mode changes close/reset transitions and preserve preferences. No system services or layer surface were introduced. See [Single mode assessment](docs/visual/island-single-mode.md) and [preview instructions](experiments/visual/preview/README.md). The partial center, synthetic content, shadow and compact-layout limitations remain; the shell is not implemented.

## Stage 19 — experimental dashboard

The preview loads a source-layout-derived dashboard in Three-Pill and Single with synthetic profile, contributions, updates and quotes. The loaded content determines the expanded panel dimensions; other fixtures retain their dimensions. This is a partial visual adaptation, not a GitHub or update integration and not full dashboard fidelity. Original DashboardContent and TypewriterText are preserved and hash checked. Larger 1280×720 synthetic captures and compact limits are documented in [dashboard experiment](docs/visual/island-dashboard-experiment.md). No production shell or services were introduced.

## Stage 20 — experimental calendar

The preview now loads a minimally adapted original CalendarWidget in both Island modes. The date and locale are explicit laboratory inputs; navigation, reset, Qt DayOfWeekRow and MonthGrid remain. Host dimensions derive from the loaded item. Static original/adapted raster and interaction tests pass under controlled conditions; this is not full renderer or runtime fidelity. No agenda service, network, real shell or PanelWindow was added. The preserved source, hashes, captures and limitations are in [calendar experiment](docs/visual/island-calendar-experiment.md).

## Stage 21 — experimental Control Center and Music

The Island preview now loads two partial source-derived visual panels using synthetic local state. Control Center includes tiles, three sliders, performance and animated Wi-Fi/Bluetooth pages; Music includes a synthetic rounded artwork/fallback, metadata, seek, controls and 28 bars. Loaded dimensions replace the prior placeholder; Single and Three-Pill use the existing routing. These are not full source copies or operational services, and original icons, image masking and secondary states remain unverified or absent. Original reference hashes, evidence and limitations are in [control and music experiment](docs/visual/island-control-music-experiment.md). The real desktop and Minflair remain unchanged; no full shell was implemented.

## Stage 22 — experimental Island transients

The center composition now exposes local synthetic notifications and progress/discrete OSD, with source-derived dimensions and priority, timers, hover, replacement and dismissal. The no-media music display shows zero time and progress without discarding synthetic track data. Exact original notification raster and motion are not established. The Control Center visual work is suspended. The stage 22 interpretation of a single hub with detail pages was superseded by the stage 23 clarification: independent Network, Bluetooth, Audio, Display and Agents panels are the confirmed direction; production architecture and final design remain pending. No Omarchy assets or services were copied. See [transient assessment](docs/visual/island-transient-experiment.md) before continuing. No notification daemon, real OSD, system service or production shell was created.

## Stage 23 — notification quality gate and independent panels

A rendered-text bounds check confirmed and corrected notification clipping in the experimental preview. The stage 22 hidden measurement could be stale or zero; the corrected body derives height from the actual displayed text at its allocated width, retaining original-derived padding and surface geometry. Full and 1× detail captures plus positive and intentionally undersized negative tests are documented in [visual quality gate](docs/visual/island-visual-quality-gate.md). The user clarified that Network, Bluetooth, Audio, Display and Agents are independent specialized panels with shared presentation infrastructure, not pages inside a single Control Center; no plugin framework or production host is approved by that direction. Control Center remains provisional and frozen. Visual refinement continues beyond stage 23; no shell or new system service was implemented.

## Stage 24 — complete Island source inventory

[Island component inventory and roadmap](docs/visual/island-complete-inventory.md) records all eleven registered source panel IDs and dynamic tray menus, observed request routes, focus, geometry, operational risks, idle and transient states, synthetic laboratory coverage, and proposed priorities. Notification Center and recording indicator are absent despite existing popup/OSD fixtures. Launcher and clipboard remain unimplemented and require separate keyboard/privacy-sensitive fixtures. Control Center remains frozen; independent specialized panels remain the confirmed future direction. Stage 24 is documentation-only; the proposed roadmap and visual v1 gate do not approve production architecture, operational services or automatic continuation. Tests were rerun as recorded in the inventory.

## Stage 25 — synthetic notification history

The standalone Island preview now loads an experimental source-derived notification history in either mode, with locally controlled synthetic grouping, mute, clearing, list and empty states. Unknown panel IDs are rejected. Original reference files and hashes, captures, validation and important fidelity limitations are recorded in [notification center experiment](docs/visual/island-notification-center-experiment.md). This is not a notification service; full raster, motion and interaction coverage remains pending. Control Center stays frozen; no live desktop or operational service was changed.

## Stage 26 — synthetic keyboard-focused launcher

The preview now includes a source-derived, synthetic Launcher with keyboard search, actions, isolated Qt window focus and inert activation intents in both Island modes. F2 toggles it; Escape closes the panel. Calculator and search modes are deliberately limited fixtures, not operational integrations. Original source hashes, test/capture evidence and fidelity gaps are in [launcher experiment](docs/visual/island-launcher-experiment.md). Layer-shell focus, full source-equivalent animation and production architecture remain pending. No real applications, clipboard, system services or desktop configuration were accessed.

## Stage 27 — synthetic Clipboard preview

The Island preview includes a partial source-derived Clipboard with fictitious text and geometric image entries, filtering, selection, inert copy intents, removal and Clear All. F3 toggles it; the explicitly shared focus contract also preserves F2 Launcher behavior in tested scenarios. The preview never reads or modifies the real clipboard or history. Reference hashes, tested behavior, captures and fidelity limits are in the [Clipboard experiment](docs/visual/island-clipboard-experiment.md). Real services, layer-shell focus and full original raster/motion remain pending; Control Center stays frozen.

## Stage 28 — inert Power and Screenshot menus

The preview now includes shared source-derived horizontal action menus for Power and Screenshot, with synthetic confirmations and simulated recording state. F4/F5 open them; zero padding and radius 12 are confined to these two panels. No executed component contains energy, session, screen-capture or recorder operations. Reference hashes, captures, tested behavior and fidelity limitations are in the [action menu experiment](docs/visual/island-action-menus-experiment.md). Control Center stays frozen; no production shell or system service was implemented.

## Stage 29 — synthetic System Usage

The Island preview includes a partial source-derived System Usage with Storage + Memory and CPU + conditional GPU, 24-segment radial indicators, device selectors and deterministic fictitious metrics. F6 toggles it; no hardware monitoring or real metrics were added. The Record Full icon now uses a separate video-camera drawing from Shutdown. Provenance, captures, tests and limitations are in the [System Usage experiment](docs/visual/island-system-usage-experiment.md). Control Center remains frozen; full raster/motion fidelity and production integration remain pending.

## Stage 30 — synthetic System Tray menus

The Island preview now uses local fictitious application menus, pinned identities and bounded center geometry, with nested mouse navigation and inert leaf actions. F7 or existing synthetic tray icons open them. The source does not establish a complete tray keyboard-focus contract, and this fixture does not claim one. Source hashes, captures, validation and fidelity limits are in the [tray menu experiment](docs/visual/island-tray-menu-experiment.md). No real tray, application action, production shell or service was integrated; Control Center remains frozen.

## Stage 31 — synthetic Wallpaper Selector

The standalone laboratory now includes a 1008 × 216 synthetic Wallpaper Selector in the Island center, opened with F8. Its image paths are restricted to eight project-created fixtures and applying a selection updates an in-memory ID only. The unchanged default 1040-unit capsule extends beyond compact viewports. Offscreen/software Qt cannot render the original MultiEffect mask in this environment, so a pre-masked synthetic-image fallback is used; graphics-backend equivalence and comprehensive temporal/alpha coverage remain pending. See [assessment](docs/visual/island-wallpaper-experiment.md), [quality gate](docs/visual/island-visual-quality-gate.md) and preview README. This finishes experimental representation of named panels, not Island Visual v1 or a production shell. Do not proceed automatically to stage 32.

Stage 31 verification: baseline had 47 differential Qt passes and one shadow-raster skip, plus 79 integrated passes. The final full suite had 12 Python tests, 47 differential passes and the same skip, 88 integrated Qt passes, zero failures, and the pre-existing WidgetLoader property-cache warning. The isolated capture run had nine passes and zero failures/skips. These results do not close the graphics-backend and coverage limitations documented in the assessment.

## Stage 32 — consolidated visual audit

The [Island Visual v1 audit](docs/visual/island-visual-v1-audit.md) and [capture inventory](docs/visual/island-capture-inventory.csv) consolidate all eleven experimental panels, idle states, tray menus and transients. Visual v1 is **not ready**: compact host/layout accessibility V23-02 is P1, while effects/backend fidelity, asset provenance, temporal comparison and several interaction gaps remain open. A new isolated probe measures Calendar and Wallpaper at five viewport widths and shows the 1040-wide wallpaper capsule extending 360 units beyond each side at width 320. No responsive policy was implemented. Fictitious services remain intentional; the provisional Control Center stays frozen and separate Network/Bluetooth/Audio/Display/Agents panels remain a future direction.

Baseline at `88412f54d252d615029fd49f10a07681892bba4b`: clean `main` matched `origin/main`, fixed Minflair revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`; 12 Python tests passed, 47 differential Qt passes, one pre-existing software-shadow skip, 88 integrated Qt passes, no failures and the known WidgetLoader property-cache warning. Twelve capture pipelines ran in a disposable repository-layout copy; repeated runs revealed intermittent byte and ImageMagick AE differences in some captures, cause unknown. Stage-32 instrumental geometry fixture passed three Qt checks. No operational panel or desktop was run. Proposed next step: decide compact geometry scope and address V23-02; do not start Prompt 33 automatically.

## Stage 33 — compact geometry, partial

[Compact geometry](docs/visual/island-compact-geometry.md) records the experimental policy and evidence. Calendar and Wallpaper fit the measured 320/640/1024/1280/1920 logical viewports in both Island modes; Wallpaper keeps 240×162 cards and selects one through four according to available width. Several center panels receive a bounded Loader viewport, with keyboard-scrollable action strips. Overlapping inactive pills are hidden, restoring after closure, and side-pillar edge clamping accounts for the existing translation. Original-size rendering remains at conventional widths. **V23-02 is PARTIALLY RESOLVED:** Dashboard, Music, System Usage, the frozen Control Center and wide transients still overflow in some compact cases, and complete child accessibility remains unverified. No production session, personal data, operational services, original references or historical captures were changed.

Stage-33 final verification: 12 Python tests passed; differential Qt 47 passed with the same one shadow skip; integrated Qt 101 passed, no failures/skips. The known WidgetLoader QWARN remains. Rapid Wallpaper test teardown also logged informational Loader/context-destroyed-during-incubation messages; tested Loader cleanup completed, but the messages remain documented. The compact capture fixture had seven passes; a separate scale-factor-2 compact run had 13 passes. V23-02 remains partially resolved and no Prompt 34 work was started.

## Stage 34 — further compact geometry, validation partial

The [compact geometry report](docs/visual/island-compact-geometry.md#stage-34--additional-compact-layouts) records responsive Dashboard, Music and System Usage, an external scrolling wrapper for the unchanged provisional Control Center, and bounded synthetic notification/OSD widths. Conventional dimensions were measured against stage 33; selected compact keyboard/mouse and capture evidence exists. **V23-02 remains PARTIALLY RESOLVED / P1** because exhaustive internal control, popup, nested tray/history and animation-interruption coverage has not been demonstrated across all panels. No production services, actual desktop or original Minflair source were modified. Do not start Prompt 35 automatically.

Stage-34 final verification: 12 Python tests passed; differential Qt 47 passed with the same single shadow skip, integrated Qt 113 passed with no failures/skips. The known WidgetLoader property-cache warning and informational Wallpaper teardown/incubation messages remain. Stage-34 capture suite: 15 passes; separate scale-factor-2 compact fixture: 12 passes. V23-02 stays partially resolved because the complete scope and interruptions are not exhaustively demonstrated.

## Stage 35 — compact accessibility validation

The [stage-35 acceptance matrix](docs/visual/island-compact-geometry.md#stage-35--risk-based-compact-accessibility-validation) marks **V23-02 RESOLVED within the declared risk-based experimental Qt Quick scope**. It covers all five viewport bounds in both modes, selected actual mouse and keyboard interactions, scroll, System Usage popups and sampled transition interruptions. The earlier stage-32–34 statuses are historical. No production QML, original Minflair source, real services or personal desktop were changed. Full Tray keyboard navigation (V32-03), provisional Control Center keyboard contract, effects, compositor/layer-shell and other Visual v1 gates remain independent. Do not start Prompt 36 automatically.

Baseline at `c2bba54761c0433dc4308a0239698301552bb6a2`: 12 Python tests passed; differential Qt 47 passed with one known shadow skip; integrated Qt 113 passed. The WidgetLoader property-cache warning remains. Wallpaper incubation QINFO was reproduced on rapid close/replacement in the geometry matrix, with successful subsequent panel switching and cleanup; the cause is not established.

Stage-35 final verification: 13 Python tests passed; differential Qt 47 passed with one known shadow skip; existing integrated Qt 113 passed; the new isolated compact Qt fixture had 16 passes; no failures. The separate stage-35 capture fixture had five passes. The warning and incubation observations above remain; no claim of exhaustive coverage is made. Recommended next stage: address independent visual-fidelity/asset or effect evidence according to the consolidated audit, without starting it automatically.

## Stage 36 — capture reproducibility investigation

The [capture reproducibility report](docs/visual/island-capture-reproducibility.md) records controlled same-process and between-process experiments, exact decoded RGBA comparisons, metadata/pixel negative controls and fixture-only stabilization. The Loader fade and Wallpaper insertion-cursor timing were observed as distinct fixture-state causes. Five strict-opacity runs left same-process sampled pairs equal but retained between-process pixel differences in Music, Tray, Wallpaper and Calendar; the remaining cause is unknown. **V32-02 remains PARTIALLY RESOLVED / P2.** The functional desktop, original Minflair, Control Center implementation, historical references and preview runtime QML remain unchanged. No Prompt 37 work was started.

Stage-36 baseline: 13 Python passes; 47 differential Qt passes with the same one shadow skip; 113 integrated and 16 compact Qt passes. Final verification: 14 Python passes, the same 47/1 differential, 113 integrated and 16 compact Qt results, no failures. The known WidgetLoader warning and Wallpaper incubation messages remain. Five final strict-opacity repetitions per prioritized group completed; their pixel comparison results and the unclosed cross-process divergence are in the report.

## Stage 37 — cross-process render-state investigation

The [capture reproducibility report](docs/visual/island-capture-reproducibility.md#stage-37--visual-state-snapshots-and-render-synchronization) records selected mapped QML ancestor snapshots, exact state comparison, full-scene region crops, isolated primitive controls and Qt 6.12 source findings. Recorded state matched across several pairs whose pixels differed; a requested frame and window-level polish did not eliminate priority Music/Wallpaper differences. The cause is still unknown, so **V32-02 remains PARTIALLY RESOLVED / P2**. No production QML, original Minflair files, historical PNGs, real desktop services or Control Center implementation were changed. Do not start Prompt 38 automatically.

Stage-37 final verification: 15 Python passes, 47 differential Qt passes with one known shadow skip, 113 integrated Qt passes and 16 compact Qt passes, no failures. The existing WidgetLoader warning and Wallpaper incubation messages remain. Selected priority and primitive experiments were run separately; the requested-frame test did not resolve cross-process differences.

## Stage 38 — bounded composition investigation and evidence policy

The [capture reproducibility report](docs/visual/island-capture-reproducibility.md#stage-38--bounded-software-composition-investigation) records exact per-channel/pixel histograms, two priority scenes, four reduced compositions and a disposable flat-gradient intervention. Selected differing values were verified in the Qt-exposed image before PNG save; the actual in-memory QImage format and root cause remain unknown. The gradient intervention did not eliminate differences. **V32-02 remains PARTIALLY RESOLVED / P2**; the report defines deterministic, visually comparable/non-deterministic and insufficient-evidence categories. Other visual refinements can proceed under that policy without claiming exact golden equivalence. Functional QML, Control Center, original Minflair, historical PNGs and the real desktop remain unchanged. Do not start Prompt 39 automatically.

Stage-38 verification: 16 Python tests passed, 47 differential Qt tests passed with the same single shadow skip, 113 integrated and 16 compact Qt tests passed; no failures. The known WidgetLoader warning and Wallpaper incubation messages remain. Five-process isolated composition and priority-scene experiments are separate from these suite counts.

## Stage 39 — selective icon fidelity

The [icon-fidelity inventory](docs/visual/island-icon-fidelity.md) covers ten prioritized elements and records unresolved per-asset provenance. A single project-drawn 16×16 magnifier replaces a font-dependent glyph in the synthetic Launcher, Clipboard and Wallpaper fields. No external SVG or font was imported. **V23-03 is PARTIALLY RESOLVED / P2**; Music, idle media, action menus, notification, tray and System Usage retain partial or deliberately synthetic representations. V32-02 and other Visual v1 gates remain independent. Control Center and real desktop services remain untouched. Do not start Prompt 40 automatically.

Stage-39 final verification: 16 Python passes; 47 differential Qt passes and one known shadow skip; 117 integrated and 16 compact Qt passes, no failures. The known WidgetLoader property-cache warning and Wallpaper incubation messages remain. The separate search-icon fixture passed four checks at each of scale factors 1 and 2; isolated Launcher, Clipboard and Wallpaper capture fixtures had 10, 9 and 9 passes. Before/after crops and unresolved asset provenance are documented in the icon inventory.

## Stage 40 — Music transport icon subset

The [Music transport assessment](docs/visual/island-icon-fidelity.md#stage-40--music-transport-controls) records source contracts and individual asset comparisons. Play/Pause and Previous/Next now use project-drawn 16/14-unit Canvas symbols, retaining the synthetic intents, 32/28-unit controls and compact layouts; Shuffle/Loop remain glyphs and the loop model remains two-state. No third-party SVG or real playback service was added, and artwork and the frozen Control Center were not changed. These Music icon groups are locally PARTIAL, Shuffle/Loop are DEFERRED, provenance is PARTIAL, and global **V23-03 remains PARTIALLY RESOLVED / P2**. V23-04 and V32-02 remain independent. Do not start Prompt 41 automatically.

Stage-40 final verification: 16 Python passes, 47 differential Qt passes with one known shadow skip, 121 integrated Qt passes and 16 compact Qt passes, no failures. WidgetLoader's existing property-cache warning and Wallpaper incubation QINFO remain. The focused Music fixture had four passes each at 1× and 2×; the separate dedicated capture fixture had six passes and both original/modified `capture-panels.sh` fixtures had 15 passes. See the assessment for the diagnosed test-coordinate mistake at 2× and source-provenance limitations.

## Stage 41 — Music transport completion and capture safety

At base `d71eebadd5c2b2498315265b6ee949f68477e36b`, the baseline passed 16 Python tests, 47 differential Qt checks (one known software-shadow skip), 121 integrated and 16 compact checks, with the known WidgetLoader property-cache warning. Shuffle and loop now use independent 12×12 Canvas drawings; each transport delegate has a single icon object, retaining current click areas, boolean states and synthetic intents. No external SVG, artwork, visualizer, compact layout or frozen Control Center was modified. Upstream repeat-once and disabled tint remain intentionally unimplemented or unverified. See [Stage 41 assessment](docs/visual/island-icon-fidelity.md#stage-41--shuffle-loop-and-capture-safety).

The capture script requires an explicit, new output directory, rejects historical references and resolved aliases before rendering, and uses exclusive file creation. Five new Stage 41 crops are category B evidence; historical Stage 40 SHA-256 values were unchanged. The final full suite passed 17 Python, 47 differential Qt (one known shadow skip), 121 integrated and 16 compact checks with zero failures; the WidgetLoader warning and Wallpaper context-incubation informational messages remain known. Targeted Music Qt tests passed 4 checks at both scales 1 and 2; the capture fixture passed 11 checks and its output safety test passed. No compositor or real service validation is implied. **V23-03 remains PARTIALLY RESOLVED / P2**; V23-04 and V32-02 remain independent. Do not start Prompt 42 automatically.

## Stage 42 — idle icon fidelity

At clean base `1205d958f13aa4e1d4866216dd211a7af7581b9e`, the baseline passed 17 Python, 47 differential Qt checks (one known software-shadow skip), 121 integrated and 16 compact checks. The laboratory now draws independent 16×16 settings and media icons in `SyntheticMedia.qml`; existing 20-unit art area, synthetic circle, visualizer, tray, routing, animation and compact geometry remain. No third-party asset or real service was added. Pinned upstream `tune.svg` and `music.svg` provenance remains unknown after comparison with distinct official Tabler outline candidates. [Stage 42 assessment](docs/visual/island-icon-fidelity.md#stage-42--idle-controls-and-synthetic-media) records source findings, preserved differences and category-B before/after evidence produced in disposable exports.

Final `python -m unittest discover -s tests -v` passed 17 Python, 47 differential Qt (one known shadow skip), 127 integrated and 16 compact checks, zero failures; the existing WidgetLoader property-cache warning and Wallpaper incubation QINFO remain. The focused idle fixture passed six checks in each of 1× and 2×, including setup/cleanup; capture fixtures passed 26 checks in each disposable before/after export. The tests cover two widths, mode/media/tray combinations, real clicks, state changes, Single and selected animation transitions; they do not establish Wayland, GPU, exact original-SVG equivalence or real services. Existing references and pinned Minflair remain intact. **V23-03 remains PARTIALLY RESOLVED / P2**; V23-04 and V32-02 remain independent. Do not start Prompt 43 automatically.
