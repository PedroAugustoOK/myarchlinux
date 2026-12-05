# Active development round

- **Round** `repository-organization-review`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex resumes the straight-bar Wi-Fi and Bluetooth visual comparison using the archived MyArch sketches.
- **Comparison base** `e1d2bcd42dc60a9391b3835f758511128b898eca`
- **Work branch** `main`
- **Delivery** The commit publishing the audit and verified fixes.
- **Authorization** The owner requested a repository-wide organization review. The straight-bar design scope remains active.

> Veja o que precisa ser organizado no repositório. Faça uma geral de 100% dele.

## Plan

- Inventory the complete tracked tree, verify repository status and review
  the documentation map, local references, test entry points, visual assets
  and provenance. Distinguish local drafts and historical evidence.
- Fix verified navigation, current-scope and handoff inconsistencies without
  moving or removing existing experiments or altering runtime behavior.
- Run the repository regression suite, record coverage and open findings,
  and verify publication on `main`.


## Result and verification

- Reviewed the complete 771-path baseline and added a [repository guide](../README.md).
- Shortened the active handoff and moved the prior Hyprland commands into the
  [runtime pilot guide](../visual/straight-bar/runtime-pilots.md). The original
  design entry point, historical paths, reference assets and runtime files
  were preserved.
- The full regression coverage passed in batches. All 24 Python cases and
  all 23 straight-bar Qt checks passed. The Island differential suite kept its
  known offscreen shadow skip.
- The [organization audit](../audits/repository-organization.md) records the
  tracked inventory, local link checks and remaining maintenance boundaries.
