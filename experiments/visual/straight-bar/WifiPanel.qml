pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

RadioPanel {
    id: wifi

    objectName: "wifiPanel"
    readonly property int networkRowHeight: width < preferredWidth
        ? ShellStyle.compactResultRowHeight : ShellStyle.resultRowHeight
    radioName: "Wi-Fi"
    title: addingNetwork ? qsTr("Rede oculta") : institutionalHelp ? qsTr("Wi-Fi institucional")
        : selectedNetwork ? displayName(selectedNetwork) : radioName
    subtitle: selectedNetwork ? networkDescription(selectedEntry)
        : !showBack && (networkStatus?.wired?.length ?? 0) > 0 ? qsTr("Ethernet conectada") : ""
    glyph: Icons.wifi
    disabledGlyph: "\ue648"
    disabledTitle: networkStatus && !networkStatus.available ? qsTr("Wi-Fi indisponível") : qsTr("Wi-Fi desativado")
    disabledMessage: !networkStatus ? qsTr("Ative para buscar redes disponíveis.")
        : backendLoadFailed ? qsTr("Integração com NetworkManager indisponível.")
        : !networkStatus.available ? qsTr("Nenhum adaptador disponível.")
        : !networkStatus.hardwareEnabled ? qsTr("Bloqueio de hardware ativo.")
        : qsTr("O rádio está desligado.")
    radioEnabled: networkStatus ? networkStatus.enabled : true
    radioWritable: !networkStatus || (liveControls && !busy)
    statusMessage: networkStatus?.retryPassword && passwordAttemptNetwork === selectedKey && enteringPassword
        ? "" : networkStatus?.message || notice
    onPowerRequested: value => {
        if (networkStatus)
            networkStatus.setPower(value)
        else
            radioEnabled = value
    }
    showBack: addingNetwork || institutionalHelp || selectedNetwork !== ""

    property var networkStatus: null
    property bool backendLoadFailed: false
    property bool addingNetwork: false
    property bool institutionalHelp: false
    property bool enteringPassword: false
    property string passwordAttemptNetwork: ""
    property bool passwordErrorAcknowledged: false
    readonly property bool passwordError: !!networkStatus?.retryPassword && enteringPassword
        && passwordAttemptNetwork === selectedKey && !passwordErrorAcknowledged
    property bool confirmingForget: false
    property bool showDemoDiagnostics: false
    readonly property bool liveControls: networkStatus?.writable === true
    readonly property bool busy: networkStatus?.busy ?? false
    property string selectedNetwork
    property string selectionKey
    property string demoConnection: "Rede Demo 5G"
    property bool demoPortalOpened: false
    property bool demoPortalComplete: false
    property string dnsProvider: "DHCP"
    property string notice
    signal overviewFocusRequested(string key, bool fromAddForm, bool fromInstitutionalHelp)
    signal forgetFocusRequested(bool confirmation)
    signal hiddenFocusRequested()
    signal passwordFocusRequested()
    signal passwordClearRequested()
    ListModel { id: nearbyRows }
    property var demoNetworks: [
        { name: "Rede Demo 5G", known: true, signal: 96, security: "WPA3-Personal" },
        { name: "Rede Demo 2,4G", known: true, signal: 75, security: "WPA2-Personal" },
        { name: "Estúdio Demo", signal: 68, security: "WPA2-Personal" },
        { name: "Visitantes Demo", signal: 61, security: "Aberta" },
        { name: "eduroam", signal: 48, enterprise: true, supported: false, security: "WPA2 Enterprise" }
    ]

    readonly property var entries: networkStatus ? networkStatus.entries : demoNetworks
    readonly property var currentEntry: (networkStatus ? entries.find(entry => entry.connected)
        : entries.find(entry => entry.name === demoConnection)) ?? null
    readonly property string connectedNetwork: currentEntry?.name ?? ""
    readonly property string featuredNetwork: selectedNetwork || connectedNetwork
    readonly property string selectedKey: selectionKey || selectedNetwork
    readonly property var selectedEntry: selectedNetwork ? entries.find(entry => keyFor(entry) === selectedKey) ?? null : currentEntry
    readonly property bool featuredConnected: selectedEntry !== null && currentEntry !== null
        && keyFor(selectedEntry) === keyFor(currentEntry)
    readonly property var connectivity: networkStatus ? networkStatus.connectivity ?? null
        : connectedNetwork === "Visitantes Demo" && !demoPortalComplete
            ? { state: "portal", portalUrl: "preview", canCheck: demoPortalOpened, families: { "4": "portal" } } : null
    readonly property bool portalRequired: ["portal", "partial-portal"].includes(connectivity?.state)
    readonly property string connectivityStatus: connectionLabel(connectivity?.state ?? "")
    readonly property var networks: entries.filter(entry => keyFor(entry) !== keyFor(currentEntry))
    readonly property string connectionSummary: !networkStatus && demoConnection === "Rede Demo 5G"
        ? qsTr("Conectado · 96% · 5 GHz")
        : Number.isFinite(currentEntry?.signal) ? qsTr("Conectado · %1%").arg(currentEntry.signal) : qsTr("Conectado")

    onBackRequested: confirmingForget ? confirmForget(false) : showOverview()
    onAboutToShow: {
        selectedNetwork = ""
        selectionKey = ""
        addingNetwork = false
        institutionalHelp = false
        confirmingForget = false
        notice = ""
        resetScroll()
    }

    onNetworksChanged: syncNearbyRows()
    Component.onCompleted: syncNearbyRows()

    function syncNearbyRows(): void {
        const keys = Array.from(new Set(networks.map(entry => keyFor(entry))))
        for (let index = 0; index < keys.length; index++) {
            let previous = index
            while (previous < nearbyRows.count && nearbyRows.get(previous).networkKey !== keys[index])
                previous++
            if (previous === nearbyRows.count)
                nearbyRows.insert(index, { networkKey: keys[index] })
            else if (previous !== index)
                nearbyRows.move(previous, index, 1)
        }
        if (nearbyRows.count > keys.length)
            nearbyRows.remove(keys.length, nearbyRows.count - keys.length)
    }
    onClosed: {
        enteringPassword = false
        confirmingForget = false
        showDemoDiagnostics = false
    }
    onOpened: if (!connectedNetwork || !radioEnabled) focusHeader()
    onRadioEnabledChanged: {
        if (!radioEnabled) {
            selectedNetwork = ""
            selectionKey = ""
            addingNetwork = false
            institutionalHelp = false
            notice = ""
        }
    }

    Connections {
        target: wifi.networkStatus

        ignoreUnknownSignals: true
        function onHiddenConnected() { wifi.showOverview() }
        function onRetryPasswordChanged() {
            if (wifi.selectedEntry?.password && wifi.networkStatus.retryPassword
                    && wifi.passwordAttemptNetwork === wifi.selectedKey) {
                wifi.passwordErrorAcknowledged = false
                wifi.enteringPassword = true
                wifi.passwordClearRequested()
                Qt.callLater(() => wifi.passwordFocusRequested())
            }
        }
        function onEntriesChanged() {
            const entry = wifi.networkStatus.entries.find(item => wifi.keyFor(item) === wifi.selectedKey)
            if (wifi.selectedNetwork && !entry)
                wifi.showOverview()
            else if (wifi.enteringPassword && entry?.connected) {
                wifi.enteringPassword = false
                wifi.passwordAttemptNetwork = ""
            }
        }
    }

    function showOverview() {
        const previousNetwork = selectedKey
        const fromAddForm = addingNetwork
        const fromInstitutionalHelp = institutionalHelp
        selectedNetwork = ""
        selectionKey = ""
        addingNetwork = false
        institutionalHelp = false
        enteringPassword = false
        passwordAttemptNetwork = ""
        passwordErrorAcknowledged = false
        confirmingForget = false
        resetScroll()
        // Let the overview rows become visible before restoring focus.
        Qt.callLater(() => {
            if (!wifi.visible || wifi.showBack)
                return
            wifi.focusHeader()
            wifi.overviewFocusRequested(previousNetwork, fromAddForm, fromInstitutionalHelp)
        })
    }

    function showNetwork(name, key = "") {
        selectionKey = key
        selectedNetwork = name
        showDemoDiagnostics = false
        enteringPassword = !!networkStatus && !!selectedEntry?.password && !selectedEntry?.known
        passwordAttemptNetwork = ""
        passwordErrorAcknowledged = false
        confirmingForget = false
        notice = ""
        resetScroll()
        if (enteringPassword)
            Qt.callLater(() => wifi.passwordFocusRequested())
        else
            focusHeader()
    }

    function keyFor(entry: var): string { return entry?.key ?? entry?.name ?? "" }

    function displayName(name: string): string {
        return name.replace(/[\x00-\x1f\x7f-\x9f\u061c\u200e\u200f\u2028-\u202e\u2066-\u2069]/g, "\ufffd")
    }

    function networkDescription(entry: var): string {
        if (!entry)
            return ""
        if (entry.enterprise)
            return entry.known ? qsTr("Institucional · salva") : qsTr("Institucional")
        return entry.known ? qsTr("Salva · %1").arg(entry.security) : entry.security ?? ""
    }

    function connectionLabel(state: string): string {
        switch (state) {
        case "disabled": return qsTr("Verificação de internet desativada")
        case "unavailable": return qsTr("Verificação de internet indisponível")
        case "portal": return qsTr("Login necessário")
        case "partial-portal": return qsTr("Login necessário em parte da rede")
        case "limited": return qsTr("Acesso limitado")
        case "checking": return qsTr("Verificando o acesso")
        case "partial": return qsTr("Internet disponível em apenas uma família IP")
        case "none": return qsTr("Sem acesso à internet")
        case "local": return qsTr("Apenas rede local")
        case "configuring": return qsTr("Configurando endereço")
        case "unknown": return qsTr("Acesso à internet ainda não confirmado")
        case "full": return qsTr("Internet disponível")
        default: return ""
        }
    }

    function networkFacts(): var {
        if (networkStatus) {
            const facts = []
            if (selectedEntry?.enterprise)
                facts.push([qsTr("Segurança"), selectedEntry.security])
            if (Number.isFinite(selectedEntry?.signal))
                facts.push([qsTr("Sinal"), selectedEntry.signal + "%"])
            if (featuredConnected && networkStatus.interfaceName)
                facts.push([qsTr("Interface"), networkStatus.interfaceName])
            const details = connectivity?.details
            if (featuredConnected && details) {
                for (const [label, value] of [[qsTr("IPv4"), details.ip4], [qsTr("IPv6"), details.ip6],
                    [qsTr("Gateway IPv4"), details.gateway4], [qsTr("Gateway IPv6"), details.gateway6],
                    [qsTr("DNS IPv4"), details.dns4], [qsTr("DNS IPv6"), details.dns6]]) {
                    if (value)
                        facts.push([label, value])
                }
            }
            if (featuredConnected) {
                for (const family of ["4", "6"]) {
                    const label = connectionLabel(connectivity?.families?.[family] ?? "")
                    if (label)
                        facts.push([qsTr("Acesso IPv%1").arg(family), label])
                }
            }
            return facts
        }

        if (!featuredConnected) {
            return Number.isFinite(selectedEntry?.signal) ? [[qsTr("Sinal"), selectedEntry.signal + "%"]] : []
        }

        return [[qsTr("Sinal"), selectedEntry.signal + "%"], [qsTr("IPv4"), "192.0.2.42"],
                [qsTr("Gateway IPv4"), "192.0.2.1"]]
    }

    function byteLength(value: string): int {
        try { return encodeURIComponent(value).replace(/%[\dA-F]{2}/gi, "x").length }
        catch (error) { return 0 }
    }

    function validPassword(value: string, allowHex: bool): bool {
        const bytes = byteLength(value)
        return !value.includes("\0") && (bytes >= 8 && bytes <= 63 || allowHex && /^[\da-f]{64}$/i.test(value))
    }

    function submitPassword(password: string): void {
        if (liveControls && !busy && enteringPassword && validPassword(password, !selectedEntry?.sae)) {
            passwordAttemptNetwork = selectedKey
            passwordErrorAcknowledged = false
            networkStatus.connectNetwork(selectedKey, password)
            passwordClearRequested()
        }
    }

    function connectHidden(ssid: string, security: string, password: string): void {
        const needsPassword = security === "wpa-psk" || security === "sae"
        const length = byteLength(ssid)
        if (liveControls && !busy && length > 0 && length <= 32 && !ssid.includes("\0")
                && (!needsPassword || validPassword(password, security === "wpa-psk")))
            networkStatus.connectHidden(ssid, security, needsPassword ? password : "")
    }

    function requestPortal(): void {
        if (networkStatus)
            networkStatus.openPortal()
        else
            demoPortalOpened = true
    }

    function recheck(): void {
        if (networkStatus)
            networkStatus.checkConnectivity()
        else
            demoPortalComplete = true
    }

    function openEduroam(): void {
        if (!Qt.openUrlExternally("https://cat.eduroam.org/"))
            notice = qsTr("Abra cat.eduroam.org no navegador.")
    }

    function confirmForget(confirmation: bool): void {
        confirmingForget = confirmation
        if (selectedNetwork)
            Qt.callLater(() => forgetFocusRequested(confirmation))
    }

    function rememberNetwork(name: string) {
        const trimmedName = name.trim()
        if (!trimmedName || demoNetworks.some(entry => entry.name === trimmedName))
            return
        demoNetworks = demoNetworks.concat({ name: trimmedName, known: true, security: qsTr("Aberta") })
        showOverview()
        notice = qsTr("Rede adicionada à prévia.")
    }

    Shortcut {
        sequence: "Alt+Left"
        enabled: wifi.opened && wifi.showBack
        onActivated: wifi.confirmingForget ? wifi.confirmForget(false) : wifi.showOverview()
    }

    Shortcut {
        sequence: "Ctrl+D"
        enabled: wifi.opened && !wifi.networkStatus && wifi.featuredConnected && wifi.showBack
        onActivated: wifi.showDemoDiagnostics = !wifi.showDemoDiagnostics
    }

    footer: ColumnLayout {
        spacing: ShellStyle.rowGap
        Divider {}

        RowLayout {
            Layout.fillWidth: true
            spacing: ShellStyle.rowGap

            PanelButton {
                id: addNetworkButton
                objectName: "wifiAddNetwork"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 1
                visible: !wifi.networkStatus || wifi.liveControls
                enabled: !wifi.busy
                text: qsTr("Rede oculta")
                trailing: "+"
                onClicked: {
                    wifi.notice = ""
                    wifi.addingNetwork = true
                    wifi.resetScroll()
                    wifi.hiddenFocusRequested()
                }

                Connections {
                    target: wifi
                    function onOverviewFocusRequested(key, fromAddForm, fromInstitutionalHelp) {
                        if (fromAddForm && addNetworkButton.visible)
                            addNetworkButton.forceActiveFocus()
                    }
                }
            }
            PanelButton {
                id: institutionalButton
                objectName: "wifiInstitutionalHelp"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 1
                text: qsTr("Institucional")
                Accessible.name: qsTr("Wi-Fi institucional")
                onClicked: {
                    wifi.notice = ""
                    wifi.institutionalHelp = true
                    wifi.resetScroll()
                    wifi.focusHeader()
                }
                Connections {
                    target: wifi
                    function onOverviewFocusRequested(key, fromAddForm, fromInstitutionalHelp) {
                        if (fromInstitutionalHelp)
                            institutionalButton.forceActiveFocus()
                    }
                }
            }
        }
    }

    body: ColumnLayout {
        spacing: ShellStyle.inlineGap

        PanelButton {
            id: connectedRow
            objectName: "wifiConnection"
            Layout.fillWidth: true
            Layout.preferredHeight: wifi.networkRowHeight
            visible: !wifi.showBack && wifi.connectedNetwork !== ""
            text: wifi.displayName(wifi.connectedNetwork)
            detail: wifi.connectivityStatus && wifi.connectivity?.state !== "full" ? wifi.connectivityStatus : wifi.connectionSummary
            detailColor: wifi.foreground
            glyph: Icons.wifi
            trailing: "›"
            selected: true
            emphasizeSelection: true
            Accessible.description: detail + ". " + qsTr("Abrir detalhes da conexão")
            onClicked: wifi.showNetwork(wifi.connectedNetwork, wifi.keyFor(wifi.currentEntry))

            Connections {
                target: wifi
                function onOpened() {
                    if (connectedRow.visible && !wifi.connectivity?.portalUrl)
                        connectedRow.forceActiveFocus()
                }
                function onOverviewFocusRequested(key, fromAddForm, fromInstitutionalHelp) {
                    if (connectedRow.visible && key === wifi.keyFor(wifi.currentEntry) && !wifi.connectivity?.portalUrl)
                        connectedRow.forceActiveFocus()
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: wifi.featuredConnected && !wifi.addingNetwork && !wifi.institutionalHelp
                     && (wifi.portalRequired || wifi.selectedNetwork !== "")
            spacing: ShellStyle.rowGap

            SecondaryLabel {
                visible: wifi.selectedNetwork !== ""
                text: wifi.connectivityStatus || wifi.connectionSummary
                color: wifi.portalRequired ? DesktopTheme.colors.warning : wifi.muted
            }

            PanelButton {
                id: portalButton
                objectName: "wifiOpenPortal"
                Layout.fillWidth: true
                visible: !!wifi.connectivity?.portalUrl
                enabled: wifi.networkStatus?.openingPortal !== true
                text: enabled ? qsTr("Abrir portal de acesso") : qsTr("Abrindo portal…")
                fill: wifi.accent
                textColor: DesktopTheme.colors.frame
                trailing: "↗"
                trailingColor: textColor
                onClicked: wifi.requestPortal()
                Connections {
                    target: wifi
                    function onOpened() {
                        if (portalButton.visible && !wifi.showBack)
                            portalButton.forceActiveFocus()
                    }
                    function onOverviewFocusRequested(key, fromAddForm, fromInstitutionalHelp) {
                        if (portalButton.visible && key === wifi.keyFor(wifi.currentEntry))
                            portalButton.forceActiveFocus()
                    }
                }
            }
            SecondaryLabel {
                visible: wifi.portalRequired && !portalButton.visible
                text: qsTr("Abra o navegador para acessar a página de login da rede.")
            }
            PanelButton {
                objectName: "wifiCheckConnectivity"
                Layout.fillWidth: true
                visible: wifi.connectivity?.canCheck === true
                enabled: wifi.networkStatus?.checkingConnectivity !== true
                text: !wifi.networkStatus ? qsTr("Simular login concluído")
                    : enabled ? qsTr("Verificar acesso à internet") : qsTr("Verificando acesso…")
                onClicked: wifi.recheck()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: !wifi.showBack
            spacing: ShellStyle.rowGap

            Divider {}

            RowLayout {
                Layout.fillWidth: true
                SectionLabel {
                    text: wifi.networkStatus?.scanning ? qsTr("Buscando redes…") : qsTr("Redes próximas")
                }
                PanelButton {
                    objectName: "wifiScan"
                    visible: !wifi.networkStatus || wifi.liveControls
                    enabled: !wifi.busy
                    text: ""
                    Accessible.name: wifi.networkStatus?.scanning ? qsTr("Buscando redes") : qsTr("Atualizar redes")
                    Layout.preferredWidth: 36
                    Layout.preferredHeight: 30
                    glyph: Icons.update
                    Keys.onDownPressed: event => {
                        const first = nearbyRepeater.itemAt(0)
                        event.accepted = first !== null
                        if (first)
                            first.forceActiveFocus()
                    }
                    onClicked: {
                        wifi.notice = ""
                        if (wifi.networkStatus)
                            wifi.networkStatus.scan()
                        else
                            wifi.notice = qsTr("Busca concluída na prévia.")
                    }
                }
            }

            Repeater {
                id: nearbyRepeater
                model: nearbyRows
                PanelButton {
                    id: networkRow
                    required property int index
                    required property string networkKey
                    readonly property var entry: wifi.networks.find(item => wifi.keyFor(item) === networkKey)
                    objectName: "wifiNetwork-" + (entry?.name ?? "")
                    Layout.fillWidth: true
                    Layout.preferredHeight: wifi.networkRowHeight
                    visible: !!entry
                    text: wifi.displayName(entry?.name ?? "")
                    detail: wifi.networkDescription(entry)
                    glyph: entry?.security === qsTr("Aberta") ? Icons.wifi : Icons.lock
                    trailing: Number.isFinite(entry?.signal) ? entry.signal + "%" : ""
                    trailingColor: wifi.muted
                    trailingPixelSize: ShellStyle.captionSize
                    Accessible.description: [detail, trailing].filter(Boolean).join(". ")
                    onClicked: if (entry) wifi.showNetwork(entry.name, networkKey)
                    Keys.onUpPressed: event => event.accepted = focusAdjacent(-1)
                    Keys.onDownPressed: event => event.accepted = focusAdjacent(1)

                    function focusAdjacent(offset: int): bool {
                        const next = nearbyRepeater.itemAt(index + offset)
                        if (!next)
                            return false
                        next.forceActiveFocus()
                        return true
                    }

                    Connections {
                        target: wifi
                        function onOverviewFocusRequested(key, fromAddForm, fromInstitutionalHelp) {
                            if (key === networkRow.networkKey)
                                networkRow.forceActiveFocus()
                        }
                    }
                }
            }

            SecondaryLabel {
                visible: wifi.networks.length === 0 && !wifi.networkStatus?.scanning
                text: qsTr("Nenhuma outra rede encontrada.")
            }
        }

        ColumnLayout {
            objectName: "wifiDetails"
            Layout.fillWidth: true
            visible: wifi.selectedNetwork !== ""
            spacing: ShellStyle.inlineGap

            InstitutionalInstructions {
                visible: wifi.selectedEntry?.enterprise === true && !wifi.selectedEntry.known
            }
            SecondaryLabel {
                visible: wifi.selectedEntry?.supported === false && !wifi.selectedEntry.enterprise
                text: qsTr("Esta rede requer um perfil no NetworkManager.")
            }

            PasswordField {
                id: passwordField
                objectName: "wifiPassword"
                visible: wifi.enteringPassword
                enabled: wifi.liveControls && !wifi.busy
                allowsHex: !wifi.selectedEntry?.sae
                error: wifi.passwordError
                placeholderText: error ? qsTr("Confira a senha. Tente novamente.") : qsTr("Senha da rede")
                onTextEdited: wifi.passwordErrorAcknowledged = true
                Connections {
                    target: wifi
                    function onPasswordFocusRequested() { if (passwordField.visible && passwordField.enabled) passwordField.focusInput() }
                    function onPasswordClearRequested() { passwordField.clearSecret() }
                }
                onAccepted: wifi.submitPassword(secret)
            }

            RowLayout {
                Layout.fillWidth: true
                visible: !wifi.confirmingForget && (!wifi.networkStatus || wifi.liveControls)
                spacing: ShellStyle.rowGap

                PanelButton {
                    objectName: "wifiNetworkAction"
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    visible: wifi.featuredConnected || wifi.selectedEntry?.supported !== false
                    enabled: !wifi.busy && (!wifi.enteringPassword || passwordField.acceptable)
                    text: wifi.featuredConnected ? qsTr("Desconectar") : wifi.busy ? qsTr("Conectando…") : qsTr("Conectar")
                    fill: wifi.featuredConnected ? wifi.raised : wifi.accent
                    textColor: wifi.featuredConnected ? wifi.foreground : DesktopTheme.colors.frame
                    textAlignment: Text.AlignHCenter
                    Accessible.description: !enabled && wifi.enteringPassword && !wifi.busy ? qsTr("Informe uma senha válida.") : ""
                    onClicked: {
                        if (!wifi.networkStatus) {
                            wifi.demoConnection = wifi.featuredConnected ? "" : wifi.selectedNetwork
                            wifi.demoPortalOpened = false
                            wifi.demoPortalComplete = false
                            wifi.showOverview()
                        } else if (wifi.featuredConnected) {
                            wifi.networkStatus.disconnectNetwork(wifi.selectedKey)
                        } else if (wifi.enteringPassword) {
                            wifi.submitPassword(passwordField.secret)
                        } else {
                            wifi.passwordAttemptNetwork = wifi.selectedKey
                            wifi.passwordErrorAcknowledged = false
                            wifi.networkStatus.connectNetwork(wifi.selectedKey, "")
                        }
                    }
                }
                PanelButton {
                    id: forgetButton
                    objectName: "wifiForget"
                    visible: !wifi.enteringPassword && wifi.selectedEntry?.known === true
                    enabled: !wifi.busy
                    text: qsTr("Esquecer")
                    onClicked: wifi.confirmForget(true)
                    Connections {
                        target: wifi
                        function onForgetFocusRequested(confirmation) {
                            if (!confirmation && forgetButton.visible)
                                forgetButton.forceActiveFocus()
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: wifi.confirmingForget
                spacing: ShellStyle.rowGap
                SecondaryLabel {
                    text: wifi.featuredConnected ? qsTr("Remover o perfil e desconectar desta rede?") : qsTr("Remover o perfil salvo desta rede?")
                }
                RowLayout {
                    Layout.fillWidth: true
                    PanelButton {
                        id: keepButton
                        objectName: "wifiKeepProfile"
                        Layout.fillWidth: true
                        text: qsTr("Manter perfil")
                        onClicked: wifi.confirmForget(false)
                        Connections {
                            target: wifi
                            function onForgetFocusRequested(confirmation) {
                                if (confirmation && keepButton.visible)
                                    keepButton.forceActiveFocus()
                            }
                        }
                    }
                    PanelButton {
                        objectName: "wifiConfirmForget"
                        Layout.fillWidth: true
                        text: qsTr("Remover perfil")
                        textColor: DesktopTheme.colors.error
                        enabled: !wifi.busy && (!wifi.networkStatus || wifi.liveControls) && wifi.selectedEntry?.known === true
                        onClicked: {
                            if (wifi.networkStatus)
                                wifi.networkStatus.forgetNetwork(wifi.selectedKey)
                            else {
                                if (wifi.featuredConnected)
                                    wifi.demoConnection = ""
                                wifi.demoNetworks = wifi.demoNetworks.filter(entry => entry.name !== wifi.selectedNetwork)
                            }
                            wifi.showOverview()
                        }
                    }
                }
            }

            Facts {
                entries: wifi.selectedNetwork && wifi.selectedEntry ? wifi.networkFacts() : []
                visible: !wifi.enteringPassword && !wifi.confirmingForget && entries.length > 0
            }

            Facts {
                objectName: "wifiLinkMetrics"
                visible: !wifi.networkStatus && wifi.featuredConnected && wifi.showDemoDiagnostics
                entries: [[qsTr("Velocidade do link"), "866 Mb/s"], [qsTr("Ping"), "18 ms"], [qsTr("Perda"), "0%"]]
            }

            PanelPicker {
                objectName: "wifiDnsOptions"
                visible: !wifi.networkStatus && wifi.featuredConnected && wifi.showDemoDiagnostics
                fontFamily: wifi.fontFamily
                Accessible.name: qsTr("Provedor DNS de demonstração")
                model: ["DHCP", "Cloudflare", "Google", "Manual"]
                onActivated: wifi.dnsProvider = currentText
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            id: hiddenForm
            visible: wifi.addingNetwork
            spacing: ShellStyle.inlineGap

            readonly property var securityValues: ["wpa-psk", "sae", "open", "owe"]
            readonly property string security: securityValues[hiddenSecurity.currentIndex] ?? ""
            readonly property bool validName: wifi.byteLength(networkName.text) > 0 && wifi.byteLength(networkName.text) <= 32
                && !networkName.text.includes("\0")
            readonly property bool ready: validName && !wifi.busy && (!hiddenPassword.visible || hiddenPassword.acceptable)

            function submit() {
                if (wifi.networkStatus) {
                    if (!ready || !wifi.liveControls)
                        return
                    wifi.connectHidden(networkName.text, security, hiddenPassword.secret)
                    hiddenPassword.clearSecret()
                } else if (ready) {
                    wifi.rememberNetwork(networkName.text)
                }
            }

            onVisibleChanged: {
                if (!visible) {
                    networkName.clear()
                    hiddenSecurity.currentIndex = 0
                    hiddenPassword.clearSecret()
                }
            }

            Connections {
                target: wifi
                function onHiddenFocusRequested() {
                    if (hiddenForm.visible)
                        networkName.forceActiveFocus()
                }
            }

            TextField {
                id: networkName
                objectName: "wifiNetworkName"
                Layout.fillWidth: true
                enabled: !wifi.busy
                Accessible.name: qsTr("Nome da rede")
                placeholderText: qsTr("Nome exato da rede (SSID)")
                maximumLength: 32
                color: wifi.foreground
                placeholderTextColor: wifi.muted
                font.family: wifi.fontFamily
                font.pixelSize: ShellStyle.textSize
                implicitHeight: 38
                leftPadding: ShellStyle.rowInset
                onAccepted: {
                    if (hiddenForm.validName && !hiddenForm.ready && hiddenPassword.visible)
                        hiddenPassword.focusInput()
                    else
                        hiddenForm.submit()
                }
                background: Rectangle {
                    color: wifi.raised
                    border.width: networkName.activeFocus ? 2 : 1
                    border.color: networkName.activeFocus ? wifi.accent : DesktopTheme.colors.border
                }
            }
            SecondaryLabel {
                visible: networkName.text !== "" && !hiddenForm.validName
                text: qsTr("O nome precisa ter até 32 bytes.")
                color: DesktopTheme.colors.error
            }
            PanelPicker {
                id: hiddenSecurity
                objectName: "wifiHiddenSecurity"
                visible: !!wifi.networkStatus
                enabled: !wifi.busy
                fontFamily: wifi.fontFamily
                filled: true
                Accessible.name: qsTr("Segurança da rede oculta")
                model: ["WPA/WPA2 Personal", "WPA3 Personal", qsTr("Aberta"), qsTr("Aberta com criptografia (OWE)")]
                onCurrentIndexChanged: if (hiddenPassword) hiddenPassword.clearSecret()
            }
            PasswordField {
                id: hiddenPassword
                objectName: "wifiHiddenPassword"
                visible: !!wifi.networkStatus && ["wpa-psk", "sae"].includes(hiddenForm.security)
                enabled: !wifi.busy
                allowsHex: hiddenForm.security === "wpa-psk"
                onAccepted: hiddenForm.submit()
            }
            PanelButton {
                objectName: "wifiHiddenConnect"
                Layout.fillWidth: true
                enabled: hiddenForm.ready && (wifi.networkStatus ? wifi.liveControls
                    : !!networkName.text.trim() && !wifi.demoNetworks.some(entry => entry.name === networkName.text.trim()))
                text: wifi.busy ? qsTr("Conectando…") : wifi.networkStatus ? qsTr("Conectar") : qsTr("Adicionar à prévia")
                fill: wifi.accent
                textColor: DesktopTheme.colors.frame
                textAlignment: Text.AlignHCenter
                onClicked: hiddenForm.submit()
            }
        }

        InstitutionalInstructions {
            visible: wifi.institutionalHelp
            actionObjectName: "wifiOpenEduroamGuide"
        }
    }

    component PasswordField: TextField {
        id: input
        property bool error: false
        property bool allowsHex: true
        property bool revealSecret: false
        readonly property string secret: text
        readonly property bool acceptable: wifi.validPassword(text, allowsHex)
        Layout.fillWidth: true
        echoMode: revealSecret ? TextInput.Normal : TextInput.Password
        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
        Accessible.name: qsTr("Senha da rede")
        Accessible.description: error ? qsTr("Falha de autenticação. Confira a senha.") : ""
        placeholderText: qsTr("Senha da rede")
        color: wifi.foreground
        placeholderTextColor: error ? DesktopTheme.colors.error : wifi.muted
        font.family: wifi.fontFamily
        font.pixelSize: 13
        implicitHeight: 38
        leftPadding: 10
        maximumLength: 64
        rightPadding: 42
        background: Rectangle {
            color: DesktopTheme.colors.raised
            border.color: input.error ? DesktopTheme.colors.error : input.activeFocus ? wifi.accent : DesktopTheme.colors.border
            border.width: input.error || input.activeFocus ? 2 : 1
        }
        ToolButton {
            objectName: input.objectName + "Reveal"
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 36; height: parent.height
            enabled: input.enabled
            Accessible.name: input.revealSecret ? qsTr("Ocultar senha") : qsTr("Mostrar senha")
            contentItem: Canvas {
                id: eye
                implicitWidth: 20; implicitHeight: 20
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()
                    const x = width / 2, y = height / 2
                    ctx.strokeStyle = wifi.muted
                    ctx.lineWidth = 1.5
                    ctx.beginPath()
                    ctx.moveTo(x - 8, y)
                    ctx.quadraticCurveTo(x, y - 8, x + 8, y)
                    ctx.quadraticCurveTo(x, y + 8, x - 8, y)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.arc(x, y, 2.5, 0, Math.PI * 2)
                    ctx.stroke()
                    if (input.revealSecret) {
                        ctx.beginPath(); ctx.moveTo(x - 7, y + 7); ctx.lineTo(x + 7, y - 7); ctx.stroke()
                    }
                }
                Connections { target: input; function onRevealSecretChanged() { eye.requestPaint() } }
            }
            onClicked: { input.revealSecret = !input.revealSecret; input.forceActiveFocus() }
            Keys.onReturnPressed: click()
            Keys.onEnterPressed: click()
        }
        onVisibleChanged: {
            if (!visible)
                clearSecret()
        }

        function clearSecret() { clear(); revealSecret = false }
        function focusInput() { forceActiveFocus() }
    }

    component PanelButton: RadioRow {
        fontFamily: wifi.fontFamily
        iconFamily: wifi.iconFamily
        textPixelSize: ShellStyle.textSize
        glyphPixelSize: 19
        glyphColor: selected ? wifi.accent : wifi.muted
        focusOutlineColor: fill === wifi.accent ? DesktopTheme.colors.frame : wifi.accent
        implicitHeight: detail ? 40 : 34
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
    }

    component SectionLabel: Text {
        Layout.fillWidth: true
        color: wifi.muted
        font.family: wifi.fontFamily
        font.pixelSize: ShellStyle.captionSize
        font.weight: Font.DemiBold
        textFormat: Text.PlainText
    }

    component SecondaryLabel: Text {
        Layout.fillWidth: true
        color: wifi.muted
        font.family: wifi.fontFamily
        font.pixelSize: ShellStyle.captionSize
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
    }

    component Divider: Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: DesktopTheme.colors.divider
    }

    component Facts: ColumnLayout {
        id: facts
        required property var entries
        Layout.fillWidth: true
        spacing: 5

        Divider {}

        Repeater {
            model: facts.entries
            RowLayout {
                id: fact
                required property var modelData
                Layout.fillWidth: true
                spacing: ShellStyle.inlineGap

                SecondaryLabel {
                    Layout.preferredWidth: 82
                    Layout.alignment: Qt.AlignTop
                    text: fact.modelData[0]
                }
                TextEdit {
                    Layout.preferredWidth: 138
                    Layout.minimumWidth: 0
                    Layout.fillWidth: true
                    text: fact.modelData[1]
                    textFormat: TextEdit.PlainText
                    readOnly: true
                    selectByMouse: true
                    wrapMode: TextEdit.Wrap
                    horizontalAlignment: TextEdit.AlignRight
                    color: wifi.foreground
                    selectionColor: wifi.accent
                    selectedTextColor: DesktopTheme.colors.frame
                    font.family: "monospace"
                    font.pixelSize: ShellStyle.captionSize
                }
            }
        }
    }

    component InstitutionalInstructions: ColumnLayout {
        id: instructions
        property string actionObjectName: "wifiOpenEduroam"
        Layout.fillWidth: true
        spacing: ShellStyle.inlineGap
        SecondaryLabel {
            text: qsTr("Para eduroam, instale o perfil da sua instituição antes de conectar. Para outras redes 802.1X, solicite o perfil à TI.")
        }
        PanelButton {
            objectName: instructions.actionObjectName
            Layout.fillWidth: true
            text: qsTr("Abrir eduroam CAT")
            trailing: "↗"
            onClicked: wifi.openEduroam()
        }
    }
}
