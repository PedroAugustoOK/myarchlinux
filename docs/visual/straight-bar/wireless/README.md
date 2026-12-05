# Wi-Fi and Bluetooth panel designs

Both panels use square corners, a fixed header and a separate surface under
their respective bar buttons. The layout is based on the supplied
[Wi-Fi and Bluetooth sketches](../README.md#wi-fi-and-bluetooth).

| Panel | Overview | Details | Radio off |
| --- | --- | --- | --- |
| Wi-Fi | [Networks and DNS](wifi-overview.png) | [Connection information](wifi-details.png) | [Disabled state](wifi-off.png) |
| Bluetooth | [Device groups](bluetooth-overview.png) | [Device information](bluetooth-details.png) | [Disabled state](bluetooth-off.png) |

Wi-Fi shows the connected network, available networks, and a DNS provider
selector. Open a network for its details or use **Adicionar rede** to enter a
sample network name. Bluetooth groups connected, paired and available devices.
The samples cover battery status, a pending connection and a failed connection.
Both panels include empty states and adapt to shorter windows by scrolling
the body while keeping the header visible.

Run `./experiments/visual/straight-bar/run.sh` from the repository root. Open
either panel and use `Tab` or `Shift+Tab` to move between controls, `Space` to
activate a focused button, and `Esc` to close the panel. The back arrow returns
from details to the overview. The default preview uses in-memory sample data
for all actions. The existing opt-in service adapters display read-only status.

## Where to edit

- [WifiPanel.qml](../../../../experiments/visual/straight-bar/WifiPanel.qml)
  contains the sample networks, DNS options and Wi-Fi layouts.
- [BluetoothPanel.qml](../../../../experiments/visual/straight-bar/BluetoothPanel.qml)
  contains the sample devices, grouping and Bluetooth layouts.
- [RadioPanel.qml](../../../../experiments/visual/straight-bar/RadioPanel.qml)
  owns header, switch and scrolling behavior. [RadioRow.qml](../../../../experiments/visual/straight-bar/RadioRow.qml)
  defines the selectable list rows, and [RadioDetails.qml](../../../../experiments/visual/straight-bar/RadioDetails.qml)
  defines the label and value layout used in details.
