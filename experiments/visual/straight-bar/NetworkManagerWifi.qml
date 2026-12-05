pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Networking

QtObject {
    readonly property var deviceModel: Networking.devices
    readonly property var wifiDevices: deviceModel.values.filter(device => device.type === DeviceType.Wifi)
    readonly property var device: wifiDevices.find(device => device.connected) ?? wifiDevices[0] ?? null
    readonly property bool available: Networking.backend === NetworkBackendType.NetworkManager && device !== null
    readonly property bool hardwareEnabled: Networking.wifiHardwareEnabled
    readonly property bool enabled: available && hardwareEnabled && Networking.wifiEnabled
    readonly property string interfaceName: device?.name ?? ""
    readonly property var networkModel: device?.networks
    readonly property var entries: (networkModel?.values ?? [])
        .filter(network => network.name !== "")
        .map(network => ({
            name: network.name,
            connected: network.connected,
            known: network.known,
            signal: Math.round(network.signalStrength * 100),
            security: network.security === WifiSecurityType.Open ? qsTr("Aberta") : WifiSecurityType.toString(network.security)
        }))
        .sort((a, b) => b.signal - a.signal)
}
