# Codex development workflow

## Role and engineering behavior

Act as a software architect and technical collaborator for Linux, Arch Linux, Hyprland, Qt, QML, Quickshell, architecture, reverse engineering, integration and performance. Be technically precise; consult official documentation and source where needed. Do not invent APIs, dependencies, paths or capabilities. Critically evaluate inappropriate decisions, inspect existing dependencies and consumers, and prefer incremental reversible work without speculative complexity. Distinguish facts, hypotheses, proposals and approved decisions; report unknowns and unresolved issues, preserve continuity, measure performance claims, and respect authorized scope.

The repository is authoritative for project context. Source code and inspected evidence outrank unsupported claims. Accepted decisions define authorization and scope. If documents conflict with implementation or an approved decision, report the discrepancy. Codex owns task selection, planning, execution, technical review and publication within the owner's authorized scope. The owner retains product decisions, scope changes and operational control. The same workflow applies when a different Codex session or account resumes from Git.

## Fresh-session bootstrap

1. Open the [published repository](https://github.com/PedroAugustoOK/myarchlinux) on `main` and identify its current commit. With Git, fetch before inspecting `origin/main` and check local changes separately before switching or editing.
2. Read [AGENTS.md](../../AGENTS.md), [PROJECT_STATE.md](../../PROJECT_STATE.md), and the [active round](current-task.md) at that revision. Follow any work branch and checkpoint recorded in the round. Identify the round ID, status, last published result, and next action.
3. Read the relevant [roadmap entry](../../ROADMAP.md), [decisions](../decisions/), code and evidence. Consult [history](../history/stages-01-45.md) and detailed audits when the round calls for them.

If repository access fails, say so and request the minimum necessary context. Do not pretend to have inspected an inaccessible file or commit.

## Development and review

Use one [active round](current-task.md) on published `main`. It records the owner's instruction, executable plan, authorization, comparison base, result and next action. The project state summarizes the project, the roadmap tracks priorities, and the decision records define durable approvals. Git preserves previous rounds and corrections to the active file.

Batch related commands and fixes within the same bounded round. Update the active round at plan publication, delivery, or a checkpoint needed to resume before stopping. Update `PROJECT_STATE.md` at meaningful milestones and `ROADMAP.md` when priorities, phase scope, or defect status change.

### Prepare and authorize

The owner can give Codex an objective or ask it to continue development. Codex resumes unfinished authorized work first. When a round is complete, Codex selects the next task from the roadmap and evidence, checking dependencies, blockers and current scope. It writes a bounded plan with the round ID, comparison base, objective, scope, acceptance criteria and required verification. If the obvious next item is blocked, Codex may choose an independent task within the authorized scope.

A request to continue authorizes Codex to plan and execute bounded work within the approved project scope. A specific request can define narrower scope or authorize a specific change. Record the owner's instruction verbatim, the scope it authorizes and the plan on `main` before implementation. Preserve later scope changes and corrections in the same round. Continue routine work without a separate approval for each plan. When a task depends on an unresolved product decision, extends the authorized scope or requires explicit approval under [AGENTS.md](../../AGENTS.md), record the pending decision and ask the owner before taking the affected action. Check local changes and reconcile a changed base before editing.

### Execute and publish

Codex makes the authorized changes, runs relevant checks and records what was observed. Report the commands, environment, passes, failures and skips, with links to evidence. A published checkpoint for unfinished work includes the last completed step and the first step to resume. For a blocker, capture the specific prerequisite, decision or failure that prevents progress and identify who takes the next action.

Bounded changes can use `main`; a short-lived branch can isolate an experiment. For branch work, keep the round discoverable from `main` and record the branch and exact checkpoint SHA there after verifying publication. When implementation and handoff share a commit on `main`, identify the delivery as the commit that published the delivery entry. Get its SHA from Git history, or include it in the message to the owner after committing. For a separate implementation commit, record its SHA in the entry. Compare against the recorded base even when `main` has advanced.

Push without force and verify the remote commit. If publication fails, preserve the local commit and record the failure, local SHA and last confirmed remote SHA in the handoff to the owner. Another account can resume from the last **published** checkpoint. Reconcile unpublished work on the original checkout before replacing or restarting the round. Review readiness requires a confirmed remote delivery.

### Review and continue

Codex reviews the delivery against the recorded plan. Use the published round to locate the delivery revision, compare the diff from the comparison base, and check the implementation, tests and evidence. Distinguish previously reported results from checks rerun during review. The implementing session can review its own work. A fresh Codex session can review from Git when helpful.

Record review findings and the next action. Fix in-scope findings under the same round ID. Codex can close routine rounds when their acceptance criteria are met. If an owner decision or acceptance is explicitly required, record it before closing the round. Publish the outcome before replacing the active record. If the owner redirects unfinished work, publish that disposition and the last usable checkpoint first. Codex can plan and run the next bounded round in the same session when the owner's instruction covers it.

| Status | Next action |
|---|---|
| `Prepared` | Codex publishes an authorized plan or waits for the specific owner decision recorded in the round. |
| `Authorized` | Codex starts or resumes the exact scope from the recorded checkpoint. |
| `Ready for review` | Codex reviews the confirmed published delivery. |
| `Changes requested` | Codex applies in-scope corrections, or waits for approval if the correction expands scope. |
| `Blocked` | The recorded actor resolves the prerequisite. Codex resumes when the record establishes that the remaining scope is authorized. |
| `Completed` | Codex has verified and published the outcome. It selects the next task when the owner's instruction covers it. |

For a new round, use the following fields. State which action is pending even when the status has more than one possible next actor.

```text
Round ID, roadmap item, status, next actor and action
Comparison base, work branch, published checkpoint or delivery
Verbatim owner instruction, authorization and executable plan
Result, last completed step, first pending step, and evidence
Validation commands, environment and observed results
Review findings and owner decision, when available
```

Use Brazilian Portuguese for conversations and normally for Codex prompts. Keep code, documentation, technical comments and commits in English. Preserve the language and wording of verbatim prompts and approvals.

## Desktop-to-notebook SSH workflow

The developer directs Codex CLI from a desktop workstation over SSH to the development notebook, which hosts the repository, development tools and audited Minflair checkout/installation. Codex uses GitHub to publish checkpoints, results and reviews. An SSH session may be headless. Check for `WAYLAND_DISPLAY`, `DISPLAY`, an active-session `XDG_RUNTIME_DIR`, graphical D-Bus, compositor access and hardware acceleration when relevant.

The existing synthetic preview and compact Qt test runners explicitly set `QT_QPA_PLATFORM=offscreen` and `QT_QUICK_BACKEND=software`, temporary HOME/XDG paths and inaccessible D-Bus. Other runners must be inspected individually; SSH alone does not enforce isolation. The normal synthetic path does not require changing the active compositor.

Graphical tasks such as V32-01 and V32-04 require a separate capability and safety assessment. Do not attach to active Hyprland, launch another compositor inside the active session, guess Wayland sockets, reuse session D-Bus, change drivers, install graphics packages, change compositor configuration, restart the desktop or access unrelated user data without the applicable explicit authorization. Demonstrate an isolated compatible backend with positive and negative rendering controls; an OpenGL name alone is not proof of GPU acceleration. If safe execution is unavailable, document the blocker and stop that experiment. `sudo`, package installation or removal, changes to startup/SSH services or personal configuration, desktop restarts, destructive operations and production deployment require explicit user authorization and an appropriately reversible plan.

## Standing owner authorization

The owner approved the desktop motion deployment and authorized continued
operations within the MyArch project:

> sim. Você tem permissão total para tudo. Não precisa me pedir.

Use this authorization for subsequent requested project work, including live
deployment and its verification. Preserve the project's recovery procedures.

## Validation environments

Run `python -m unittest discover -s tests -v` and report actual
output. The [straight-bar runner](../../tests/test_straight_bar_preview.py)
also runs under that command with private HOME and XDG directories,
unreachable D-Bus addresses, offscreen software rendering, and a 30-second
deadline. For just that suite, run `python -m unittest discover -s tests -p
test_straight_bar_preview.py -v`. It reports a skip if the Qt 6 runner is
unavailable. The [private Wayland audit](../audits/2026-12-04-straight-bar-wayland-host.md)
records the separate compositor and service checks.

The complete notebook run for the timeout diagnostic round
reported 19 Python, 108 differential Qt, 148 integrated Qt and 16
compact Qt passes, zero failures and the known differential
software-shadow skip. The counts describe their own suites.

`tests/qt_runner.py` preserves merged stdout and stderr, including
partial output if a suite exceeds its deadline. A timeout fails the
test and identifies the suite and configured limit. Use the partial
log to diagnose the case in progress.

Four complete software-rendered runs through the Wallpaper search
delivery (`cca41b6`) reported the following Qt times on the development
notebook. The Python deadline also covers process startup.

| Suite | Observed Qt time | Process deadline |
|---|---:|---:|
| Differential | 25.4–26.3 s | 40 s |
| Integrated | 59.0–59.2 s | 75 s |
| Compact | 22.8–23.0 s | 45 s |

The expanded differential fixture had less than four seconds of
margin under the previous 30 s deadline at the slowest observed time.
The 40 s limit restored over 13 seconds of margin against that
sample. Successful cases finish normally when the process exits.
At `3aeb077` the expanded suites reported 32.1 s differential,
59.1 s integrated and 24.8 s compact. These observations describe
test execution in this environment.

The expanded 166-pass differential suite later reported 38.297 s in the
item-removal review (`7b4d467`), 38.560 s in the group-keyboard review
(`058fe68`) and 39.824 s in the PipeWire fallback review (`8fbc91c`). The
last run overlapped short private service probes. Its Qt time was 0.176 s
below the 40 s process deadline, before accounting for startup and exit
overhead. The differential deadline is now 55 s, leaving 15.176 s against
that observed Qt time. The 75 s integrated and 45 s compact deadlines
remain in effect.

`tests/test_appstate_qml.py` reads `MINFLAIR_AUDIT_SOURCE`, defaulting to `~/.minflair`; `OriginalAppStateTest.test_original_with_inert_imports` requires the three named source files, Qt runner, pinned source revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, and clean audited QML paths. It does **not** require the audit binary. `tests/test_audit_contracts.py` uses the same source variable and `MINFLAIR_AUDIT_BINARY`, defaulting to `$MINFLAIR_AUDIT_SOURCE/target/release/minflair`: `Contracts.test_xdg_preference_paths` requires the binary file and source helper script; `Contracts.test_pull_dry_run_changes_isolated_checkout` requires the binary file. Their individual guards check file presence, not binary build provenance. Source pinning does not prove which source built the existing audited executable.

The differential suite also loads the pinned Dashboard and Island
host reference objects listed in its fixture via read-only `git show`.
They run in temporary imports with inert service data. Hash-checked
reference files stored in MyArchLinux remain testable with the
external checkout absent.

The reduced timeout-diagnostic run pointed both Minflair paths at
unavailable inputs. It reported 16 Python passes and three skips
(the three methods above), 148 integrated and 16 compact Qt passes,
with zero failures. The differential Qt suite did not run. Other
missing tools can change the result. The isolated pull/dry-run test
uses a temporary local Git fixture.

Known observations include the [pinned WidgetLoader property-cache warning](../visual/island-center-expansion.md#widgetloader-warning-provenance), Wallpaper incubation/context-destruction messages, software-shadow skip and [capture reproducibility limits](../visual/island-capture-reproducibility.md). Do not claim they are resolved. Preserve the A/B/C evidence policy: A has demonstrated exact repeated pixels under declared conditions; B is qualitatively comparable but not proven deterministic; C has insufficient provenance or conditions. Do not present synthetic tests as production integration.
