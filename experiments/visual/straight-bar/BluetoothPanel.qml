pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

RadioPanel {
    id: bluetooth

    objectName: "bluetoothPanel"
    title: "Bluetooth"
    subtitle: !radioEnabled ? qsTr("Conexões sem fio") : bluetoothStatus
        ? qsTr("Dispositivos conectados: %1").arg(connectedCount) : qsTr("2 dispositivos conectados")
    glyph: "\ue1a7"
    disabledGlyph: "\ue1a9"
    disabledTitle: bluetoothStatus && !bluetoothStatus.available ? qsTr("Bluetooth indisponível") : qsTr("Bluetooth desativado")
    disabledMessage: !bluetoothStatus ? qsTr("Ative para conectar dispositivos.")
        : bluetoothStatus.available ? qsTr("O rádio está desligado.") : qsTr("Nenhum adaptador disponível.")
    radioEnabled: bluetoothStatus ? bluetoothStatus.enabled : true
    radioWritable: bluetoothStatus === null
    preferredHeight: bluetoothStatus ? 360 : 505

    property var bluetoothStatus: null
    property string notice
    readonly property int connectedCount: bluetoothStatus
        ? bluetoothStatus.entries.filter(entry => entry.connected).length : deviceGroups[0].devices.length
    readonly property var deviceGroups: bluetoothStatus ? [
        liveGroup(qsTr("Conectados"), true), liveGroup(qsTr("Conhecidos"), false)
    ].filter(group => group.devices.length > 0) : [
        {
            title: "Conectados",
            devices: [
                { name: "Fones Aurora", state: "Conectado · 82%", glyph: "\uf01f", mark: "✓", tint: "#b5dfbd" },
                { name: "Fones Mini", state: "Conectado · 64%", glyph: "\uf003", mark: "✓", tint: "#b5dfbd" }
            ]
        },
        {
            title: "Pareados",
            devices: [
                { name: "Controle Demo", state: "Pareado", glyph: "\uea28", mark: "›", tint: "#cbb8f4" },
                { name: "Mouse Demo", state: "Conectando…", glyph: "\ue323", mark: "◌", tint: "#cbb8f4" },
                { name: "Teclado Demo", state: "Falha na conexão", glyph: "\ue312", mark: "!", tint: "#efacbe" }
            ]
        },
        {
            title: "Disponíveis",
            devices: [
                { name: "Telefone Demo", state: "Smartphone", glyph: "\ue7ba", mark: "+", tint: "#b2a8bf" },
                { name: "Controle sem fio", state: "Controle", glyph: "\uea28", mark: "+", tint: "#b2a8bf" }
            ]
        }
    ]

    function liveGroup(title, connected) {
        return {
            title,
            devices: bluetoothStatus.entries.filter(entry => entry.connected === connected).map(entry => ({
                name: entry.name,
                state: connected ? qsTr("Conectado") : qsTr("Desconectado"),
                glyph: bluetooth.glyph,
                mark: connected ? "✓" : "",
                tint: connected ? "#b5dfbd" : bluetooth.muted
            }))
        }
    }

    onAboutToShow: notice = ""

    body: ColumnLayout {
        spacing: 8

        Repeater {
            model: bluetooth.deviceGroups

            ColumnLayout {
                id: group

                required property var modelData
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: group.modelData.title
                        color: bluetooth.foreground
                        font.family: bluetooth.fontFamily
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }
                    Text {
                        text: group.modelData.devices.length
                        color: bluetooth.muted
                        font.family: bluetooth.fontFamily
                        font.pixelSize: 11
                    }
                }

                Repeater {
                    model: group.modelData.devices

                    RadioRow {
                        required property var modelData
                        Layout.fillWidth: true
                        enabled: !bluetooth.bluetoothStatus
                        text: modelData.name
                        detail: modelData.state
                        detailColor: modelData.tint
                        glyph: modelData.glyph
                        trailing: modelData.mark
                        fontFamily: bluetooth.fontFamily
                        iconFamily: bluetooth.iconFamily
                        onClicked: bluetooth.notice = "Selecionado na prévia: " + modelData.name
                    }
                }
            }
        }

        Text {
            objectName: "bluetoothEmpty"
            Layout.fillWidth: true
            visible: bluetooth.bluetoothStatus !== null && bluetooth.deviceGroups.length === 0
            text: qsTr("Nenhum dispositivo conhecido ou conectado.")
            color: bluetooth.muted
            font.family: bluetooth.fontFamily
            font.pixelSize: 13
            wrapMode: Text.Wrap
        }

        RadioRow {
            objectName: "bluetoothScan"
            Layout.fillWidth: true
            visible: !bluetooth.bluetoothStatus
            text: "Buscar dispositivos"
            glyph: "\ue627"
            fontFamily: bluetooth.fontFamily
            iconFamily: bluetooth.iconFamily
            fill: bluetooth.raised
            onClicked: bluetooth.notice = "Busca de dispositivos simulada."
        }

        Text {
            Layout.fillWidth: true
            visible: bluetooth.notice !== ""
            text: bluetooth.notice
            color: bluetooth.muted
            font.family: bluetooth.fontFamily
            font.pixelSize: 11
            wrapMode: Text.Wrap
        }
    }
}
