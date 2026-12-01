# Project State — Current Handoff

## Current phase

MyArchLinux is an experimental, isolated **Island Visual v1** Qt Quick laboratory.
The project aims at a cohesive, minimal, modular, keyboard-focused and maintainable
Linux desktop environment that can progressively replace Omarchy in daily use.
It is not a production shell or necessarily a complete Linux distribution.

The last technical investigation is **Prompt 46 — Graphics Backend and Mask Validation**, environment blocked within the tested isolated paths.
The last verified technical baseline is `b5a929440dbe66c868780dc1647634f25c205374`.
Prompt 45.1 is documentation-only; use `git rev-parse HEAD` for the actual current HEAD.
Minflair visual source is pinned to `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`.

## Status and boundaries

- V23-02 compact geometry: **resolved within the declared synthetic-window scope**.
- V23-03 icon fidelity: **partially resolved; active refinement concluded**;
  remaining visual differences are proposed for acceptance, not user-approved.
- V32-01 graphics masks: **open; environment blocked** in the Stage 46 isolated offscreen probes. Qt Quick Test observed software even when RHI OpenGL was requested; no effect controls or integrated comparison ran. See [wallpaper report](docs/visual/island-wallpaper-experiment.md#stage-46--isolated-backend-assessment-environment-blocked).
- V32-02 capture reproducibility: **partially resolved; investigation suspended**.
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

Stage 46 initial and final runs matched the complete 17 / 47 / 138 / 16 baseline,
with the same one software-shadow skip and no failures. The isolated capability
probe is separate and did not demonstrate OpenGL.

The complete Stage 45 notebook audit reported **17 Python**, **47 differential Qt**,
**138 integrated Qt** and **16 compact Qt** passes, zero failures and one known
software-shadow skip; the documentation-only Stage 45.1 rerun matched those counts.
The sum **218** combines nested reported passes; it is not
218 independent cases. The WidgetLoader property-cache warning, Wallpaper
incubation/context-destruction QINFO and capture nondeterminism remain known.

With both Minflair source and audit executable unavailable, but other dependencies
present, the expected reduced result is **14 Python passes, 3 Python skips**,
**no differential Qt execution**, **138 integrated** and **16 compact** passes
(sum **168** nested reported passes). These are expectations, not a claim that
this environment has been executed. Extra missing tools can change the result.
The exact inputs and individual skip conditions are in [ChatGPT workflow](docs/project/CHATGPT.md#validation-environments).
Run `python -m unittest discover -s tests -v`; report actual passes and skips.

The real workflow is desktop workstation → SSH → development notebook → Codex CLI
→ repository → GitHub → ChatGPT review. SSH may be headless; inspect each runner's
actual isolation rather than assuming a compositor or graphical session is available.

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

Stage 46 did not validate masks or close V32-01. A future bounded investigation
may establish a reproducible isolated RHI context before executing effect
controls; installing components or accessing the functional desktop requires
separate authorization. Do not automatically start another stage. The current
execution could not stage because `.git` is read-only or query GitHub because of
DNS/network restrictions. Stage 46 changes remain local and unstaged; verify
remote synchronization and stage only those changes before publishing. Preserve
the unrelated pre-existing local work.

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
