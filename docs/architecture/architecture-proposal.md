# MyArchLinux architecture proposal and roadmap

> **Prompt 08 update:** the user has approved selective visual-code reuse and GPLv3 for the future shell. The original alternatives below remain historical proposals, not final architecture; see the [decision](../decisions/0001-visual-reuse-gplv3.md) and [experiment](../visual/visual-extraction-experiment.md).

**Status: PROPOSED — awaiting user review.** This document does not authorize implementation, removal or direct reuse. Existing user-confirmed decisions: Arch Linux development, Hyprland compositor, Minflair visual reference, future Frameshell study, Convex and Island styles, and controlled project configuration. Quickshell remains under evaluation. Functional requirements and classification are in [functional scope](functional-scope-proposal.md). Evidence is the local Minflair revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, [core lifecycle audit](../audits/2026-11-15-core-bar-lifecycle.md), prior audits and versioned documentation linked below. All interfaces and invariants below are **proposals**, not claimed Quickshell APIs or confirmed user decisions.

## Recommendation: own a small composition, evaluate Quickshell first

Use Quickshell + QML as the **preferred candidate for a time-bounded first runtime evaluation** on Arch/Hyprland, and favor a new project-owned composition informed by observed contracts (alternative B). This is not approval to implement, a final technology choice, a fork, or permission to reuse Minflair code/assets. Quickshell 0.3.2 is installed locally and provides documented PanelWindow, output binding, layer-shell integration and Hyprland interfaces; QML supports bindings and components. The candidate materially reduces the initial work needed to evaluate bar surfaces. Its process/memory cost, lifecycle stability and maintenance suitability for our workload remain unmeasured; do not promise a performance improvement. Minflair's two host paths illustrate real focus/geometry challenges, not a reason to reproduce its layout.

Alternative A (incremental adaptation of original structure) could give quicker comparison of observed behavior but retains inherited coupling and requires careful GPL/provenance compliance. Alternative B (own composition guided by contracts) costs more upfront validation but keeps responsibilities and dependencies intentional; it must independently establish visual fidelity and license boundaries. Alternative C (hybrid reuse of specific audited components) may be justified later when provenance, licensing, isolation costs and benefit are understood; copying even a small component is not yet approved. A native Qt/Wayland or other toolkit could offer control, but entails rebuilding surface, lifecycle and integration plumbing with no demonstrated benefit yet. Reconsider if a measured Quickshell failure, maintenance constraint, licensing conflict or missing required behavior outweighs those costs. None is approved.

| Criterion | A: adapt upstream | B: own guided composition | C: selective hybrid |
|---|---|---|---|
| Initial effort | Lower to run; isolation work uncertain | Higher; validate each contract | Variable; review and adapters required |
| Coupling and maintenance | Inherits upstream assumptions and updates | Explicit project boundaries; own maintenance | Mixed; track source versions and boundaries |
| Dependencies | Upstream integrations need individual review | Add only chosen integrations | Selective but transitive dependencies still matter |
| Testing and reversal | Existing behavior available; host isolation hard | Small independent increments, but tests must cover actual surfaces | Both test sets and compatibility paths needed |
| Licenses / visuals | GPL and asset obligations require review | Independently authored assets still require rights and visual review | Per-component provenance and compatible distribution essential |
| Performance | Unknown without comparable measurement | Unknown | Unknown |

## Minimal composition and ownership

The conceptual responsibilities below are a design aid, not a required directory tree or independent processes. Initially they can be a small number of QML modules in one runtime. No universal plugin manager, event bus, central process broker or service framework is justified by current evidence.

```mermaid
flowchart LR
  C[Configuration: chosen style] --> R[Runtime and output host]
  H[Hyprland observation when needed] --> R
  R --> V[Convex or Island presentation]
  U[Widget coordination when needed] --> V
  V --> U
  T[Theme tokens and vetted resources] --> V
  I[Optional integrations] --> V
```

Arrows denote proposed data/control relationships, not fixed implementation dependencies. Runtime owns creation/disposal of per-output host instances, surface registration and cleanup. A host owns its own visual objects, focus, input regions, geometries and animations; it reports completion to the widget coordinator. Configuration owns validated persisted choice and error reporting, not the host. A minimal interaction coordinator owns which widget is logically open and desired, only once interactive widgets are approved; presentation does not own global policy. The compositor integration owns subscription, reconnection and translation into bounded data/events, only for features needing them. An optional integration owns any subprocess and its termination; do not create one per monitor without evidence it must be local.

