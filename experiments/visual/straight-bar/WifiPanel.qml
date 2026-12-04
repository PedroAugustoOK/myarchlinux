pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

RadioPanel {
    id: wifi

    objectName: "wifiPanel"
    title: selectedNetwork ? "Detalhes da conexão" : "Wi-Fi"
    subtitle: selectedNetwork ? "Wi-Fi / " + selectedNetwork : "Conexões sem fio"
    glyph: "\ue63e"
    disabledGlyph: "\ue648"
    disabledMessage: "Ative para buscar redes disponíveis."
    preferredHeight: 510

    property string connectedNetwork: "Rede Demo 5G"
    property string selectedNetwork
    property string dnsProvider: "DHCP"
    property string notice
    property var networks: [
        { name: "Rede Demo 2,4G", detail: "Salva" },
        { name: "Estúdio Demo", detail: "WPA2" },
        { name: "Visitantes Demo", detail: "Aberta" }
    ]
    readonly property string featuredNetwork: selectedNetwork || connectedNetwork
    readonly property bool featuredConnected: featuredNetwork !== "" && featuredNetwork === connectedNetwork

    onAboutToShow: {
        selectedNetwork = ""
        notice = ""
    }
    onRadioEnabledChanged: {
        if (!radioEnabled)
            selectedNetwork = ""
    }
    onSelectedNetworkChanged: resetScroll()

    body: ColumnLayout {
        spacing: 8

        RadioRow {
            Layout.fillWidth: true
            visible: wifi.selectedNetwork !== ""
            text: "Voltar para redes"
            glyph: "←"
            fontFamily: wifi.fontFamily
            onClicked: wifi.selectedNetwork = ""
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: wifi.featuredNetwork !== ""
            spacing: 1

            RadioRow {
                objectName: "wifiConnection"
                Layout.fillWidth: true
                Layout.preferredHeight: 49
                text: wifi.featuredNetwork
                detail: wifi.featuredConnected ? "Conectado" : "Rede disponível"
                detailColor: wifi.featuredConnected ? "#b5dfbd" : wifi.muted
                glyph: wifi.glyph
                trailing: wifi.selectedNetwork ? "" : "›"
                fontFamily: wifi.fontFamily
                iconFamily: wifi.iconFamily
                fill: wifi.raised
                onClicked: wifi.selectedNetwork = wifi.featuredNetwork
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 57
                visible: wifi.featuredConnected
                radius: 8
                color: wifi.raised

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 2

                    Repeater {
                        model: [
                            ["Sinal", "96%"], ["Frequência", "5 GHz"], ["Link", "866 Mb/s"],
                            ["Ping", "18 ms"], ["Perda", "0%"]
                        ]

                        ColumnLayout {
                            id: metric

                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            spacing: 2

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
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            visible: !wifi.selectedNetwork
            implicitHeight: dns.implicitHeight + 16
            radius: 8
            color: wifi.tile

            ColumnLayout {
                id: dns
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                Text {
                    text: "Provedor DNS"
                    color: wifi.foreground
                    font.family: wifi.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }

                RowLayout {
                    spacing: 2

                    Repeater {
                        model: ["DHCP", "Cloudflare", "Google", "Manual"]

                        RadioRow {
                            required property string modelData
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                            leftPadding: 5
                            rightPadding: 4
                            text: modelData
                            fontFamily: wifi.fontFamily
                            fill: modelData === wifi.dnsProvider ? "#665281" : wifi.raised
                            onClicked: wifi.dnsProvider = modelData
                        }
                    }
                }

                Text {
                    text: wifi.dnsProvider === "DHCP" ? "DNS fornecido pela rede" : "Provedor selecionado na prévia"
                    color: wifi.muted
                    font.family: wifi.fontFamily
                    font.pixelSize: 10
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: !wifi.selectedNetwork

            Text {
                Layout.fillWidth: true
                text: "Redes disponíveis"
                color: wifi.foreground
                font.family: wifi.fontFamily
                font.pixelSize: 14
                font.weight: Font.Medium
            }

            RadioRow {
                text: "Atualizar"
                glyph: "\ue627"
                fontFamily: wifi.fontFamily
                iconFamily: wifi.iconFamily
                onClicked: wifi.notice = "Busca de redes simulada."
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: !wifi.selectedNetwork
            spacing: 4

            Repeater {
                model: wifi.networks

                RadioRow {
                    required property var modelData
                    Layout.fillWidth: true
                    text: modelData.name
                    detail: modelData.detail
                    glyph: wifi.glyph
                    trailing: "›"
                    fontFamily: wifi.fontFamily
                    iconFamily: wifi.iconFamily
                    onClicked: wifi.selectedNetwork = modelData.name
                }
            }
        }

        RadioRow {
            Layout.fillWidth: true
            visible: !wifi.selectedNetwork
            text: "Adicionar rede"
            glyph: "+"
            fontFamily: wifi.fontFamily
            fill: wifi.raised
            onClicked: wifi.notice = "Adição de rede simulada."
        }

        Text {
            Layout.fillWidth: true
            visible: !wifi.selectedNetwork && wifi.notice !== ""
            text: wifi.notice
            color: wifi.muted
            font.family: wifi.fontFamily
            font.pixelSize: 11
            wrapMode: Text.Wrap
        }

        ColumnLayout {
            objectName: "wifiDetails"
            Layout.fillWidth: true
            visible: wifi.selectedNetwork !== ""
            spacing: 6

            Text {
                text: "Informações da rede"
                color: wifi.foreground
                font.family: wifi.fontFamily
                font.pixelSize: 14
                font.weight: Font.Medium
            }

            Repeater {
                model: wifi.featuredConnected ? [
                    ["Endereço IP", "192.0.2.42"], ["Gateway", "192.0.2.1"],
                    ["Segurança", "WPA3-Personal"], ["Canal", "36 · 5 GHz"],
                    ["Interface", "wifi-demo"], ["DNS ativo", wifi.dnsProvider]
                ] : [["Rede", wifi.selectedNetwork], ["Estado", "Disponível"]]

                Rectangle {
                    id: info

                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 28
                    radius: 4
                    color: wifi.tile

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8

                        Text {
                            Layout.fillWidth: true
                            text: info.modelData[0]
                            color: wifi.muted
                            font.family: wifi.fontFamily
                            font.pixelSize: 11
                        }
                        Text {
                            text: info.modelData[1]
                            color: wifi.foreground
                            font.family: wifi.fontFamily
                            font.pixelSize: 11
                        }
                    }
                }
            }

            RowLayout {
                RadioRow {
                    Layout.fillWidth: true
                    text: wifi.featuredConnected ? "Desconectar" : "Conectar"
                    fontFamily: wifi.fontFamily
                    fill: wifi.raised
                    onClicked: wifi.connectedNetwork = wifi.featuredConnected ? "" : wifi.selectedNetwork
                }
                RadioRow {
                    Layout.fillWidth: true
                    text: "Esquecer"
                    fontFamily: wifi.fontFamily
                    fill: "#493642"
                    onClicked: {
                        if (wifi.featuredConnected)
                            wifi.connectedNetwork = ""
                        wifi.networks = wifi.networks.filter(network => network.name !== wifi.selectedNetwork)
                        wifi.selectedNetwork = ""
                    }
                }
            }
        }
    }
}
