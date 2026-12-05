# Wi-Fi and Bluetooth panel designs

Both panels use square corners, a fixed header and a separate surface under
their respective bar buttons. The layout is based on the supplied
[Wi-Fi and Bluetooth sketches](../README.md#wi-fi-and-bluetooth).

| Panel | Overview | Details | Radio off |
| --- | --- | --- | --- |
| Wi-Fi | [Connection summary and networks](wifi-overview.png) | [Connection metrics and DNS](wifi-details.png) | [Disabled state](wifi-off.png) |
| Bluetooth | [Device groups](bluetooth-overview.png) | [Device information](bluetooth-details.png) | [Disabled state](bluetooth-off.png) |

Wi-Fi shows the connected network's signal and frequency above the available
networks. Open the connected network for link speed, latency, packet loss and
the DNS selector. Use **Adicionar rede** to enter a sample network name.
Bluetooth gives connected devices and their battery values more emphasis.
**Tentar novamente** appears beside the failed device and simulates a
successful retry. Both panels include empty states and scroll beneath the
fixed header on shorter windows.

[Compare with the first design pass](https://github.com/PedroAugustoOK/myarchlinux/blob/4598070bf939b41ea805de96c7fe11faefc531ca/docs/visual/straight-bar/wireless/README.md).

Run `./experiments/visual/straight-bar/run.sh` from the repository root. Open
either panel and use `Tab` or `Shift+Tab` to move between controls, `Space` to
activate a focused button, and `Esc` to close the panel. The back arrow restores
focus to the row that opened the details when that row is still available.
**Esquecer** appears beside the primary action as a quieter text button. The
default preview uses in-memory sample data for all actions. The existing opt-in
service adapters display read-only status.

## Where to edit

- [WifiPanel.qml](../../../../experiments/visual/straight-bar/WifiPanel.qml)
  contains the sample networks, DNS options and Wi-Fi layouts.
- [BluetoothPanel.qml](../../../../experiments/visual/straight-bar/BluetoothPanel.qml)
  contains the sample devices, grouping and Bluetooth layouts.
- [RadioPanel.qml](../../../../experiments/visual/straight-bar/RadioPanel.qml)
  owns header, switch and scrolling behavior. [RadioRow.qml](../../../../experiments/visual/straight-bar/RadioRow.qml)
  defines the selectable list rows, and [RadioDetails.qml](../../../../experiments/visual/straight-bar/RadioDetails.qml)
  defines the label and value layout used in details.
