# Active development round

- **Round** `hyprland-basic-bindings`
- **Roadmap item** [Hyprland desktop configuration](../../ROADMAP.md#development-phases)
- **Status** `Completed`; next actor: owner (physical shortcut review)
- **Comparison base** `86240c0ab527469fe18a2613fe666f8d296d1c1c`
- **Work branch** `main`
- **Previous round** [Published resource selection review](https://github.com/PedroAugustoOK/myarchlinux/blob/86240c0ab527469fe18a2613fe666f8d296d1c1c/docs/project/current-task.md).

> Vamos agora revisar nossa binds do Hyprland. 
> Atualmente está uma mistura das binds do MyArch com Hyprland defaults. 
> Vamos deixar somente as binds básicas para e eliminar as binds repetidas que fazem as mesma coisa. 
>
> Depois faça um documento com as binds que ficaram e o que elas fazem.

## Authorization and plan

The owner authorizes consolidation of the MyArch Hyprland shortcuts and a guide to the retained bindings. Inspect the loaded defaults, MyArch layer, installed copies and user override read-only; preserve user-owned configuration and non-binding window rules. Retain established MyArch shortcuts for overlapping actions and basic keyboard workspace, focus, window, media and capture operations. Remove redundant example aliases and nonessential examples where their function is not needed for the basic workflow; preserve distinct hardware keys and useful separate actions. Document the resulting shortcuts and their dependencies or limitations.

Implement a minimal, auditable configuration; validate exact binding combinations, duplicates, overrides and rules in an isolated environment, and inspect live deployment prerequisites and rollback before any installed-file changes. Keep recovery available and do not reload the desktop if safe deployment cannot be verified. Record the result, verification, review and exact next action; publish without force.

## Implementation checkpoint

- The repository consolidates the bindings into the MyArch module; the
  original example window rules remain in the defaults module. Removed
  redundant example shortcuts for terminal, close, files, float, launcher and
  session exit, plus example scratchpad, pseudo-tiling, split toggle and mouse
  wheel workspace switching. Kept MyArch actions, workspace/focus keys, pointer
  move/resize and distinct hardware keys. The [shortcut guide](hyprland-keybindings.md)
  lists every retained binding and relevant dependencies.
- The private nested compositor test passed using Hyprland and extracted Labwc:
  no duplicate combinations, removed aliases absent, workspace and focus keys
  present, user overrides and error recovery working, and existing window and
  theme behavior intact. Five targeted Python tests passed, including a
  disposable deployment, injected failure rollback and refusal of divergence.
- The original installed binding files were observed matching the comparison
  base; the user override has no binding declarations. The installed files are
  root-owned, and noninteractive `sudo` was unavailable. No installation or
  active-session reload has been performed. The reviewed [deployment helper](../../tools/apply-hyprland-bindings.py)
  checks exact hashes, backs up both files and applies staged replacements; the
  [procedure and recovery](hyprland-configuration.md#apply-the-reviewed-binding-revision)
  document reload and monitor-scale consequences. A full suite is running.
- **Next action:** owner runs `sudo python3 tools/apply-hyprland-bindings.py`
  from the repository, with TTY/SSH recovery available, and reports the result;
  Codex then checks installation and configuration. The helper prints the
  backup path. Authentication is entered only into the owner's own terminal.

## Verification and review checkpoint

- The final nested compositor run passed again with explicit checks of the
  retained shell, screenshot, media, application, focus and workspace keys,
  the removed aliases, unique combinations and user rebinding. The companion
  deployment and application-role tests passed (five Python tests).
- The complete `python -m unittest discover -s tests -v` run completed 67
  entries in 116.256 seconds: 3 failures, 2 errors and 3 skips, matching the
  previously recorded ImageMagick-dependent capture errors, historical
  Island compact-focus and Noto Sans expectations, and missing Minflair
  inputs. They do not establish a failure of the binding changes.
- Reviewed the change against the comparison base and plan. The installed
  files still differ from the new repository copies; the notebook has not yet
  received the changes. The first pending action remains the authenticated
  command above. After the owner reports the result, verify both installed
  hashes and live configuration without exposing personal data; update this
  record and the guides with actual results and keep physical acceptance
  separate. Do not reapply or overwrite a divergent installation.

## Owner correction and audit plan

> Apliquei e notei alguns problemas.
> Algumas configurações básicas para uso do SO sumiram. Verifique tudo atentamente e me traga um relatório.

- **Status** `In progress`; next actor: Codex. The owner confirms application and
  requests a read-only, thorough report, not a configuration change.
- Compare pre-consolidation and current source, installed files and, where
  accessible read-only, the actual compositor bindings, errors and output
  state. Separate removed aliases from lost functionality, pre-existing gaps,
  reload side effects, declared dependencies and runtime observations. Audit
  the limitations of the previous tests and documentation; do not assume a
  missing binding establishes that a function is unavailable everywhere.
- Publish the findings and evidence with practical impact, uncertainty,
  recovery references and proposed next steps. Preserve the current installed
  configuration and user overrides; do not deploy or reload during this audit.

### Audit result

- **Status** `Changes requested`; next actor: owner to review the report and
  select a corrective action. Read-only audit completed. No live configuration
  was changed. The [full report](../audits/2026-12-11-hyprland-bindings-regression.md)
  distinguishes observed active bindings, removed features, existing gaps,
  dependencies, hypotheses and test limits.
- The owner applied the files; both installed binding modules match the
  reviewed repository source. The running MyArch compositor reported only 20
  binds and no config errors, versus 51 with the full current configuration in
  a fresh private compositor. Focus arrows, all numbered workspace and move
  shortcuts, pointer drag/resize, microphone mute and four playback keys are
  absent at runtime. Physical key behavior was not tested.
- A deliberately staged private replacement produced an equivalent
  intermediate state, but the second replacement reloaded correctly in that
  experiment; one independent run of the actual helper also loaded all 51.
  Therefore the incomplete runtime matches a partial reload hypothesis, but
  the exact cause is unproven. The helper checked disk content, not the live
  binding inventory, and the former nested test did not exercise its two-file
  deployment; these were gaps in the previous validation.
- The prior review also removed the separate scratchpad, Dwindle split,
  pseudo-tiling and relative mouse-wheel workspace operations without
  establishing they were unneeded. The report separately identifies aliases,
  prior system-menu limitations, actual dependency resolution and the current
  monitor/keyboard observations. The user override remained unchanged.
- Recommended next action: review the report with the owner, then plan and
  validate a controlled correction for the missing active bindings and the
  desired independent functions. A reload can change monitor scale; do not
  assume it is a complete fix or perform it as part of this report.

## Owner correction: restore missing shortcuts

> Além dessas as binds para alternar entre workspaces também sumiram, revise e corrija tudo.

- **Authorization and base:** correction of the audited binding regressions,
  including workspace switching, based on `3fb7633327aacdab68901e999ae904e8700404bb`.
  Resume the same round. The owner authorizes a controlled live correction.
- Restore the existing documented workspace, focus, window-drag and hardware
  controls in the running session and reinstate the distinct scratchpad,
  Dwindle split and pseudo-tiling, and relative workspace wheel operations at
  their prior shortcuts. Retain the deliberate removal of true duplicate
  aliases from the original request and preserve the user-owned override.
- Prepare a one-file, reversible installation for the restored bindings and an
  explicit final compositor reload with a verified inventory, not just file
  hashes. Check the live monitor scale before and after; preserve it if reload
  changes it, without saving output identifiers or personal data. Verify error
  status, all expected keys, duplicate combinations, service dependencies and
  user override behavior. Exercise deployment, reload and rollback in a private
  nested compositor before the live change, with meaningful failure tests.
- Update the shortcut guide, recovery, state and evidence. Record the live and
  physical verification separately. Existing unimplemented session-menu and
  clipboard features, a music application choice and keyboard layout selection
  are independent product/integration decisions; this round does not invent
  choices or replace them with simulated behavior.

### Recovery checkpoint

- Added the previously removed independent scratchpad, Dwindle split,
  pseudo-tiling and relative workspace wheel bindings to the MyArch module.
  True duplicate aliases remain removed. The [shortcut guide](hyprland-keybindings.md)
  now includes all restored actions.
- The private nested Hyprland test deployed the previous installed revision
  through the revised one-file helper, verified its backup, explicitly reloaded
  and checked the restored bindings and user overrides. The helper refuses
  divergent files and preserves both originals in a private backup. The
  disposable rollback test passed.
- A controlled reload of the already-installed revision on the notebook
  restored 51 registered bindings, including all 20 numbered workspace/move
  keys and four focus arrows; `configerrors` was empty and the active output
  scale stayed at 1.0. Physical key tests remain pending. The additional
  independent bindings still require installing the updated MyArch file.
- **First pending step:** because `sudo` requires the owner's terminal
  authentication, run `sudo python3 tools/apply-hyprland-bindings.py` from the
  repository. The helper prints the backup path. Codex must then verify both
  files, force and validate a final compositor reload while preserving scale,
  inspect the complete inventory and record the result. Merely installing files
  does not prove active registration.

### Recovery result and review

- **Status** `Completed`; the owner-authorized correction is installed. The
  delivery is the commit that publishes this entry; `5bea509` contains the
  implementation. Both installed binding files match the reviewed source.
- After the owner supplied authentication, the revised helper installed the
  MyArch module and saved the previous installed files at
  `/var/backups/myarch-hyprland/bindings-dldx_ove`. An explicit reload and
  read-only live inventory found **57 bindings**, all 20 workspace/move
  combinations, all four focus keys, both mouse drag/resize bindings, all six
  restored scratchpad/layout/wheel operations and all ten hardware controls.
  There were no duplicate combinations or configuration errors. The active
  monitor scale remained 1.0. The user override was not edited.
- The nested Hyprland check exercised the real one-file deployment, backup,
  explicit reload, complete binding inventory and user rebinding. Six targeted
  Python tests passed, including the test that the unchanged module is not
  replaced and the failure/rollback and mismatch checks. The complete suite
  ran 67 Python entries in 115.839 seconds, with the same previously recorded
  three failures, two errors and three skips; its discovery occurred before the
  additional targeted unchanged-module test was added. `git diff --check` passed.
- **Review and next action:** the owner tests the actual keys and reports any
  physical or usability problems. Registration verifies compositor state, not
  physical key delivery or that every external application and device works.
  Existing unavailable system-menu/clipboard operations and the unselected
  music player remain independent of this shortcut regression. Do not treat
  them as implemented. The backup and recovery procedure are documented in
  [the configuration guide](hyprland-configuration.md#apply-the-reviewed-binding-revision).
