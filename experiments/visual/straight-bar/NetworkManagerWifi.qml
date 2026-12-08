pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Networking

QtObject {
    id: wifi

    readonly property var deviceModel: Networking.devices
    readonly property var wifiDevices: deviceModel.values.filter(device => device.type === DeviceType.Wifi && device.nmManaged)
    readonly property var device: wifiDevices.find(device => device.connected) ?? wifiDevices[0] ?? null
    readonly property bool available: Networking.backend === NetworkBackendType.NetworkManager && device !== null
    readonly property bool hardwareEnabled: Networking.wifiHardwareEnabled
    readonly property bool enabled: available && hardwareEnabled && Networking.wifiEnabled
    readonly property bool writable: available && hardwareEnabled
    readonly property bool busy: operation.busy || pendingNetwork !== null
    readonly property string interfaceName: device?.name ?? ""
    readonly property var wired: deviceModel.values.filter(device => device.type === DeviceType.Wired && device.connected)
        .map(device => device.name)
    readonly property var networkModel: device?.networks
    readonly property var entries: (networkModel?.values ?? [])
        .filter(network => network.name !== "")
        .map(network => ({
            name: network.name,
            connected: network.connected,
            known: network.known,
            signal: Math.round(network.signalStrength * 100),
            password: [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security),
            supported: network.known || [WifiSecurityType.Open, WifiSecurityType.Owe,
                WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security),
            security: network.security === WifiSecurityType.Open ? qsTr("Aberta") : WifiSecurityType.toString(network.security)
        }))
        .sort((a, b) => b.signal - a.signal)

    property var pendingNetwork: null
    property var details: ({})
    property string message
    property string currentAction
    property string detailInterface
    property bool retryPassword
    property bool panelOpen
    signal hiddenConnected()

    // Quickshell exposes unconfigured access points while its scanner is active.
    readonly property Binding scanner: Binding {
        target: wifi.device
        property: "scannerEnabled"
        value: true
        when: wifi.panelOpen && wifi.enabled
    }

    readonly property WirelessRequest operation: WirelessRequest {
        onReceived: result => {
            if (result.error)
                wifi.message = wifi.errorMessage(result.error)
        }
        onFinished: success => {
            if (success && wifi.currentAction === "hidden")
                wifi.hiddenConnected()
            if (!success && !wifi.message)
                wifi.message = qsTr("Não foi possível concluir a operação.")
        }
    }

    readonly property WirelessRequest information: WirelessRequest {
        onReceived: result => {
            if (result.details && wifi.detailInterface === wifi.interfaceName && wifi.device?.connected)
                wifi.details = result.details
        }
    }

    readonly property Connections connectionResult: Connections {
        target: wifi.pendingNetwork
        function onConnectionFailed(reason) {
            wifi.retryPassword = reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout
            wifi.message = wifi.retryPassword ? qsTr("Falha na autenticação. Confira a senha.")
                : qsTr("Não foi possível conectar à rede.")
            wifi.pendingNetwork = null
        }
        function onConnectedChanged() {
            if (wifi.pendingNetwork?.connected)
                wifi.pendingNetwork = null
        }
    }

    readonly property Timer connectionTimeout: Timer {
        interval: 45000
        running: wifi.pendingNetwork !== null
        onTriggered: {
            wifi.pendingNetwork = null
            wifi.message = qsTr("Tempo de conexão esgotado.")
        }
    }

    onEntriesChanged: Qt.callLater(clearMissingNetwork)

    function clearMissingNetwork(): void {
        if (panelOpen && pendingNetwork && !networkModel?.values.includes(pendingNetwork)) {
            pendingNetwork = null
            message = qsTr("A rede saiu da lista durante a conexão.")
        }
    }

    function errorMessage(error: string): string {
        switch (error) {
        case "PermissionDenied":
        case "AccessDenied": return qsTr("O NetworkManager negou a operação.")
        case "invalid-ssid": return qsTr("O SSID precisa ter entre 1 e 32 bytes.")
        case "invalid-password": return qsTr("Use uma senha válida para a segurança selecionada.")
        case "activation-timeout": return qsTr("Tempo de conexão esgotado.")
        default: return qsTr("Não foi possível concluir a operação de Wi-Fi.")
        }
    }

    function run(action: string, properties: var): void {
        if (!writable || busy)
            return
        message = ""
        retryPassword = false
        currentAction = action
        operation.send(Object.assign({ service: "wifi", action, interface: interfaceName }, properties))
    }

    function setPower(value: bool): void { run("power", { enabled: value }) }
    function scan(): void { run("scan", {}) }
    function connectHidden(ssid: string, security: string, password: string): void {
        run("hidden", { ssid, security, password })
    }

    function connectNetwork(name: string, password: string): void {
        const network = networkModel?.values.find(entry => entry.name === name)
        if (!enabled || busy || !network)
            return
        message = ""
        retryPassword = false
        pendingNetwork = network
        if (password)
            network.connectWithPsk(password)
        else
            network.connect()
    }

    function disconnectNetwork(name: string): void {
        const network = networkModel?.values.find(entry => entry.name === name)
        if (!busy && network?.connected) {
            message = ""
            network.disconnect()
        }
    }

    function forgetNetwork(name: string): void {
        const network = networkModel?.values.find(entry => entry.name === name)
        if (!busy && network?.known) {
            message = ""
            network.forget()
        }
    }

    function refreshDetails(): void {
        details = {}
        if (device?.connected && !information.busy) {
            detailInterface = interfaceName
            information.send({ service: "wifi", action: "details", interface: interfaceName })
        }
    }
}
