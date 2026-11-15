# Project state

Last updated: 2026-11-15. Foundation in progress.

## Confirmed decisions

Hyprland compositor; Arch Linux initial development base; Minflair primary visual reference; Frameshell later functional reference; Quickshell under evaluation; Convex and Island bar styles are initial targets. Default applications and integrations are undecided. No shell rewrite or removal in this phase.

## Status and continuity

The audit is starting on the laptop. Existing separate MyArch work is not modified. Consult docs/audits for evidence and pending work. Upstream and installed revisions must be established separately. All component classifications are proposals until approved.

## Next priorities

Establish the private remote and verify push; inventory the actual installation and runtime; pin upstream; inspect operational scripts and CLI before mapping shell modules and consumers.

## Recovery on a fresh Arch installation

1. Install Git using the Arch package manager and install Codex CLI following the current official OpenAI instructions; authenticate GitHub and Codex separately.
2. Clone the private repository using authorized GitHub credentials and enter it.
3. Read AGENTS.md, this file, and the latest relevant audit documents and Git history before resuming.
4. Check `git status -sb`, `git log -5 --oneline` and the remote branch; continue from the recorded pending work rather than repeating completed investigations.
5. Git does not preserve ignored or untracked files, unpushed changes, credentials, or complete system state. Maintain a separate secure backup of unversioned data and verify remote synchronization before reinstalling.
