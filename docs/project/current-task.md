# Active development round

- **Round** `power-menu-repair`
- **Comparison base** [93df3b7](https://github.com/PedroAugustoOK/myarchlinux/blob/93df3b7/docs/project/current-task.md)
- **Status** Deployed, physical control acceptance pending

> Revise o menu de energia e seu funcionamento. Atualmente está bem quebrado.
> Se necessário revisite o design e documento de estudo nas pasta de Downloads

## Plan and authorization

Review the live energy menu against the December square reference and the owner's notebook study. Repair interaction, layout and reported power state within the existing UPower and profile capabilities. Check keyboard and pointer access, compact bounds, unsupported states, restoration and errors with isolated fixtures. Compare installed sources, back up and apply reviewed changes, verify the live panel and IPC without changing the owner's power settings. Keep disk hibernation disabled. Record results, limitations, recovery and next action.

## Result and review

Plan published as `597180b`. At the comparison base, the live panel showed charging at the enabled 80% threshold with zero rate. The profile group took focus without directional navigation, the adapter rebuilt delegates on refresh, and history was a single long native menu item. Reviewed the [square reference](../visual/straight-bar/power/owner-energy-reference-2026-12.png) and the owner's Downloads study on notebook energy management, particularly profiles, charge thresholds and one-time restoration.

PowerPanel now keeps profile delegates stable, supports arrows and Enter, and presents wrapped history and actions in a bounded themed popup. A three-dot button adds a visible entry point. The threshold row explains the toggle on hover. The adapter distinguishes a zero-rate threshold from active charging, filters invalid thresholds, checks fresh confirmation, clears recovered errors and verifies unplug after two seconds. The bar follows the same charge indication. No arbitrary threshold writes or changes to session actions.

## Verification and recovery

- `python -m unittest discover -s tests -p test_notebook_power.py` passed five tests including simulated permission failure, restoration, USB-C interruption and zero-rate readings.
- Offscreen Qt 6.12.1 software `qmltestrunner` passed all three live power cases including 304 × 204, focus persistence, mouse, keyboard and full recent history. The full `test_straight_bar_preview.py` run had 63 passes and the known Wi-Fi NetworkManager state failure. The focused checks passed again after the final keyboard scroll adjustment.
- `tests/wayland/straight_bar_scale_geometry.py --labwc-root <private-tree>` passed on a private compositor at 1, 1.25, 1.5 and 2 before that scroll adjustment. The two extracted packages matched local pacman checksums. Inspected the synthetic charging capture and live 384 × 326 rendering.
- Verified installed PowerPanel.qml, TopBar.qml and power.py against the base, backed them up in `~/.local/state/myarchlinux/backups/power-review-2UIqDYfC/` and verified replacements after directory exchange. Hot reload retained old code. A terminal launch outside the graphical seat reported a profile error. Relaunching the installed run_live.py through Hyprland restored seat membership and power IPC reported monitoring without an error. Verified the new limit message, original profile, awake setting and threshold. Quickshell warns about its Qt 6.12.0 build on 6.12.1.
- To recover, compare the installed files against this delivery, restore only those three from the verified backup and relaunch run_live.py through Hyprland. The original directory is retained under `/usr/local/share/myarchlinux/experiments/visual/.power-review-fOF0xnFh/`.

## Next action

Verify profile selection, threshold toggling and one-time charging on physical hardware with the owner. The live check deliberately preserved the owner's settings. Disk hibernation remains disabled.
