pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Bluetooth

QtObject {
    id: bluetooth

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool writable: available
    readonly property bool scanning: discovery.busy
    readonly property bool busy: operation.busy
    readonly property var deviceModel: adapter?.devices
    readonly property var entries: (deviceModel?.values ?? [])
        .filter(device => device.connected || device.paired || device.bonded || device.deviceName)
        .map(device => ({
            id: device.dbusPath,
            name: device.name || qsTr("Dispositivo Bluetooth"),
            connected: device.connected,
            known: device.paired || device.bonded,
            blocked: device.blocked,
            trusted: device.trusted,
            battery: device.batteryAvailable ? Math.round(device.battery * 100) : undefined
        }))
        .sort((a, b) => a.name.localeCompare(b.name))

    property string message
    property string prompt
    property string code
    property string pairingDevice

    readonly property WirelessRequest operation: WirelessRequest {
        onReceived: result => {
            if (result.error) {
                bluetooth.message = bluetooth.errorMessage(result.error)
            } else if (result.prompt !== undefined) {
                bluetooth.prompt = result.prompt
                bluetooth.code = result.code ?? ""
            }
        }
        onFinished: success => {
            bluetooth.prompt = ""
            bluetooth.code = ""
            bluetooth.pairingDevice = ""
            if (!success && !bluetooth.message)
                bluetooth.message = qsTr("Não foi possível concluir a operação.")
        }
    }

    readonly property WirelessRequest discovery: WirelessRequest {
        onReceived: result => {
            if (result.error && bluetooth.enabled)
                bluetooth.message = bluetooth.errorMessage(result.error)
        }
    }

    onAvailableChanged: {
        if (!available)
            endDiscovery()
    }

    function errorMessage(error: string): string {
        switch (error) {
        case "AuthenticationRejected":
        case "AuthenticationCanceled":
        case "AuthenticationFailed": return qsTr("O pareamento foi recusado ou a autenticação falhou.")
        case "AuthenticationTimeout": return qsTr("Tempo de pareamento esgotado.")
        case "NotReady": return qsTr("O adaptador Bluetooth não está pronto.")
        case "NotAuthorized":
        case "AccessDenied": return qsTr("O BlueZ negou a operação.")
        default: return qsTr("Não foi possível concluir a operação Bluetooth.")
        }
    }

    function run(action: string, properties: var): bool {
        if (!adapter || busy)
            return false
        message = ""
        return operation.send(Object.assign({ service: "bluetooth", action, adapter: adapter.dbusPath }, properties))
    }

    function setPower(value: bool): void {
        if (!value)
            endDiscovery()
        run("power", { enabled: value })
    }

    function toggleDiscovery(): void {
        message = ""
        if (scanning)
            endDiscovery()
        else if (enabled)
            discovery.send({ service: "bluetooth", action: "scan", adapter: adapter.dbusPath })
    }

    function endDiscovery(): void {
        discovery.cancel()
    }

    function deviceAction(id: string, action: string): void {
        const entry = entries.find(device => device.id === id)
        if (!enabled || !entry || (entry.blocked && action !== "forget"))
            return
        if (run(action, { device: id }) && action === "pair")
            pairingDevice = id
    }

    function toggleTrust(id: string): void {
        const entry = entries.find(device => device.id === id)
        if (enabled && entry?.known)
            run("trust", { device: id, enabled: !entry.trusted })
    }

    function answer(accept: bool, pin: string): void {
        if (pairingDevice && prompt)
            operation.reply({ accept, code: pin })
    }

    function cancelPairing(): void {
        if (pairingDevice)
            operation.cancel()
    }
}
