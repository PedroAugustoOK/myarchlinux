# Repository organization review

## Baseline and coverage

The comparison revision is `e1d2bcd42dc60a9391b3835f758511128b898eca`,
containing 771 tracked paths. The inventory covers the whole tracked tree.
Manual review covered the project entry points, decision records, directory
roles, test and runtime guides, provenance records, and the handoff. The
syntax and format checks below have narrower coverage than a runtime
compatibility or security audit.

| Area | Tracked paths at the baseline | Role |
|---|---:|---|
| Root project and repository files | 6 | Setup, direction, handoff and working instructions |
| `docs/` | 71 | Design, references, decisions, proposals, history and evidence |
| `experiments/` | 629 | Straight-bar prototype, Island learning laboratory, source references and captures |
| `tests/` | 62 | Python and QML regression fixtures and a private Wayland probe |
| `tools/` | 3 | Dependency and MCP diagnostics |

## Changes and findings

- The project state mixed the current handoff with more than 200 lines of
  Island results and machine notes. It now points to the current design,
  active round and validation. The [full prior handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/e1d2bcd42dc60a9391b3835f758511128b898eca/PROJECT_STATE.md)
  remains available at its original commit.
- The root README had overlapping orientation and runtime instructions.
  The [repository guide](../README.md) maps the main paths and the
  [runtime pilot guide](../visual/straight-bar/runtime-pilots.md) retains
  launch, IPC, stop and adapter instructions. The root README keeps the
  visual preview command and the existing pilot headings.
- The repository introduction still described Quickshell as under evaluation
  and Minflair as the design reference. It now reflects the
  [accepted straight-bar direction](../decisions/0003-straight-bar-design-scope.md).
  Island details and unresolved research findings remain in their records.
- The 78 exact-duplicate blob groups, representing 187 additional paths, are
  all PNGs in the Island evidence tree. Several paths identify distinct
  stage snapshots. Git already uses one blob for identical bytes. Retain
  those paths and their links.
- The 19 owner-supplied MyArch references remain distinct from runtime
  assets. Keep the copied source files and the existing license and
  provenance records. The two local HTML drafts under `work/` remain local.
- The repository has local test entry points and no tracked hosted CI
  workflow. Optional Minflair comparisons and private Wayland checks have
  documented prerequisites. Treat the old architecture documents as
  proposals and the earlier service pilots as verified within their recorded
  environments.

## Verification

- `git fsck --full --no-dangling` exited successfully. `git diff --check`
  passed.
- Checked the baseline's 52 Markdown documents and 985 local inline link
  targets. The chronological archive uses its documented legacy root
  convention. The updated navigation was checked after staging. External
  URLs were outside the local link check.
- Parsed all 184 QML files with the Qt formatter without writing changes,
  all 26 Python files with the Python parser and 21 shell scripts with
  `bash -n`. Parsed the tracked CSV, JSON, TOML and SVG files, decoded all
  462 PNGs, and scanned the three bundled fonts with fontconfig.
- Verified the 41 extracted-source hashes listed in the extraction README;
  the Wallpaper reference hashes are checked by the repository tests.
  A narrow signature check found no private-key or token-shaped markers
  in the tracked text. This check does not review private local files.

The regression suite was completed in batches after the initial combined
process was interrupted. All 24 discovered Python cases passed. The nested
Qt suites recorded 171 differential, 153 integrated Island, 35 compact and
23 straight-bar passes, with the existing differential offscreen shadow
skip. No production session was started for this documentation round.