| Proposed contract | Producer → consumer | Data / events and lifecycle | Failure and evidence |
|---|---|---|---|
| `StyleConfig` | configuration → runtime/host | chosen style and readiness; change request and persisted-result status; load once and update | unreadable/invalid config uses explicit safe fallback and reports failure; Minflair asynchronous `SettingsService.qml:34-40,191-225,303-312,437-480` |
| `OutputHost` | runtime/output observer → host | output identity, scale, logical size, reservations, focus/layer and input region; create/update/dispose | reject stale output; hotplug cleanup and fallback policy pending; [PanelWindow v0.3.2](https://quickshell.org/docs/v0.3.2/types/Quickshell/PanelWindow/) and [QsWindow v0.3.2](https://quickshell.org/docs/v0.3.2/types/Quickshell/QsWindow/) |
| `WidgetRequest` | presentation or IPC → coordinator → selected host | open/close/toggle ID, desired logical state, completion; owner lifetime scoped to runtime or output policy | missing/late completion must not close a newer opening; see [critical validation](critical-contracts-validation.md) |
| `TransitionCompletion` | host → coordinator | explicit completion or cancellation tagged to a particular transition; geometry state independent of animation duration | zero duration, interruption and disposal must terminate or cancel in controlled manner; interface shape not decided |
| `CompositorSnapshot` | compositor adapter → host/view | currently needed workspace/fullscreen/output fields and change notifications; actions only when approved | stale/disconnected state exposed, no invisible infinite retry assumption; [Hyprland IPC](https://wiki.hypr.land/ipc/) current docs, pinned local 0.57.2 must be checked when implementing |
| `VisualInputs` | host/coordinator → style | geometry, read-only data, tokens and actions; style-specific renderer exposes interaction requests | missing optional providers degrade only chosen feature; avoid assuming QML objects are framework-neutral |

**Ownership proposal, not approval:** global configuration and shared compositor snapshots may be shared; per-output surface geometry, focus, input masks, and transition progress should belong to each host. Widget logical scope—global, per output, or one active output—depends on an explicit multi-monitor/widget policy. Do not commit to singleton global notification or widget state before that decision. The runtime should dispose hosts on output removal if multi-output/hotplug is adopted, invalidate outstanding transitions, release focus and unsubscribe; exact migration or closure of open widgets is a user policy decision.

Style change needs an explicit policy: close all interactive widgets before switching, transfer compatible logical state, or retain/reopen only selected widgets. State handoff, animation cancellation, new host readiness and final focus must be ordered and failure-visible; do not infer the original shell's handler order from an AppState-only fixture. Repeated requests and completion from previous generations must be explicitly specified/tested before implementation; no implementation algorithm is mandated now.

## Critical contracts and monitor policy

See [critical contracts and validation](critical-contracts-validation.md) for evidence and test boundaries. A proposed invariant is that completion for an old closing transition cannot silently destroy a later logical opening; another is that an output's host and input/focus ownership end when that host is disposed. These are **desired project properties**, not claims about Minflair or Qt. Settings fallback and error status, event disconnection and resource teardown likewise need tests before implementation acceptance.

[Quickshell 0.3.2 Variants](https://quickshell.org/docs/v0.3.2/types/Quickshell/Variants/) documents a model/delegate mechanism and a known issue if its model changes during instantiation. Its [0.3.2 introduction](https://quickshell.org/docs/v0.3.2/guide/introduction/) shows one window per entry in `Quickshell.screens`, and notes a default single panel on the focused monitor in its example. This is documentation, not validation of the installed Minflair. Alternatives: one host per connected monitor (most explicit output-local focus/cleanup), one selected monitor (simpler, needs selection and removal fallback), or primary-only (requires a defined reliable primary concept). All need output identity and removal handling; multiple hosts make per-output widget semantics and avoiding duplicate providers important. No policy is selected. Current local observation included one monitor only; no hotplug test.

## Visual reuse assessment

| Element | Function / dependency / first increment | Reuse status |
|---|---|---|
| ConvexShape | Shape path consumes host geometry, Theme and shadow/game/power services; candidate for Convex visual reference | GPL code and transitive contracts require review; independently authored implementation is an option, not approval. |
| IslandBackground / pills | Pill shape, content dimensions, animation and state; Island candidate | presentation intertwined with global state/services; direct reuse unapproved. |
| Constants | Shared geometry and duration; duration depends on compositor and power | derive independently reviewed tokens; don't assume constants alone define whole design. |
| Theme | Palette + persistence + generation/processes; visual color reference | generated/static palette provenance and license unresolved; separate functional responsibilities conceptually. |
| SvgIcon / SVG | Asset resolution, Qt effects and Settings font scaling; only approved icons needed | individual provenance and rights required. README at pinned revision credits Tabler, Material Symbols and Simple Icons; SVGs also contain Lucide markers; no blanket per-file conclusion. |
| Fonts | Settings defaults Geist and JetbrainsMono NF | installed distribution, version, font license and embedding rights unverified; alternatives and exact fidelity pending. |

No visual asset or upstream implementation has been copied to the project. Upstream README declares GPL v3 and CLI manifest says GPL-3.0-only; do not assume every third-party resource shares those terms. Architectural inspiration is not a license assessment; obtain asset-specific provenance and review before redistribution or direct reuse.

## Incremental roadmap — proposed, do not execute yet

Each increment remains reversible by reverting project changes or disabling the experimental isolated session; no change is made to the functional laptop session. Acceptance includes automated checks where appropriate and documented manual evidence in a disposable compositor/session.

| Step | Objective / prerequisite | Acceptance, test and reversal | Deferred / risk / approval |
|---|---|---|---|
| 0. Approve scope and design | Agree technology experiment, initial content, output policy and switch behavior | Written user decisions; no shell edits; revise proposal if rejected | no runtime; changing choices later affects tests/contracts |
| 1. Isolated runtime | Minimal project-owned launch and diagnostics; step 0 | launch/exit in disposable session, no persistent services or live socket conflicts; unit/smoke tests; remove experimental files/revert commit | no functional desktop or integrations; dependency/version availability |
| 2. One experimental surface | Output identity, layer/geometry/reservation and cleanup; step 1 | correct geometry/focus at one output; forced exit leaves no host; test in disposable compositor; revert | no v1 completeness or multi-monitor claim; API/layer differences |
| 3. Interaction contract | Selected basic content and bounded widget state if approved; step 2 | selected open/close, cancellation, stale completion and zero-duration tests; cleanup on failure; revert | no unrelated services; policy required |
| 4. Convex presentation | Theme inputs and geometry with independently cleared assets; steps 2–3 | visual comparison plus input/reservation/focus tests; revert style module | no reuse without rights; fidelity subjective |
| 5. Island presentation | Shared behavioral contracts where proven; step 4 only if useful | pill geometry, open/close interruption and animation-disabled acceptance; same host isolation; revert | no generalized style framework assumed |
| 6. Style change and persistence | User-approved switch policy, styles 4–5 | both directions with widgets open, repeated switch, restart/failure, zero-duration tests; restore previous config or revert | no claim of tested multi-monitor unless fixture exists |
| 7. Optional integrations | One user-selected capability at a time | absent-provider degradation, lifecycle/no duplicate resident work, privacy/permissions tests; disable/remove feature | no automatic approval of notification, MPRIS, network, battery or other modules |

## Decision register and review questions

| Decision | Status | Options / recommendation and impact |
|---|---|---|
| Hyprland, Arch development, Minflair visual reference, Convex and Island | ACCEPTED by user instruction | Existing decisions only; not adoption of upstream architecture. |
| Quickshell + QML evaluation | PROPOSED | Favor bounded experiment; alternatives native implementation or postpone. Requires user approval before shell work. |
| Own contract-guided composition (B) | PROPOSED | A/B/C compared above; direct source/asset reuse remains separate decision. |
| Initial content and widget scope | PROPOSED for decision | Minimal clock/workspace examples vs static preview vs richer bar. Changes required integrations and usefulness; delaying permits only isolated surface experiment, not a v1 definition. |
| Style change behavior | PROPOSED for decision | Close all, preserve compatible widgets, or defer/reopen. Recommend close cleanly for first increment; impacts coordinator and acceptance tests; delay blocks switch implementation. |
| Output policy | PROPOSED for decision | Per-output, selected output, primary-only. Recommend choose after user workflow review; changes state ownership and hotplug tests. Delay allows single-output experiment but not durable multi-output contracts. |
| Notifications / media | PROPOSED for later decision | existing external service, integrated adapter, or omit. Defer until first content is agreed; delays those features rather than core surface test. |
| Visual reuse | PROPOSED for later decision | independently authored references vs vetted direct reuse; defer direct reuse until per-asset provenance and license review. |

## Risks carried forward

Sudoers battery rule may grant privilege to a user-writable script, but effective laptop rule was inaccessible and remains unconfirmed; no sudo. Minflair `update --pull --dry-run` modified an isolated checkout; XDG preference readers diverge; backup copy is not full rollback; MPRIS kill branch reachability is unknown; asset provenance is incomplete. These are not authorizations to change the installed system. Further critical uncertainty: real host handoff/zero-duration behavior and multi-monitor focus/hotplug remain unvalidated. No Prompt 07 work or shell implementation is implied by this proposal.
