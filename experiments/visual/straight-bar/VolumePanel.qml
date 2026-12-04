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
                DevicePicker {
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
                    LevelControl {
                        objectName: "volumeOutput"
                        Accessible.name: "Volume da saída"
                        opacity: panel.muted ? 0.52 : 1
                        value: 68
                    }
                }

                SectionLabel { text: "Entrada" }
                DevicePicker {
                    objectName: "volumeInputDevice"
                    Accessible.name: "Dispositivo de entrada"
                    model: ["Microfone Demo", "Microfone USB Demo"]
                }
                LevelControl { objectName: "volumeInput"; Accessible.name: "Volume do microfone"; value: 80 }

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
                        LevelControl {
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

    component DevicePicker: ComboBox {
        id: picker

        Layout.fillWidth: true
        implicitHeight: 32
        leftPadding: 9
        rightPadding: 25
        font.family: panel.fontFamily
        font.pixelSize: 13
        palette.button: "#292633"
        palette.buttonText: panel.foreground
        palette.base: "#292633"
        palette.text: panel.foreground
        palette.highlight: "#51485f"
        palette.highlightedText: panel.foreground

        background: Rectangle {
            color: "#292633"
            radius: 8
            border.width: picker.activeFocus ? 1 : 0
            border.color: panel.accent
        }

        contentItem: Text {
            text: picker.displayText
            color: panel.foreground
            font: picker.font
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        indicator: Text {
            x: picker.width - width - 9
            y: (picker.height - height) / 2
            text: "▾"
            color: panel.accent
            font: picker.font
        }
    }

    component LevelControl: RowLayout {
        id: level

        property alias value: slider.value

        Layout.fillWidth: true
        spacing: 6

        Slider {
            id: slider

            Layout.fillWidth: true
            Accessible.name: level.Accessible.name
            to: 100
            stepSize: 1
            implicitHeight: 25

            background: Rectangle {
                x: slider.leftPadding
                y: (slider.height - height) / 2
                width: slider.availableWidth
                height: 5
                radius: height / 2
                color: "#51485f"

                Rectangle {
                    width: parent.width * slider.visualPosition
                    height: parent.height
                    radius: height / 2
                    color: panel.accent
                }
            }

            handle: Rectangle {
                x: slider.leftPadding + (slider.availableWidth - width) * slider.visualPosition
                y: (slider.height - height) / 2
                width: 12
                height: 14
                radius: 4
                color: panel.accent
                border.color: panel.foreground
                border.width: slider.activeFocus ? 1 : 0
            }
        }

        Text {
            Layout.preferredWidth: 41
            text: Math.round(slider.value) + "%"
            horizontalAlignment: Text.AlignRight
            color: panel.foreground
            font.family: panel.fontFamily
            font.pixelSize: 12
        }
    }
}
