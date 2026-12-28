pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Bluetooth

QtObject {
    id: bluetooth

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool writable: available && adapter.state !== BluetoothAdapterState.Blocked
    readonly property bool powerStable: writable && adapter.state !== BluetoothAdapterState.Enabling
        && adapter.state !== BluetoothAdapterState.Disabling
    readonly property bool scanning: discovery.busy
    readonly property bool busy: operation.busy
    readonly property var deviceModel: adapter?.devices
    readonly property var entries: (deviceModel?.values ?? [])
        .map(device => ({
            id: device.dbusPath,
            name: device.name || device.address || qsTr("Dispositivo Bluetooth"),
            icon: device.icon,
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
    property bool restorePending: false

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
            bluetooth.queueRestore()
        }
    }

    readonly property Timer restoreDelay: Timer {
        interval: 500
        onTriggered: {
            if (bluetooth.restorePending && bluetooth.powerStable
                    && bluetooth.run("restore-power", {}))
                bluetooth.restorePending = false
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

    Component.onCompleted: adapterReady()
    onAdapterChanged: Qt.callLater(adapterReady)
    onPowerStableChanged: Qt.callLater(queueRestore)

    function adapterReady(): void {
        restorePending = available
        queueRestore()
    }

    function queueRestore(): void {
        if (restorePending && powerStable && !busy)
            restoreDelay.restart()
        else
            restoreDelay.stop()
    }

    function errorMessage(error: string): string {
        switch (error) {
        case "AuthenticationRejected":
        case "AuthenticationCanceled":
        case "AuthenticationFailed": return qsTr("O pareamento foi recusado ou a autenticação falhou.")
        case "AuthenticationTimeout": return qsTr("Tempo de pareamento esgotado.")
        case "NotReady": return qsTr("O adaptador Bluetooth não está pronto.")
        case "Blocked": return qsTr("O adaptador Bluetooth está bloqueado.")
        case "invalid-power-preferences": return qsTr("Não foi possível ler a preferência de Bluetooth.")
        case "power-unconfirmed": return qsTr("O Bluetooth não confirmou o novo estado.")
        case "power-save-failed": return qsTr("O Bluetooth mudou de estado, mas a preferência não pôde ser salva.")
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
        if (powerStable && run("power", { enabled: value })) {
            restorePending = false
            restoreDelay.stop()
        }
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
