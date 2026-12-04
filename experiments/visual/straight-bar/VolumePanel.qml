pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    readonly property int preferredHeight: 400
    readonly property color foreground: "#e9e1f1"
    readonly property color accent: "#cbb8f4"
    property bool muted: false

    objectName: "volumePanel"
    width: Math.min(384, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape

    background: Rectangle {
        color: "#1d1b25"
        border.color: "#51485f"
        radius: 16
    }

    contentItem: ColumnLayout {
        spacing: 10

        RowLayout {
            spacing: 10

            Text {
                text: "\ue050"
                color: panel.accent
                font.family: panel.iconFamily
                font.pixelSize: 25
            }
            Text {
                text: "Volume"
                font.family: panel.fontFamily
                font.weight: Font.Medium
                font.pixelSize: 20
                color: panel.foreground
            }
        }

        ScrollView {
            id: scroll

            objectName: "volumeScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth
            contentHeight: sections.implicitHeight
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            ColumnLayout {
                id: sections
                width: scroll.availableWidth
                spacing: 8

                SectionLabel { text: "Saída" }
                PanelPicker {
                    fontFamily: panel.fontFamily
                    objectName: "volumeOutputDevice"
                    Accessible.name: "Dispositivo de saída"
                    model: ["Fones Demo", "Alto-falantes Demo"]
                }

                RowLayout {
                    Layout.fillWidth: true

                    RadioRow {
                        objectName: "volumeMute"
                        Layout.preferredWidth: 94
                        text: panel.muted ? "Reativar som" : "Silenciar"
                        fontFamily: panel.fontFamily
                        onClicked: panel.muted = !panel.muted
                    }
                    PanelLevel {
                        fontFamily: panel.fontFamily
                        objectName: "volumeOutput"
                        Accessible.name: "Volume da saída"
                        opacity: panel.muted ? 0.52 : 1
                        value: 68
                    }
                }

                SectionLabel { text: "Entrada" }
                PanelPicker {
                    fontFamily: panel.fontFamily
                    objectName: "volumeInputDevice"
                    Accessible.name: "Dispositivo de entrada"
                    model: ["Microfone Demo", "Microfone USB Demo"]
                }
                PanelLevel {
                    fontFamily: panel.fontFamily
                    objectName: "volumeInput"
                    Accessible.name: "Volume do microfone"
                    value: 80
                }

                SectionLabel { text: "Aplicativos" }
                Repeater {
                    model: [
                        { name: "Navegador Demo", level: 80 },
                        { name: "Música Demo", level: 45 },
                        { name: "Conversa Demo", level: 100 }
                    ]

                    RowLayout {
                        id: app

                        required property var modelData
                        Layout.fillWidth: true
                        Text {
                            Layout.preferredWidth: 105
                            text: app.modelData.name
                            color: panel.foreground
                            font.family: panel.fontFamily
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                        PanelLevel {
                            fontFamily: panel.fontFamily
                            objectName: "volumeApp-" + app.modelData.name
                            Accessible.name: app.modelData.name
                            value: app.modelData.level
                        }
                    }
                }
            }
        }
    }

    component SectionLabel: Text {
        font.family: panel.fontFamily
        font.weight: Font.Medium
        font.pixelSize: 13
        color: panel.foreground
    }
}
