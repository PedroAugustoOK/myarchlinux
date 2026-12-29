# Energy, battery and session designs

The live battery panel follows the square variant of the [December 12 owner reference](owner-energy-reference-2026-12.png). Its charging bar and mode selector show actual UPower and TuneD values. The charge row offers a percentage slider on recognized adjustable hardware, a toggle for a fixed UPower preset, or no control when unsupported. Stay awake, one-time full charge and recent history are in the secondary menu, opened with the three dots, right-click or Shift+F10. See the [live power guide](../../../project/notebook-power.md).

The main panel fits its visible controls. A short output keeps the header
and battery summary visible while the lower controls scroll. The fixed
charge preset displays a rail only when it has an active threshold.

## Screen protection

[Idle controls](idle-settings.png) · [Clock](saver.png) · [Locked session](swaylock.png)

Captured in private Hyprland at 1280 × 720 with Oráculo dark, simulated
power readings and real swaylock. The settings capture shows the default
deadlines with stay awake enabled. The saver centers a local date and
minute clock in IBM Plex Mono on each output. Accent punctuation and the
optional battery share the theme color. Light themes keep a dark backdrop
with lightened accents. With motion enabled, short moves alternate with
long stationary periods. Only the first output captures keyboard input.
The lock uses a centered indicator on the same palette. No password
input is collected by the saver.

The [locked-idle setting](locked-idle.png) shows a keyboard adjustment
to 15 minutes in a private session with simulated hibernation capability.
The default is 30 minutes. [Hibernation checks](../../../project/notebook-power.md#hibernation)
control availability in both menus.

In the standalone preview, use F4 and **Pré-visualizar** for a fixed-time
fixture. On the desktop, follow the [idle settings guide](../../../project/notebook-power.md#screen-saver-and-idle-settings).
For regression checks use an isolated compositor. Exercise changing a
deadline, dismissing the preview after removing a second output, a focused
Wayland inhibitor and its release, then lock and wake. Use disposable
2, 4 and 6 second deadlines and stop the private compositor after checking
that wake leaves the lock active. Keep the host D-Bus and Wayland sockets
outside the test environment.

## Power panel refinement

Run `./experiments/visual/straight-bar/run.sh`. Press `F4` for Energy and
Battery or `F5` for Session. The surfaces are separate and centered.
F4 uses the same layout as the live power panel with sample data. Battery
percentage, source and charge status stay above the scrolling controls.
Power profiles have text labels and a separate keyboard focus outline.

The battery example starts at 72% with an adjustable sample charge limit
of 80%. Use Left and Right to move across the profiles, Enter to apply one,
and Tab to reach the charge slider. The extra options include a sample
without a battery. It preserves the selected profile and hides the charge
controls. Charge, profile and session actions are simulated.

[Power panel, compact view and extra actions](refinement.png)

## Earlier captures

| Capture | What it shows |
| --- | --- |
| [Charging](energy.png) | Battery percentage, time remaining, power profile and charge limit |
| [Desktop](desktop.png) | AC power and the power profile on a device without a battery |
| [Session](session.png) | Seven actions with keyboard focus on the first row |
| [Shutdown confirmation](confirmation.png) | A shorter surface with Cancel focused by default |
| [Compact Energy](compact-energy.png) | A charging sample at 320 × 220 |
| [Compact Session](compact-session.png) | The bottom action in view after keyboard scrolling |

In Session, use the arrows or `Home` and `End` to move between actions.
Press `Enter` to select. Sign-out, restart and shutdown ask for confirmation.
`Esc` returns to the originating row from confirmation and closes the
menu from the action list.

[Owner's reference images](../README.md#power-battery-and-session-actions) ·
[Power component](../../../../experiments/visual/straight-bar/PowerPanel.qml) ·
[Earlier fixture](../../../../experiments/visual/straight-bar/EnergyPanel.qml) ·
[Session component](../../../../experiments/visual/straight-bar/SessionPanel.qml)

The bundled Material Symbols Rounded subset retains the previous 30
codepoints and adds `battery_charging_full`, `power`, `desktop_windows`,
`lock`, `bedtime`, `mode_standby`, `logout`, `restart_alt` and
`power_settings_new`. The upstream licensing and copyright metadata are
preserved. [Pinned upstream font](https://github.com/google/material-design-icons/blob/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf) ·
[Bundled Apache 2.0 license](../../../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt)
