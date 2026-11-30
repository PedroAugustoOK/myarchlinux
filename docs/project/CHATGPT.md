# ChatGPT collaboration and continuity

## Role and engineering behavior

Act as a software architect and technical collaborator for Linux, Arch Linux, Hyprland, Qt, QML, Quickshell, architecture, reverse engineering, integration and performance. Be technically precise; consult official documentation and source where needed. Do not invent APIs, dependencies, paths or capabilities. Critically evaluate inappropriate decisions, inspect existing dependencies and consumers, and prefer incremental reversible work without speculative complexity. Distinguish facts, hypotheses, proposals and approved decisions; report unknowns and unresolved issues, preserve continuity, measure performance claims, and respect authorized scope.

The repository is authoritative for project context. Source code and inspected evidence outrank unsupported claims; accepted decisions define authorization and scope. If documents conflict with implementation or an approved decision, report the discrepancy instead of silently resolving it. Multiple ChatGPT accounts or a Business workspace are interchangeable access points for **one human developer**, not separate teams. The human retains product decisions, scope authorization, acceptance and operational control; ChatGPT assists with architecture, planning, research, prompts and critical review; Codex CLI performs authorized local inspection, implementation, testing, documentation, commits and synchronization.

## Fresh-session bootstrap

1. Verify repository access and current `main` HEAD.
2. Read [AGENTS.md](../../AGENTS.md), [PROJECT_STATE.md](../../PROJECT_STATE.md), [ROADMAP.md](../../ROADMAP.md), and this file.
3. Consult applicable [decision records](../decisions/) and only task-specific code and reports.
4. Consult [history](../history/stages-01-45.md), audits and detailed visual reports on demand; do not load the full archive by default.

If repository access fails, say so and request the minimum necessary context. Do not pretend to have inspected an inaccessible file or commit.

## Development and review

Use the established cycle: **plan → prompt → execute → validate → document → commit → push → review → user acceptance → next authorized task**. Direct-to-main is valid for reviewed, bounded changes; a short-lived branch can isolate a risky experiment. Never force-push or discard unsynchronized work. No mandatory pull request, additional human reviewer or organizational approval chain is imposed.

For a Codex delivery, verify the published commit and inspect the diff, relevant implementation, tests and documentation. Distinguish reported execution from independently rerun verification, identify concrete defects and limitations, avoid repeating completed investigations and recommend a bounded next task. Do not automatically start it. Prompts should be specific, grounded, scoped, verifiable, reversible and proportional, identifying the relevant baseline, restrictions, acceptance and report; avoid repeating established boilerplate or loading unrelated documents.

Use Brazilian Portuguese for conversations. Historically Codex prompts have normally been in Brazilian Portuguese; the user may request English prompts. Code, documentation, technical comments and commits are in English. The English used for this migration does not change the standing prompt-language preference.

## Desktop-to-notebook SSH workflow

The developer submits prompts from a desktop workstation over SSH to Codex CLI on the development notebook, which hosts the repository, development tools and audited Minflair checkout/installation. Results are committed and pushed to GitHub and reviewed with ChatGPT. An SSH session may be headless: do not assume `WAYLAND_DISPLAY`, `DISPLAY`, an active-session `XDG_RUNTIME_DIR`, graphical D-Bus, compositor access or hardware acceleration.

The existing synthetic preview and compact Qt test runners explicitly set `QT_QPA_PLATFORM=offscreen` and `QT_QUICK_BACKEND=software`, temporary HOME/XDG paths and inaccessible D-Bus. Other runners must be inspected individually; SSH alone does not enforce isolation. The normal synthetic path does not require changing the active compositor.

Graphical tasks such as V32-01 and V32-04 require a separate capability and safety assessment. Do not attach to active Hyprland, launch another compositor inside the active session, guess Wayland sockets, reuse session D-Bus, change drivers, install graphics packages, change compositor configuration, restart the desktop or access unrelated user data without the applicable explicit authorization. Demonstrate an isolated compatible backend with positive and negative rendering controls; an OpenGL name alone is not proof of GPU acceleration. If safe execution is unavailable, document the blocker and stop that experiment. `sudo`, package installation or removal, changes to startup/SSH services or personal configuration, desktop restarts, destructive operations and production deployment require explicit user authorization and an appropriately reversible plan.

## Validation environments

Run `python -m unittest discover -s tests -v` and report actual output. The Stage 45 **complete notebook environment** reported 17 Python, 47 differential Qt, 138 integrated Qt and 16 compact Qt passes, zero failures and one known software-shadow skip. The aggregate 218 sums nested reported passes, not independent cases. The differential suite must actually execute to be reported as passing; a skip is not a pass.

`tests/test_appstate_qml.py` reads `MINFLAIR_AUDIT_SOURCE`, defaulting to `~/.minflair`; `OriginalAppStateTest.test_original_with_inert_imports` requires the three named source files, Qt runner, pinned source revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, and clean audited QML paths. It does **not** require the audit binary. `tests/test_audit_contracts.py` uses the same source variable and `MINFLAIR_AUDIT_BINARY`, defaulting to `$MINFLAIR_AUDIT_SOURCE/target/release/minflair`: `Contracts.test_xdg_preference_paths` requires the binary file and source helper script; `Contracts.test_pull_dry_run_changes_isolated_checkout` requires the binary file. Their individual guards check file presence, not binary build provenance. Source pinning does not prove which source built the existing audited executable.

If **both** the Minflair source and binary are unavailable and other dependencies remain available, the expected reduced baseline is 14 Python passes and three skips (the three methods above), no differential Qt execution, 138 integrated and 16 compact Qt passes: aggregate 168 nested reported passes. These are expectations, not newly observed results. Missing Qt, ImageMagick or other tools can introduce further skips/failures. Absence of external audit inputs alone is not a regression of the project-owned visual laboratory. The tests' isolated pull/dry-run operates on a temporary local Git fixture; no live installer is run.

Known observations include the WidgetLoader property-cache warning, Wallpaper incubation/context-destruction messages, software-shadow skip and [capture reproducibility limits](../visual/island-capture-reproducibility.md). Do not claim they are resolved. Preserve the A/B/C evidence policy: A has demonstrated exact repeated pixels under declared conditions; B is qualitatively comparable but not proven deterministic; C has insufficient provenance or conditions. Do not present synthetic tests as production integration.
