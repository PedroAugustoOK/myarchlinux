# Active development round

- **Round** `straight-bar-bluez-read-pilot`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex resumes with the read-only BlueZ adapter for the Bluetooth panel.
- **Comparison base** `65fe0ae7988cdaf776d25269a2461565f8a7ef19`
- **Work branch** `main`
- **Delivery** Pending implementation.
- **Authorization** The owner authorized continued integration and asked for a published handoff near the five-hour usage limit.

> você tem autorização total para fazer tudo. Siga e verifique o limite de cinco horas, se chegar perto do fim autualize o repositório e tudo que for preciso para eu continuar em outra sessão.

## Resume

1. Reconcile local changes with published `main`, then read
   [project state](../../PROJECT_STATE.md) and the
   [integration evidence](../audits/2026-12-04-straight-bar-wayland-host.md).
2. Inspect [BluetoothPanel.qml](../../experiments/visual/straight-bar/BluetoothPanel.qml)
   and the existing [opt-in Wi-Fi pattern](../../experiments/visual/straight-bar/NetworkManagerWifi.qml).
   Use the installed Quickshell Bluetooth module to read BlueZ adapter power
   and known/connected device state into the independent Bluetooth panel.
3. Retain the fixture by default. Start with read-only observations and an
   unavailable-service state. Verify with a private session or an aggregate
   comparison against the notebook's BlueZ data before adding discovery,
   pairing or connection actions. Keep device identifiers out of the evidence.

## Latest published work

- The [launcher-only pilot](../../README.md#try-just-the-launcher-in-hyprland)
  reads the live XDG catalog and passed a controlled launch on the notebook.
  The separate Omarchy workstation has not been exercised.
- The private Wayland host has numbered workspace activation and opt-in
  pilots for [PipeWire Volume](../audits/2026-12-04-straight-bar-wayland-host.md#private-pipewire-volume-pilot),
  [native tray menus](../audits/2026-12-04-straight-bar-wayland-host.md#native-statusnotifier-menus)
  and [read-only Wi-Fi](../audits/2026-12-04-straight-bar-wayland-host.md#read-only-networkmanager-wi-fi-pilot).
- The latest standalone straight-bar Qt suite passed 21 checks. The four
  targeted desktop-entry tests passed during the launcher round.
- BlueZ implementation has not begun. The next round can start from this
  published checkout and its versioned tests. The earlier temporary
  compositor fixtures are not required to resume the code.
