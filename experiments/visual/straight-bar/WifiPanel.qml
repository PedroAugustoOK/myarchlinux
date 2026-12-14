pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

RadioPanel {
    id: wifi

    objectName: "wifiPanel"
    radioName: "Wi-Fi"
    title: addingNetwork ? qsTr("Adicionar rede")
        : selectedNetwork ? selectedNetwork : radioName
    subtitle: selectedNetwork ? ""
        : (networkStatus?.wired?.length ?? 0) > 0 ? qsTr("Ethernet conectada · %1").arg(networkStatus.wired.join(", ")) : ""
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
    statusMessage: networkStatus?.retryPassword && passwordAttemptNetwork === selectedNetwork && enteringPassword
        ? "" : networkStatus?.message ?? ""
    onPowerRequested: value => {
        if (networkStatus)
            networkStatus.setPower(value)
        else
            radioEnabled = value
    }
    showBack: addingNetwork || selectedNetwork !== ""

    property var networkStatus: null
    property bool backendLoadFailed: false
    property bool addingNetwork: false
    property bool enteringPassword: false
    property string passwordAttemptNetwork: ""
    property bool passwordErrorAcknowledged: false
    readonly property bool passwordError: !!networkStatus?.retryPassword && enteringPassword
        && passwordAttemptNetwork === selectedNetwork && !passwordErrorAcknowledged
    property bool confirmingForget: false
    property bool showDemoDiagnostics: false
    readonly property bool liveControls: networkStatus?.writable === true
    readonly property bool busy: networkStatus?.busy ?? false
    property string selectedNetwork
    property string demoConnection: "Rede Demo 5G"
    property string dnsProvider: "DHCP"
    property string notice
    signal overviewFocusRequested(string networkName, bool fromAddForm)
    signal passwordFocusRequested()
    signal passwordClearRequested()
    property var demoNetworks: [
        { name: "Rede Demo 5G", detail: "Salva", security: "WPA3-Personal" },
        { name: "Rede Demo 2,4G", detail: "Salva", security: "WPA2-Personal" },
        { name: "Estúdio Demo", detail: "WPA2", security: "WPA2-Personal" },
        { name: "Visitantes Demo", detail: "Aberta", security: "Aberta" }
    ]

    readonly property var entries: networkStatus ? networkStatus.entries : demoNetworks
    readonly property var currentEntry: networkStatus?.entries.find(entry => entry.connected) ?? null
    readonly property string connectedNetwork: networkStatus ? currentEntry?.name ?? "" : demoConnection
    readonly property string featuredNetwork: selectedNetwork || connectedNetwork
    readonly property bool featuredConnected: featuredNetwork !== "" && featuredNetwork === connectedNetwork
    readonly property var connectivity: networkStatus?.connectivity ?? null
    readonly property string connectivityStatus: connectionLabel(connectivity?.state ?? "")
    readonly property var selectedEntry: entries.find(entry => entry.name === featuredNetwork) ?? null
    readonly property var networks: entries.filter(entry => entry.name !== connectedNetwork)
    readonly property string connectionSummary: networkStatus
        ? qsTr("Conectado · %1% de sinal").arg(currentEntry?.signal ?? 0)
        : qsTr("Conectado · 96% de sinal · 5 GHz")

    onBackRequested: showOverview()
    onAboutToShow: {
        selectedNetwork = ""
        addingNetwork = false
        notice = ""
    }
    onClosed: {
        enteringPassword = false
        confirmingForget = false
        showDemoDiagnostics = false
    }
    onRadioEnabledChanged: {
        if (!radioEnabled) {
            selectedNetwork = ""
            addingNetwork = false
            notice = ""
        }
    }

    Connections {
        target: wifi.networkStatus

        ignoreUnknownSignals: true
        function onHiddenConnected() { wifi.showOverview() }
        function onRetryPasswordChanged() {
            if (wifi.selectedEntry?.password && wifi.networkStatus.retryPassword
                    && wifi.passwordAttemptNetwork === wifi.selectedNetwork) {
                wifi.passwordErrorAcknowledged = false
                wifi.enteringPassword = true
                wifi.passwordClearRequested()
                Qt.callLater(() => wifi.passwordFocusRequested())
            }
        }
        function onEntriesChanged() {
            if (wifi.selectedNetwork && !wifi.networkStatus.entries.some(entry => entry.name === wifi.selectedNetwork))
                wifi.showOverview()
            else if (wifi.enteringPassword && wifi.networkStatus.entries.some(
                    entry => entry.name === wifi.selectedNetwork && entry.connected)) {
                wifi.enteringPassword = false
                wifi.passwordAttemptNetwork = ""
            }
        }
    }

    function showOverview() {
        const previousNetwork = selectedNetwork
        const fromAddForm = addingNetwork
        selectedNetwork = ""
        addingNetwork = false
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
            wifi.overviewFocusRequested(previousNetwork, fromAddForm)
        })
    }

    function showNetwork(name: string) {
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

    function networkDescription(entry: var): string {
        if (!networkStatus)
            return entry.detail
        return entry.known ? qsTr("Salva · %1%").arg(entry.signal) : entry.signal + "%"
    }

    function connectionLabel(state: string): string {
        switch (state) {
        case "disabled": return qsTr("Verificação de internet desativada")
        case "unavailable": return qsTr("Verificação de internet indisponível")
        case "portal": return qsTr("Login necessário")
        case "partial-portal": return qsTr("Login necessário para parte da conexão")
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
            const facts = [
                [qsTr("Segurança"), selectedEntry?.security ?? "—"],
                [qsTr("Interface"), networkStatus.interfaceName]
            ]
            if (!featuredConnected && selectedEntry)
                facts.push([qsTr("Sinal"), selectedEntry.signal + "%"])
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
            return [[qsTr("Rede"), selectedNetwork], [qsTr("Estado"), qsTr("Disponível")],
                    [qsTr("Segurança"), selectedEntry?.security ?? "—"]]
        }

        return [[qsTr("Segurança"), selectedEntry?.security ?? "—"], [qsTr("Interface"), "wifi-demo"],
                [qsTr("IPv4"), "192.0.2.42"], [qsTr("Gateway IPv4"), "192.0.2.1"]]
    }

    function submitPassword(password: string): void {
        if (!busy && password.length >= 8) {
            passwordAttemptNetwork = selectedNetwork
            passwordErrorAcknowledged = false
            networkStatus.connectNetwork(selectedNetwork, password)
            passwordClearRequested()
        }
    }

    function connectHidden(ssid: string, security: string, password: string): void {
        const needsPassword = security === "wpa-psk" || security === "sae"
        if (!busy && ssid && (!needsPassword || password.length >= 8))
            networkStatus.connectHidden(ssid, security, needsPassword ? password : "")
    }

    function rememberNetwork(name: string) {
        const trimmedName = name.trim()
        if (!trimmedName || demoNetworks.some(entry => entry.name === trimmedName))
            return
        demoNetworks = demoNetworks.concat({ name: trimmedName, detail: qsTr("Salva"), security: "—" })
        showOverview()
        notice = qsTr("Rede adicionada à prévia.")
    }

    Shortcut {
        sequence: "Ctrl+D"
        enabled: wifi.opened && !wifi.networkStatus && wifi.featuredConnected && wifi.showBack
        onActivated: wifi.showDemoDiagnostics = !wifi.showDemoDiagnostics
    }

    body: ColumnLayout {
        spacing: 10

        ColumnLayout {
            Layout.fillWidth: true
            visible: !wifi.addingNetwork && !wifi.showBack && wifi.featuredNetwork !== ""
            spacing: 1

            PanelButton {
                id: connectedRow
                objectName: "wifiConnection"
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                text: wifi.featuredNetwork
                detail: wifi.connectivity?.state === "full" ? "" : wifi.connectivityStatus
                detailColor: wifi.muted
                glyph: wifi.glyph
                trailing: wifi.featuredConnected ? qsTr("conectado") : ""
                selected: wifi.featuredConnected
                enabled: wifi.selectedNetwork === ""
                onClicked: wifi.showNetwork(wifi.featuredNetwork)

                Connections {
                    target: wifi
                    function onOverviewFocusRequested(networkName, fromAddForm) {
                        if (!fromAddForm && connectedRow.visible && networkName === wifi.connectedNetwork)
                            connectedRow.forceActiveFocus()
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: wifi.featuredConnected && !wifi.addingNetwork
                     && (!!wifi.connectivity?.portalUrl || wifi.showBack && wifi.connectivity?.canCheck === true)
            spacing: ShellStyle.rowGap

            PanelButton {
                id: portalButton
                objectName: "wifiOpenPortal"
                Layout.fillWidth: true
                visible: !!wifi.connectivity?.portalUrl
                enabled: wifi.networkStatus?.openingPortal !== true
                text: qsTr("Abrir portal de acesso")
                onClicked: wifi.networkStatus.openPortal()
                Connections {
                    target: wifi
                    function onOpened() {
                        if (portalButton.visible && !wifi.showBack)
                            portalButton.forceActiveFocus()
                    }
                }
            }
            SecondaryLabel {
                Layout.fillWidth: true
                visible: portalButton.visible
                text: qsTr("O navegador usa a rota atual do sistema.")
                wrapMode: Text.WordWrap
            }
            PanelButton {
                objectName: "wifiCheckConnectivity"
                Layout.fillWidth: true
                visible: wifi.connectivity?.canCheck === true
                enabled: wifi.networkStatus?.checkingConnectivity !== true
                text: enabled ? qsTr("Verificar acesso à internet") : qsTr("Verificando acesso…")
                onClicked: wifi.networkStatus.checkConnectivity()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: !wifi.showBack
            spacing: 8

            RowLayout {
                Layout.fillWidth: true

                SectionLabel {
                    Layout.fillWidth: true
                    text: qsTr("Redes")
                }

                PanelButton {
                    objectName: "wifiScan"
                    visible: !wifi.networkStatus || wifi.liveControls
                    enabled: !wifi.busy
                    text: ""
                    Accessible.name: qsTr("Atualizar redes")
                    Layout.preferredWidth: 40
                    implicitHeight: 32
                    glyph: "\ue627"
                    onClicked: {
                        if (wifi.networkStatus)
                            wifi.networkStatus.scan()
                        else
                            wifi.notice = qsTr("Busca concluída na prévia.")
                    }
                }
            }

            Repeater {
                model: wifi.networks

                PanelButton {
                    id: networkRow
                    required property var modelData
                    objectName: "wifiNetwork-" + modelData.name
                    Layout.fillWidth: true
                    text: modelData.name
                    detail: ""
                    glyph: wifi.glyph
                    trailing: modelData.security && modelData.security !== "Aberta" ? "\ue899" : ""
                    trailingFamily: wifi.iconFamily
                    Accessible.description: wifi.networkDescription(modelData)
                    onClicked: wifi.showNetwork(modelData.name)

                    Connections {
                        target: wifi
                        function onOverviewFocusRequested(networkName, fromAddForm) {
                            if (!fromAddForm && networkName === networkRow.modelData.name)
                                networkRow.forceActiveFocus()
                        }
                    }
                }
            }

            SecondaryLabel {
                visible: wifi.networks.length === 0
                text: qsTr("Nenhuma outra rede disponível.")
            }

            PanelButton {
                id: addNetworkButton
                objectName: "wifiAddNetwork"
                Layout.fillWidth: true
                visible: !wifi.networkStatus || wifi.liveControls
                enabled: !wifi.busy
                text: wifi.networkStatus ? qsTr("Conectar à rede oculta") : qsTr("Adicionar rede")
                trailing: "+"
                fill: "transparent"
                onClicked: {
                    networkName.clear()
                    wifi.addingNetwork = true
                    wifi.resetScroll()
                    networkName.forceActiveFocus()
                }

                Connections {
                    target: wifi
                    function onOverviewFocusRequested(networkName, fromAddForm) {
                        if (fromAddForm && addNetworkButton.visible)
                            addNetworkButton.forceActiveFocus()
                    }
                }
            }

            SecondaryLabel {
                Layout.fillWidth: true
                visible: wifi.notice !== ""
                text: wifi.notice
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            objectName: "wifiDetails"
            Layout.fillWidth: true
            visible: wifi.selectedNetwork !== ""
            spacing: 7

            Rectangle {
                id: detailDivider
                Layout.fillWidth: true
                implicitHeight: wifi.busy ? 2 : 1
                color: DesktopTheme.colors.divider
                clip: true
                Rectangle {
                    width: detailDivider.width * 0.24
                    height: parent.height
                    color: wifi.accent
                    visible: wifi.busy
                    NumberAnimation on x {
                        from: -detailDivider.width * 0.24; to: detailDivider.width
                        duration: 1200; loops: Animation.Infinite
                        running: wifi.busy && wifi.visible
                    }
                }
            }

            RadioDetails {
                fontFamily: wifi.fontFamily
                entries: wifi.selectedNetwork ? wifi.networkFacts() : []
            }

            RadioDetails {
                objectName: "wifiLinkMetrics"
                visible: !wifi.networkStatus && wifi.featuredConnected && wifi.showDemoDiagnostics
                fontFamily: wifi.fontFamily
                entries: [
                    [qsTr("Velocidade do link"), "866 Mb/s"],
                    [qsTr("Ping"), "18 ms"],
                    [qsTr("Perda de pacotes"), "0%"]
                ]
            }

            Rectangle {
                Layout.fillWidth: true
                objectName: "wifiDnsOptions"
                visible: !wifi.networkStatus && wifi.featuredConnected && wifi.showDemoDiagnostics
                implicitHeight: dns.implicitHeight + 16
                color: "transparent"

                ColumnLayout {
                    id: dns

                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 5

                    SectionLabel { text: qsTr("Provedor DNS") }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Repeater {
                            model: ["DHCP", "Cloudflare", "Google", "Manual"]

                            PanelButton {
                                required property string modelData
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.minimumWidth: 0
                                leftPadding: 5
                                rightPadding: 4
                                text: modelData
                                selected: wifi.dnsProvider === modelData
                                Accessible.checkable: true
                                Accessible.checked: selected
                                onClicked: wifi.dnsProvider = modelData
                            }
                        }
                    }

                    SecondaryLabel {
                        text: wifi.dnsProvider === "DHCP" ? qsTr("DNS fornecido pela rede") : qsTr("Provedor selecionado na prévia")
                    }
                }
            }

            SecondaryLabel {
                Layout.fillWidth: true
                visible: !!wifi.networkStatus && !!wifi.selectedEntry && !wifi.selectedEntry.supported
                text: qsTr("Use um perfil configurado no NetworkManager para esta segurança.")
                wrapMode: Text.Wrap
            }

            PasswordField {
                id: passwordField
                objectName: "wifiPassword"
                visible: wifi.enteringPassword
                enabled: !wifi.busy
                error: wifi.passwordError
                placeholderText: error ? qsTr("Confira a senha. Tente novamente.")
                    : wifi.busy ? qsTr("Conectando…") : qsTr("Senha da rede")
                onTextEdited: wifi.passwordErrorAcknowledged = true
                Connections {
                    target: wifi
                    function onPasswordFocusRequested() { if (passwordField.visible && passwordField.enabled) passwordField.focusInput() }
                    function onPasswordClearRequested() { passwordField.clearSecret() }
                }
                onAccepted: wifi.submitPassword(secret)
                onVisibleChanged: {
                    if (visible && !wifi.busy)
                        focusInput()
                    else if (!visible)
                        clearSecret()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                visible: !wifi.networkStatus || wifi.liveControls
                LayoutMirroring.enabled: true
                LayoutMirroring.childrenInherit: false

                PanelButton {
                    objectName: "wifiNetworkAction"
                    Layout.preferredWidth: Math.min(170, Math.round(wifi.width * 0.42))
                    enabled: !wifi.busy && (!wifi.networkStatus || wifi.featuredConnected
                        || (wifi.selectedEntry?.supported === true && (!wifi.enteringPassword || passwordField.acceptable)))
                    text: wifi.busy ? qsTr("Conectando…") : wifi.featuredConnected ? qsTr("Desconectar") : qsTr("Conectar")
                    fill: wifi.accent
                    textColor: DesktopTheme.colors.frame
                    textAlignment: Text.AlignHCenter
                    onClicked: {
                        if (!wifi.networkStatus) {
                            wifi.demoConnection = wifi.featuredConnected ? "" : wifi.selectedNetwork
                        } else if (wifi.featuredConnected) {
                            wifi.networkStatus.disconnectNetwork(wifi.selectedNetwork)
                        } else if (wifi.enteringPassword) {
                            wifi.submitPassword(passwordField.secret)
                        } else {
                            wifi.passwordAttemptNetwork = wifi.selectedNetwork
                            wifi.passwordErrorAcknowledged = false
                            wifi.networkStatus.connectNetwork(wifi.selectedNetwork, "")
                        }
                    }
                }
                PanelButton {
                    objectName: "wifiForget"
                    visible: !wifi.enteringPassword && (!wifi.networkStatus || wifi.selectedEntry?.known === true)
                    enabled: !wifi.busy
                    text: wifi.confirmingForget ? qsTr("Confirmar remoção") : qsTr("Esquecer")
                    fill: "transparent"
                    textColor: wifi.muted
                    onClicked: {
                        if (wifi.networkStatus) {
                            if (!wifi.confirmingForget) {
                                wifi.confirmingForget = true
                                return
                            }
                            wifi.networkStatus.forgetNetwork(wifi.selectedNetwork)
                            wifi.showOverview()
                            return
                        }
                        if (wifi.featuredConnected)
                            wifi.demoConnection = ""
                        wifi.demoNetworks = wifi.demoNetworks.filter(entry => entry.name !== wifi.selectedNetwork)
                        wifi.showOverview()
                    }
                }
                Item { Layout.fillWidth: true }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            id: hiddenForm
            visible: wifi.addingNetwork
            spacing: 8

            function submit() {
                if (!wifi.busy && networkName.text && (!hiddenPassword.visible || hiddenPassword.acceptable)) {
                    wifi.connectHidden(networkName.text, hiddenSecurity.currentValue, hiddenPassword.secret)
                    hiddenPassword.clearSecret()
                }
            }

            SectionLabel { text: qsTr("Nome da rede") }

            TextField {
                id: networkName

                objectName: "wifiNetworkName"
                Layout.fillWidth: true
                Accessible.name: qsTr("Nome da rede")
                placeholderText: qsTr("Digite o SSID")
                maximumLength: 32
                color: wifi.foreground
                placeholderTextColor: wifi.muted
                font.family: wifi.fontFamily
                onAccepted: {
                    if (wifi.networkStatus)
                        hiddenForm.submit()
                    else
                        wifi.rememberNetwork(text)
                }

                background: Item {
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: networkName.activeFocus ? 2 : 1
                        color: networkName.activeFocus ? wifi.accent : DesktopTheme.colors.border
                    }
                }
            }

            ComboBox {
                id: hiddenSecurity
                Layout.fillWidth: true
                visible: !!wifi.networkStatus
                Accessible.name: qsTr("Segurança da rede oculta")
                textRole: "label"
                valueRole: "value"
                model: [
                    { label: "WPA/WPA2 Personal", value: "wpa-psk" },
                    { label: "WPA3 Personal", value: "sae" },
                    { label: qsTr("Aberta"), value: "open" },
                    { label: "OWE", value: "owe" }
                ]
                onActivated: hiddenPassword.clearSecret()
            }

            PasswordField {
                id: hiddenPassword
                visible: !!wifi.networkStatus && ["wpa-psk", "sae"].includes(hiddenSecurity.currentValue)
                onAccepted: hiddenForm.submit()
            }

            PanelButton {
                Layout.fillWidth: true
                visible: !!wifi.networkStatus
                enabled: networkName.text !== "" && !wifi.busy && (!hiddenPassword.visible || hiddenPassword.acceptable)
                text: wifi.busy ? qsTr("Conectando…") : qsTr("Conectar")
                onClicked: hiddenForm.submit()
            }

            PanelButton {
                Layout.fillWidth: true
                visible: !wifi.networkStatus
                text: qsTr("Adicionar à prévia")
                enabled: networkName.text.trim() !== ""
                    && !wifi.demoNetworks.some(entry => entry.name === networkName.text.trim())
                fill: wifi.raised
                onClicked: wifi.rememberNetwork(networkName.text)
            }
        }
    }

    component PasswordField: TextField {
        id: input
        property bool error: false
        property bool revealSecret: false
        readonly property string secret: text
        readonly property bool acceptable: text.length >= 8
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
        textPixelSize: 14
        glyphPixelSize: 19
        glyphColor: selected ? wifi.accent : wifi.muted
        implicitHeight: detail ? 46 : 38
    }

    component SectionLabel: Text {
        color: wifi.muted
        font.family: wifi.fontFamily
        font.pixelSize: 12
    }

    component SecondaryLabel: Text {
        color: wifi.muted
        font.family: wifi.fontFamily
        font.pixelSize: 11
    }
}
