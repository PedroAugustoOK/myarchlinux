pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Bluetooth

QtObject {
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property var deviceModel: adapter?.devices
    readonly property var entries: (deviceModel?.values ?? [])
        .filter(device => device.connected || device.paired || device.bonded)
        .map(device => ({
            name: device.name || qsTr("Dispositivo Bluetooth"),
            connected: device.connected
        }))
        .sort((a, b) => a.name.localeCompare(b.name))
}
