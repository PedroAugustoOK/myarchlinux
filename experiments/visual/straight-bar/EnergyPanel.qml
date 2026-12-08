pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property bool compact: parent.height < 230
    property bool desktopExample: false
    property Item profileControl

    objectName: "energyPanel"
    width: Math.min(364, parent.width - 16)
    height: Math.min(desktopExample ? 172 : 214, parent.height - 16)
    padding: compact ? 10 : 12
    focus: true
    closePolicy: Popup.CloseOnEscape

    onOpened: {
        scroll.resetScroll()
        profileControl?.forceActiveFocus()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.compact ? 3 : 6

        Text {
            text: qsTr("Energia e bateria")
            font.family: panel.fontFamily
            font.weight: Font.Medium
            font.pixelSize: 18
            color: panel.foreground
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 11

            Text {
                text: panel.desktopExample ? "\ue63c" : "\ue1a3"
                color: DesktopTheme.colors.accent
                font.family: panel.iconFamily
                font.pixelSize: 28
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    objectName: "energyReading"
                    text: panel.desktopExample ? qsTr("Alimentação CA") : "72%"
                    color: panel.foreground
                    font.family: panel.fontFamily
                    font.weight: Font.Medium
                    font.pixelSize: panel.desktopExample ? 18 : panel.compact ? 23 : 26
                }

                Text {
                    Layout.fillWidth: true
                    text: panel.desktopExample ? qsTr("Sem bateria")
                        : qsTr("Carregando · faltam 2 h 14 min")
                    color: panel.secondary
                    font.family: panel.fontFamily
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: DesktopTheme.colors.divider
        }

        PanelScroll {
            id: scroll

            objectName: "energyScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true

            body: ColumnLayout {
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Modo de energia")
                        font.family: panel.fontFamily
                        font.pixelSize: 13
                        color: panel.foreground
                    }

                    PanelPicker {
                        id: profile

                        objectName: "energyProfile"
                        Layout.fillWidth: false
                        Layout.preferredWidth: 126
                        Accessible.name: qsTr("Modo de energia")
                        fontFamily: panel.fontFamily
                        model: [qsTr("Economia"), qsTr("Equilibrado"), qsTr("Desempenho")]
                        currentIndex: 1
                        Component.onCompleted: panel.profileControl = profile
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: !panel.desktopExample

                    Text {
                        text: qsTr("Limite de carga")
                        font.family: panel.fontFamily
                        font.pixelSize: 13
                        color: panel.foreground
                    }

                    PanelLevel {
                        objectName: "energyChargeLimit"
                        Accessible.name: qsTr("Limite de carga")
                        fontFamily: panel.fontFamily
                        square: true
                        minimumValue: 50
                        value: 80
                    }
                }
            }
        }

        RadioRow {
            objectName: "energyDesktopExample"
            Layout.alignment: Qt.AlignRight
            implicitHeight: panel.compact ? 28 : 32
            fontFamily: panel.fontFamily
            text: panel.desktopExample ? qsTr("Ver exemplo com bateria") : qsTr("Ver exemplo sem bateria")
            onClicked: panel.desktopExample = !panel.desktopExample
        }
    }
}
