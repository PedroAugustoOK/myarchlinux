pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

RadioPanel {
    id: bluetooth

    objectName: "bluetoothPanel"
    title: "Bluetooth"
    subtitle: radioEnabled ? "2 dispositivos conectados" : "Conexões sem fio"
    glyph: "\ue1a7"
    disabledGlyph: "\ue1a9"
    disabledMessage: "Ative para conectar dispositivos."
    preferredHeight: 505

    property string notice
    readonly property var deviceGroups: [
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

        RadioRow {
            objectName: "bluetoothScan"
            Layout.fillWidth: true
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
