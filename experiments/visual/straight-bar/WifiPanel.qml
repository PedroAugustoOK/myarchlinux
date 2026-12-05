pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RadioPanel {
    id: wifi

    objectName: "wifiPanel"
    radioName: "Wi-Fi"
    title: addingNetwork ? qsTr("Adicionar rede")
        : selectedNetwork ? qsTr("Detalhes da conexão") : radioName
    subtitle: selectedNetwork ? "Wi-Fi / " + selectedNetwork : qsTr("Conexões sem fio")
    glyph: "\ue63e"
    disabledGlyph: "\ue648"
    disabledTitle: networkStatus && !networkStatus.available ? qsTr("Wi-Fi indisponível") : qsTr("Wi-Fi desativado")
    disabledMessage: !networkStatus ? qsTr("Ative para buscar redes disponíveis.")
        : backendLoadFailed ? qsTr("Integração com NetworkManager indisponível.")
        : !networkStatus.available ? qsTr("Nenhum adaptador disponível.")
        : !networkStatus.hardwareEnabled ? qsTr("Bloqueio de hardware ativo.")
        : qsTr("O rádio está desligado.")
    radioEnabled: networkStatus ? networkStatus.enabled : true
    radioWritable: networkStatus === null
    showBack: addingNetwork || selectedNetwork !== ""
    preferredHeight: {
        if (networkStatus)
            return 360
        if (addingNetwork)
            return 192
        if (!selectedNetwork)
            return 510
        return featuredConnected ? 442 : 300
    }

    property var networkStatus: null
    property bool backendLoadFailed: false
    property bool addingNetwork: false
    property string selectedNetwork
    property string demoConnection: "Rede Demo 5G"
    property string dnsProvider: "DHCP"
    property string notice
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
    readonly property var selectedEntry: entries.find(entry => entry.name === featuredNetwork) ?? null
    readonly property var networks: entries.filter(entry => entry.name !== connectedNetwork)
    readonly property var connectionMetrics: networkStatus
        ? [[qsTr("Sinal"), currentEntry ? currentEntry.signal + "%" : qsTr("Indisponível")]]
        : [[qsTr("Sinal"), "96%"], [qsTr("Frequência"), "5 GHz"], [qsTr("Link"), "866 Mb/s"],
           [qsTr("Ping"), "18 ms"], [qsTr("Perda"), "0%"]]

    onBackRequested: showOverview()
    onAboutToShow: {
        selectedNetwork = ""
        addingNetwork = false
        notice = ""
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

        function onEntriesChanged() {
            if (wifi.selectedNetwork && !wifi.networkStatus.entries.some(entry => entry.name === wifi.selectedNetwork))
                wifi.showOverview()
        }
    }

    function showOverview() {
        selectedNetwork = ""
        addingNetwork = false
        resetScroll()
        focusHeader()
    }

    function showNetwork(name: string) {
        selectedNetwork = name
        notice = ""
        resetScroll()
        focusHeader()
    }

    function networkDescription(entry: var): string {
        if (!networkStatus)
            return entry.detail
        return entry.known ? qsTr("Salva · %1%").arg(entry.signal) : entry.signal + "%"
    }

    function networkFacts(): var {
        if (networkStatus) {
            const facts = [
                [qsTr("Rede"), selectedNetwork],
                [qsTr("Estado"), featuredConnected ? qsTr("Conectado") : qsTr("Em cache")],
                [qsTr("Segurança"), selectedEntry?.security ?? "—"],
                [qsTr("Interface"), networkStatus.interfaceName]
            ]
            if (!featuredConnected && selectedEntry)
                facts.splice(2, 0, [qsTr("Sinal"), selectedEntry.signal + "%"])
            return facts
        }

        if (!featuredConnected) {
            return [[qsTr("Rede"), selectedNetwork], [qsTr("Estado"), qsTr("Disponível")],
                    [qsTr("Segurança"), selectedEntry?.security ?? "—"]]
        }

        return [[qsTr("Endereço IP"), "192.0.2.42"], [qsTr("Gateway"), "192.0.2.1"],
                [qsTr("Segurança"), selectedEntry?.security ?? "—"], [qsTr("Canal"), "36 · 5 GHz"],
                [qsTr("Interface"), "wifi-demo"], [qsTr("DNS ativo"), dnsProvider]]
    }

    function rememberNetwork(name: string) {
        const trimmedName = name.trim()
        if (!trimmedName || demoNetworks.some(entry => entry.name === trimmedName))
            return
        demoNetworks = demoNetworks.concat({ name: trimmedName, detail: qsTr("Salva"), security: "—" })
        showOverview()
        notice = qsTr("Rede adicionada à prévia.")
    }

    body: ColumnLayout {
        spacing: 10

        ColumnLayout {
            Layout.fillWidth: true
            visible: !wifi.addingNetwork && wifi.featuredNetwork !== ""
            spacing: 1

            PanelButton {
                objectName: "wifiConnection"
                Layout.fillWidth: true
                Layout.preferredHeight: 49
                text: wifi.featuredNetwork
                detail: wifi.featuredConnected ? qsTr("Conectado") : qsTr("Rede disponível")
                detailColor: wifi.featuredConnected ? "#b5dfbd" : wifi.muted
                glyph: wifi.glyph
                trailing: wifi.selectedNetwork ? "" : "›"
                iconTile: true
                fill: wifi.raised
                enabled: wifi.selectedNetwork === ""
                onClicked: wifi.showNetwork(wifi.featuredNetwork)
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 49
                visible: wifi.featuredConnected
                color: wifi.raised

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    spacing: 1

                    Repeater {
                        model: wifi.connectionMetrics

                        ColumnLayout {
                            id: metric

                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                            spacing: 3

                            Text {
                                Layout.fillWidth: true
                                text: metric.modelData[0]
                                color: wifi.muted
                                horizontalAlignment: Text.AlignHCenter
                                font.family: wifi.fontFamily
                                font.pixelSize: 10
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                text: metric.modelData[1]
                                color: wifi.foreground
                                horizontalAlignment: Text.AlignHCenter
                                font.family: wifi.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: !wifi.showBack
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                visible: !wifi.networkStatus
                implicitHeight: dns.implicitHeight + 16
                color: wifi.tile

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

            RowLayout {
                Layout.fillWidth: true

                SectionLabel {
                    Layout.fillWidth: true
                    text: wifi.networkStatus ? qsTr("Redes em cache") : qsTr("Redes disponíveis")
                }

                PanelButton {
                    visible: !wifi.networkStatus
                    text: qsTr("Atualizar")
                    glyph: "\ue627"
                    onClicked: wifi.notice = qsTr("Busca concluída na prévia.")
                }
            }

            Repeater {
                model: wifi.networks

                PanelButton {
                    required property var modelData
                    Layout.fillWidth: true
                    text: modelData.name
                    detail: wifi.networkDescription(modelData)
                    glyph: wifi.glyph
                    trailing: "›"
                    onClicked: wifi.showNetwork(modelData.name)
                }
            }

            SecondaryLabel {
                visible: wifi.networks.length === 0
                text: wifi.networkStatus ? qsTr("Nenhuma rede adicional em cache.") : qsTr("Nenhuma rede disponível.")
            }

            PanelButton {
                objectName: "wifiAddNetwork"
                Layout.fillWidth: true
                visible: !wifi.networkStatus
                text: qsTr("Adicionar rede")
                trailing: "+"
                fill: wifi.raised
                onClicked: {
                    networkName.clear()
                    wifi.addingNetwork = true
                    wifi.resetScroll()
                    networkName.forceActiveFocus()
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

            SectionLabel { text: qsTr("Informações da rede") }

            RadioDetails {
                fontFamily: wifi.fontFamily
                entries: wifi.selectedNetwork ? wifi.networkFacts() : []
            }

            RowLayout {
                Layout.fillWidth: true
                visible: !wifi.networkStatus

                PanelButton {
                    Layout.fillWidth: true
                    text: wifi.featuredConnected ? qsTr("Desconectar") : qsTr("Conectar")
                    fill: wifi.raised
                    onClicked: wifi.demoConnection = wifi.featuredConnected ? "" : wifi.selectedNetwork
                }
                PanelButton {
                    Layout.fillWidth: true
                    text: qsTr("Esquecer")
                    fill: "#493642"
                    onClicked: {
                        if (wifi.featuredConnected)
                            wifi.demoConnection = ""
                        wifi.demoNetworks = wifi.demoNetworks.filter(entry => entry.name !== wifi.selectedNetwork)
                        wifi.showOverview()
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: wifi.addingNetwork
            spacing: 8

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
                onAccepted: wifi.rememberNetwork(text)

                background: Rectangle {
                    color: wifi.tile
                    border.color: networkName.activeFocus ? wifi.accent : "#51485f"
                }
            }

            PanelButton {
                Layout.fillWidth: true
                text: qsTr("Adicionar à prévia")
                enabled: networkName.text.trim() !== ""
                    && !wifi.demoNetworks.some(entry => entry.name === networkName.text.trim())
                fill: wifi.raised
                onClicked: wifi.rememberNetwork(networkName.text)
            }
        }
    }

    component PanelButton: RadioRow {
        fontFamily: wifi.fontFamily
        iconFamily: wifi.iconFamily
        cornerRadius: 0
    }

    component SectionLabel: Text {
        color: wifi.foreground
        font.family: wifi.fontFamily
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    component SecondaryLabel: Text {
        color: wifi.muted
        font.family: wifi.fontFamily
        font.pixelSize: 11
    }
}
