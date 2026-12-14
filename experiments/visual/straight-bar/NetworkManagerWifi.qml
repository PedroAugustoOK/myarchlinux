pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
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
    readonly property bool scanning: operation.busy && currentAction === "scan"
    readonly property string interfaceName: device?.name ?? ""
    readonly property var connectivity: enabled && device?.connected ? observer.snapshots[interfaceName] ?? null : null
    readonly property bool checkingConnectivity: observer.requestId !== 0
    readonly property bool openingPortal: observer.portalPending
    readonly property var wired: deviceModel.values.filter(device => device.type === DeviceType.Wired && device.connected)
        .map(device => device.name)
    readonly property var networkModel: device?.networks
    readonly property var entries: (networkModel?.values ?? [])
        .filter(network => network.name !== "")
        .map(network => ({
            key: networkKey(network),
            name: network.name,
            connected: network.connected,
            known: network.known,
            signal: Math.round(network.signalStrength * 100),
            enterprise: isEnterprise(network),
            sae: network.security === WifiSecurityType.Sae,
            password: [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security),
            supported: canConnect(network),
            security: securityLabel(network.security)
        }))
        .sort((a, b) => b.signal - a.signal)

    property var pendingNetwork: null
    property string message
    property string currentAction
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

    readonly property Process connectivityObserver: Process {
        id: observer

        property var snapshots: ({})
        property int requestId: 0
        property bool portalPending: false
        command: ["/usr/bin/python3", Quickshell.shellDir + "/wifi_connectivity.py"]
        running: true
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => {
                const result = JSON.parse(line)
                if (result.connectivity !== undefined)
                    observer.snapshots = result.connectivity
                if (result.portalRequest !== undefined) {
                    observer.portalPending = false
                    if (result.portalRequest === wifi.connectivity?.id && result.portalUrl
                            && !Qt.openUrlExternally(result.portalUrl))
                        wifi.message = qsTr("Não foi possível abrir o navegador.")
                }
                if (result.probeFinished !== undefined) {
                    observer.requestId = 0
                    if (!result.success && result.probeFinished === wifi.connectivity?.id)
                        wifi.message = qsTr("Não foi possível verificar a conexão.")
                }
            }
        }
        onExited: {
            snapshots = ({})
            requestId = 0
            portalPending = false
        }
    }

    readonly property Connections connectionResult: Connections {
        target: wifi.pendingNetwork
        function onConnectionFailed(reason) {
            const authenticationFailed = reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout
            const institutional = wifi.pendingNetwork && wifi.isEnterprise(wifi.pendingNetwork)
            wifi.retryPassword = authenticationFailed && !institutional
            wifi.message = authenticationFailed && institutional ? qsTr("Falha na autenticação. Confira o perfil institucional.")
                : wifi.retryPassword ? qsTr("Falha na autenticação. Confira a senha.")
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

    function isEnterprise(network: var): bool {
        return [WifiSecurityType.WpaEap, WifiSecurityType.Wpa2Eap, WifiSecurityType.Wpa3SuiteB192,
            WifiSecurityType.DynamicWep, WifiSecurityType.Leap].includes(network.security)
    }

    function canConnect(network: var): bool {
        return network.known || [WifiSecurityType.Open, WifiSecurityType.Owe,
            WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security)
    }

    function securityLabel(security: int): string {
        switch (security) {
        case WifiSecurityType.Open: return qsTr("Aberta")
        case WifiSecurityType.Owe: return qsTr("Aberta com criptografia")
        case WifiSecurityType.WpaPsk: return "WPA Personal"
        case WifiSecurityType.Wpa2Psk: return "WPA2 Personal"
        case WifiSecurityType.Sae: return "WPA3 Personal"
        case WifiSecurityType.WpaEap: return "WPA Enterprise"
        case WifiSecurityType.Wpa2Eap: return "WPA2 Enterprise"
        case WifiSecurityType.Wpa3SuiteB192: return "WPA3 Enterprise"
        case WifiSecurityType.Unknown: return qsTr("Segurança desconhecida")
        default: return WifiSecurityType.toString(security)
        }
    }

    function networkKey(network: var): string {
        return JSON.stringify([interfaceName, network.name, network.security])
    }

    function networkForKey(key: string): var {
        const matches = networkModel?.values.filter(entry => networkKey(entry) === key) ?? []
        if (matches.length === 1)
            return matches[0]
        message = matches.length ? qsTr("Há mais de uma opção com o mesmo nome e segurança.")
            : qsTr("A rede não está mais disponível.")
        return null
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

    function openPortal(): void {
        if (!connectivity?.portalUrl || openingPortal || !observer.running)
            return
        message = ""
        observer.portalPending = true
        observer.write(JSON.stringify({ action: "portal", interface: interfaceName, id: connectivity.id }) + "\n")
    }

    function checkConnectivity(): void {
        if (!connectivity?.canCheck || checkingConnectivity || !observer.running)
            return
        message = ""
        observer.requestId = connectivity.id
        observer.write(JSON.stringify({ action: "check", interface: interfaceName, id: connectivity.id }) + "\n")
    }
    function connectHidden(ssid: string, security: string, password: string): void {
        run("hidden", { ssid, security, password })
    }

    function connectNetwork(key: string, password: string): void {
        if (!enabled || busy)
            return
        const network = networkForKey(key)
        if (!network || !canConnect(network))
            return
        message = ""
        retryPassword = false
        pendingNetwork = network
        if (password)
            network.connectWithPsk(password)
        else
            network.connect()
    }

    function disconnectNetwork(key: string): void {
        if (!enabled || busy)
            return
        const network = networkForKey(key)
        if (network?.connected) {
            message = ""
            network.disconnect()
        }
    }

    function forgetNetwork(key: string): void {
        if (!enabled || busy)
            return
        const network = networkForKey(key)
        if (network?.known) {
            message = ""
            network.forget()
        }
    }
}
