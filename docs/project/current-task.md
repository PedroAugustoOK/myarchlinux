# Active development round

- **Round** `myarch-network-and-bluetooth-controls`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `712b1ca69e4f45f6768bd182ced15ab1cd547547`
- **Work branch** `main`
- **Delivery** Functional NetworkManager and BlueZ controls in the independent straight-bar panels.
- **Next actor and action** Codex implements and verifies the two opt-in runtime adapters.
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
