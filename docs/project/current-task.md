# Active development round

- **Round** `resource-selection-review`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`; next actor: Codex
- **Comparison base** `ff0b37e9fbdfb240a76cf309f21b97bbbc3bdb77`
- **Work branch** `main`
- **Previous round** [Published handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/ff0b37e9fbdfb240a76cf309f21b97bbbc3bdb77/docs/project/current-task.md); profile 3 still awaits owner authentication and does not block this work.

> Leia o estado do projeto e continue.

## Authorization and plan

The request to continue authorizes a bounded task within the existing design scope. Review the resource monitor's keyboard selection across synthetic live snapshot changes, filtering, sorting and reopening, and correct any demonstrated in-scope defect in the laboratory. Preserve the existing visual design, read-only data contract and service boundaries. Do not deploy or modify the running desktop.

1. Inspect the panel, its existing Qt tests and selection lifecycle; reproduce any suspected defect with synthetic data.
2. Apply a minimal correction only if supported by the reproduction; add meaningful regression coverage for affected transitions and keyboard interaction.
3. Run the relevant isolated straight-bar tests and the full repository suite; distinguish environmental failures and skips from passes. Review the diff and record the result, evidence and next action.

Acceptance requires selection to follow the intended visible process across updates and sorting, choose a valid visible row when the prior process is absent, and reset correctly on reopen; empty results must not retain a misleading selection. Document the limits of the synthetic checks and retain physical acceptance as pending.

## Result and review

- **Status** `Completed`. The delivery is the commit that publishes this entry;
  its SHA is in Git history. The plan was published as `ce0b6cd` before implementation.
- At comparison base `ff0b37e`, a synthetic live search with no matches left
  `selectedPid` set to the previously visible process. The added lifecycle test
  reproduced this failure before the fix. The panel now synchronizes its PID
  with the selected row even when the index does not change, clears it for an
  empty result, and resets it on reopening. See [ResourcePanel.qml](../../experiments/visual/straight-bar/ResourcePanel.qml)
  and the [resource guide](../visual/straight-bar/resources/README.md#selection-lifecycle-review).
- Reviewed the diff against the plan: the new synthetic Qt test exercises arrow
  navigation, a reordered snapshot, keyboard sorting, filtering, an empty
  result and reopening. It does not establish physical keyboard or live desktop
  behavior. No runtime deployment or service change was made.
- **Verification:** on the notebook with Qt 6.12.1, the isolated straight-bar
  test passed all 52 Qt cases after the final test change. The complete
  `python -m unittest discover -s tests -v` run completed 66 Python entries in
  116.466 seconds with 3 failures, 2 errors and 3 skips. These match the
  previously recorded ImageMagick-dependent capture checks, Island compact
  focus failure and Noto Sans preview expectation; missing Minflair audit inputs
  account for the skips. The straight-bar entry passed within that run. The
  deliberate missing-image fixture warning remains. `git diff --check` passed.
- **Next action:** at the owner's next request to continue, select another
  bounded task within the authorized design scope and publish its plan first.
  Physical acceptance remains open; deploying this laboratory change requires
  the applicable authorization and a reversible procedure. Profile 3 remains
  an independent owner authentication action (`cx-add 3`).
