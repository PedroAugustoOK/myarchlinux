# Active development round

- Round `notebook-power-session` on main, authorized for implementation
- Comparison base [6eb5c3e](https://github.com/PedroAugustoOK/myarchlinux/blob/6eb5c3e/docs/project/current-task.md)

> Deixei dois documentos de estudo nas pasta de Downloads.

> Implemente tudo.

The owner approved the three proposed stages for notebook power, session
protection and hibernation. Use the supplied studies and energy mockup as
references. Inventory the actual hardware and installed services. Integrate
UPower and TuneD profiles, source preferences, alerts and supported charging
controls. Connect manual and idle session actions, secure locking before sleep,
lid handling and capability checks. Inspect persistent swap and boot recovery
before enabling hibernation. Preserve existing configuration and document
rollback. Validate with synthetic data and isolated graphics, then verify
installed components without interrupting the owner's session. Record any
remaining hardware and reboot checks.

## Owner clarification

> Preparar a integração e deixar a gravação em disco desativada por enquanto

Disk hibernation stays disabled. No swap, boot, initramfs, logind or system
startup files were changed. The inspected notebook has a Btrfs root with no
block encryption observed, Limine, only zram swap, a zero resume device and
a kernel advertising disk sleep. Logind initially reported hibernation
unavailable. The [power guide](notebook-power.md) describes the future checks.

## Delivery and review

Added live battery and profile controls, source-specific preferences, an
optional threshold switch, one-time charging, a day of samples, a low charge
banner, keyboard lighting commands and a battery indicator. The supplied
reference informed the compact panel. The installed UPower backend reports
support for switching an 80% limit. It reports disabled while sysfs shows 80.
Avoid arbitrary threshold writes. Use the installed TuneD provider. Screen
brightness keeps its existing integration. No keyboard backlight was exposed.

Installed swaylock and swayidle using pacman. Integrated a multi-output clock
saver, PAM lock, idle inhibition, sleep guard and capability-based menu.
Logind keeps its existing sleep policy for lid events. The compositor adapter
only withdraws the internal panel if a physical external display is active.
The helper checks for successful lock acquisition before a menu sleep request.
The external sleep inhibitor is bounded by logind. Hibernation requires
future explicit opt-in and resume preparation.

The four previous installed files matched the comparison base and were
byte-verified in the private backup documented in the power guide. All eight
installed runtime files match the checkout. Hyprland reloaded without config
errors and registered 79 unique combinations. The live energy layer measured
384 × 278 with the threshold disabled. IPC reported AC, 80%, balanced,
the configured 150 and 300 second deadlines and no hibernate action.
The session had one power adapter, one swayidle and one logind delay inhibitor
for it. Verified transient stay-awake toggling and restored the previous value.
A temporary D-Bus client inhibited automatic actions and released its cookie.
Disconnecting without release also cleared the inhibitor.

## Validation

- Lua syntax and git whitespace checks passed. The four tests in
  `tests/test_notebook_power.py` passed using fake services for alert
  hysteresis, one-time charging, source changes, failed locks and the
  hibernation gate.
- Both `python3 tests/wayland/myarch_hyprland_config.py` and
  `python3 tests/wayland/straight_bar_scale_geometry.py` passed with
  `--labwc-root /tmp/myarch-private-labwc/root`. The latter exercised the
  saver with a short private Wayland idle deadline, the new panel with
  synthetic data at four scales and actual swaylock acquisition on a
  disposable compositor with two outputs. No physical credentials were used.
  Quickshell warned about its Qt 6.12.0 build against 6.12.1.
- The first full run exposed an asynchronous clipboard layout check.
  The test now waits for the existing minimum height. A subsequent run
  exited with status 143 during deployment and was restarted separately.
  The final isolated process completed `python3 -m unittest discover -s tests -v`
  in 119.754 seconds. Of 96 tests, three failed, two errored and three were
  skipped. These match the prior missing magick and Island notification
  focus and geometry issues. All 61 straight-bar Qt cases passed.

> continue exatamente de onde parou

**Status** Deployed with physical acceptance pending. The delivery is the
commit publishing this entry. Review found no new failing test in the final
run. The live profile and threshold were left unchanged. Physical keyboard
illumination could not be tested on this notebook.

**Next action** With work saved and recovery access available, the owner
checks manual lock and PAM unlock before testing suspension, wake and lid
transitions with and without a dock. Verify battery profile changes and
threshold behavior against the hardware on AC and battery. Keep disk
hibernation disabled.
