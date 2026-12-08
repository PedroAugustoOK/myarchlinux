# Active development round

- **Round** `myarch-network-and-bluetooth-controls`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `712b1ca69e4f45f6768bd182ced15ab1cd547547`
- **Work branch** `main`
- **Delivery** Functional NetworkManager and BlueZ controls in the independent straight-bar panels.
- **Next actor and action** Codex resumes from the published handoff on the owner's next request.
- **Authorization** The owner requested completion of the network and Bluetooth panels against the accepted system baseline.

> agora façá 100% do painel de rede e bluetooth.

## Plan

- Connect the network panel to Wi-Fi radio, discovery, existing profiles,
  visible and hidden network activation, disconnection and profile removal.
  Keep connection details tied to NetworkManager and protect Wi-Fi credentials.
- Enable Bluetooth power, discovery, pairing, device connection and removal
  with BlueZ. Keep the two panels independent and keyboard accessible.
- Cover failures and service unavailability with tests. Exercise mutations
  against private services and inspect the notebook's services read-only
  to protect its SSH connection. Preserve the standalone design fixtures.
- Record verification and publish the result.

## Result and review

- The live Wi-Fi panel exposes radio and scan controls, saved-network
  activation, personal Wi-Fi credentials, hidden-network joining,
  disconnection and confirmed removal. It reports IPv4, IPv6, gateway
  and DNS details, with connected Ethernet listed in the header.
- The live Bluetooth panel controls power, discovery and device
  connections. It handles interactive pairing and confirmed removal,
  shows battery levels reported by devices, and lets the user set trust.
- Both adapters passed private D-Bus checks and private Wayland window
  checks. The repository suite passed, including the straight-bar Qt
  cases. The notebook services were inspected read-only.
  [Verification](../audits/2026-12-04-straight-bar-wayland-host.md#live-network-and-bluetooth-controls).
- The owner can open both opt-in panels in a local Hyprland session to
  exercise a physical access point or Bluetooth peripheral.
  [Runtime commands](../visual/straight-bar/runtime-pilots.md#live-network-and-bluetooth-controls).
