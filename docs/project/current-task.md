# Active development round

- **Round** `portable-charge-control`
- **Comparison base** [6b5eb31](https://github.com/PedroAugustoOK/myarchlinux/blob/6b5eb31/docs/project/current-task.md)
- **Status** Deployed and verified on the active seat

> faça isso. Mas pretendo deixar o MyArch pronto para usar em qualquer notebook ou desktop

The owner accepted the preceding proposal for pointer and keyboard percentage selection, persistence and firmware verification. Keep the panel portable across battery and desktop systems.

## Plan and authorization

Detect supported charge capabilities without probing by writing. Use a bounded, active-seat authorized helper for documented adjustable drivers, verify readback and persist confirmed choices. Preserve one-time charge, the UPower toggle on fixed hardware, and a profile-only desktop. Do not guess support on unknown or multiple batteries. Test backend failures, restart, keyboard, pointer and compact layouts in isolation. Compare and back up installed files, verify a temporary supported threshold above the current charge on the owner's Samsung, restore the original setting and check the live shell. Record verification, limitations and recovery. Do not change sleep or hibernation.

## Result and review

Plan published in `0c418f8`. The [power guide](notebook-power.md#charge-controls) describes capability detection, dependencies, [kernel support](https://docs.kernel.org/admin-guide/laptops/samsung-galaxybook.html#battery-charge-control-end-threshold) and installation. At this delivery, `power.py` selects the slider from a single battery's Samsung kernel extension, current readable range and installed helper and policy. It checks readback before saving, restores the last confirmed choice on adapter startup and preserves the earlier cap for one-time charging. Unknown drivers retain the UPower switch if available. Aggregates and desktops omit battery writes. The helper runs isolated, limits input to BAT-numbered devices and 30–100, and checks the extension again. The policy authorizes this executable for active local users. No startup service was added.

## Verification

- `python -m unittest discover -s tests -p test_notebook_power.py` passed eight tests covering detection, invalid arguments, persistence, readback mismatch, temporary charge, multiple batteries, desktop and existing policies.
- Offscreen Qt software `qmltestrunner` passed all four live power cases including drag, keyboard coalescing, rollback and fixed controls. The full straight-bar preview suite reported 64 passes and the previously recorded NetworkManager Wi-Fi state failure.
- Private `tests/wayland/straight_bar_scale_geometry.py` with extracted Labwc passed at 1, 1.25, 1.5 and 2. Inspected the synthetic slider capture. The focused tests were repeated after final tooltip, status and saved-value handling edits.
- No previous helper or policy occupied the installation paths. Verified both installed copies and checked the active-seat policy using `pkaction`. From Hyprland, the helper applied 91% above current charge. Two sysfs readings confirmed it and the original 100% was restored. No live preference was saved during this test. The installed adapter and popup matched the reviewed files. Restarted through Hyprland and verified a live 384 × 326 panel, 100% slider, 30% minimum and error-free monitoring. The existing Qt build mismatch warning remains.
- Restart persistence and full-charge transitions were simulated. No physical reboot, complete charge cycle or second notebook was tested. An accepted threshold reading alone does not prove charging stops at that value.

## Recovery and next action

The original three installed shell files matched the base and were copied to `~/.local/state/myarchlinux/backups/charge-Bxp8YJgY/`. The full previous directory remains at `/usr/local/share/myarchlinux/experiments/visual/.charge-HvsSBgvw/`. Restore the intended charge threshold first. Compare local edits, restore PowerPanel.qml, PowerService.qml and power.py from the backup, retire the two optional files per the power guide and relaunch run_live.py through Hyprland. Next verify a chosen limit over a normal charging cycle and login. Keep disk hibernation disabled.
