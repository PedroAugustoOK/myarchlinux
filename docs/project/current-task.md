# Active development round

- **Round** `straight-bar-bluez-read-pilot`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Ready for review`
- **Next actor and action** Codex verifies publication, reviews the Bluetooth diff against the comparison base, and records the repository-suite result.
- **Comparison base** `65fe0ae7988cdaf776d25269a2461565f8a7ef19`
- **Work branch** `main`
- **Delivery** The commit publishing this entry implements the read-only BlueZ pilot.
- **Authorization** The owner authorized continued integration and asked for a published handoff near the five-hour usage limit.

> você tem autorização total para fazer tudo. Siga e verifique o limite de cinco horas, se chegar perto do fim autualize o repositório e tudo que for preciso para eu continuar em outra sessão.

The owner renewed the authorization at resumption.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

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
4. Accept the round when the default fixture still behaves as before, explicit
   `MYARCH_BLUETOOTH=bluez` shows the default adapter's power and groups its
   connected and known devices, and unavailable and empty states are distinct.
   The pilot has no interactive radio, discovery or device controls. Verify
   state changes with a Qt fixture and compare aggregate BlueZ observations
   in isolation before delivering and reviewing the round.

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
- The [Bluetooth pilot](../audits/2026-12-04-straight-bar-wayland-host.md#read-only-bluez-bluetooth-pilot)
  passed notebook aggregate comparison, private D-Bus transitions, the
  private Wayland unavailable path and 22 standalone Qt checks.
