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
    height: Math.min(desktopExample ? 210 : 320, parent.height - 16)
    padding: compact ? 10 : 22
    focus: true
    closePolicy: Popup.CloseOnEscape

    onOpened: {
        scroll.resetScroll()
        profileControl?.forceActiveFocus()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.compact ? 3 : 9

        RowLayout {
            Layout.fillWidth: true
            spacing: 11

            Text {
                objectName: "energyReading"
                text: panel.desktopExample ? qsTr("Alimentação CA") : "72%"
                color: panel.foreground
                font.family: panel.fontFamily
                font.weight: Font.Medium
                font.pixelSize: panel.desktopExample ? 18 : panel.compact ? 26 : 42
            }

            Text {
                text: panel.desktopExample ? "\ue63c" : "\ue1a3"
                color: DesktopTheme.colors.accent
                font.family: panel.iconFamily
                font.pixelSize: 22
            }
            Item { Layout.fillWidth: true }
        }

        Text {
            Layout.fillWidth: true
            text: panel.desktopExample ? qsTr("Sem bateria") : qsTr("Carregando · faltam 2 h 14 min")
            color: panel.secondary
            font.family: "monospace"
            font.pixelSize: panel.compact ? 11 : 14
            wrapMode: Text.WordWrap
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 5
            color: DesktopTheme.colors.divider
            visible: !panel.desktopExample

            Rectangle {
                width: parent.width * 0.72
                height: parent.height
                color: DesktopTheme.colors.accent
            }
        }

        PanelScroll {
            id: scroll

            objectName: "energyScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true

            body: ColumnLayout {
                spacing: panel.compact ? 4 : 12

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Modo")
                        font.family: panel.fontFamily
                        font.pixelSize: 13
                        color: panel.secondary
                    }

                    Text {
                        text: profile.labels[profile.currentIndex]
                        font.family: "monospace"
                        font.pixelSize: 13
                        color: DesktopTheme.colors.accent
                    }
                }

                FocusScope {
                    id: profile
                    objectName: "energyProfile"
                    Layout.fillWidth: true
                    implicitHeight: panel.compact ? 28 : 40
                    activeFocusOnTab: true
                    property int currentIndex: 1
                    readonly property var labels: [qsTr("Economia"), qsTr("Equilibrado"), qsTr("Desempenho")]
                    readonly property var glyphs: ["♧", "⚖", "↗"]
                    Accessible.role: Accessible.Slider
                    Accessible.name: qsTr("Modo de energia")
                    Accessible.description: labels[currentIndex]
                    Keys.onDownPressed: currentIndex = Math.min(2, currentIndex + 1)
                    Keys.onRightPressed: currentIndex = Math.min(2, currentIndex + 1)
                    Keys.onUpPressed: currentIndex = Math.max(0, currentIndex - 1)
                    Keys.onLeftPressed: currentIndex = Math.max(0, currentIndex - 1)
                    Component.onCompleted: panel.profileControl = profile

                    Row {
                        anchors.fill: parent
                        Repeater {
                            model: profile.labels
                            delegate: Button {
                                required property int index
                                required property string modelData
                                width: profile.width / 3
                                height: profile.height
                                focusPolicy: Qt.NoFocus
                                Accessible.name: modelData
                                Accessible.checkable: true
                                Accessible.checked: profile.currentIndex === index
                                onClicked: profile.currentIndex = index
                                background: Rectangle {
                                    color: profile.currentIndex === index ? DesktopTheme.colors.frame : DesktopTheme.colors.tile
                                    border.width: profile.currentIndex === index ? 1 : 0
                                    border.color: DesktopTheme.colors.accent
                                }
                                contentItem: Text {
                                    text: profile.glyphs[index]
                                    color: profile.currentIndex === index ? DesktopTheme.colors.accent : panel.secondary
                                    font.pixelSize: 20
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    visible: !panel.desktopExample

                    Text {
                        text: qsTr("Limite de carga")
                        font.family: panel.fontFamily
                        font.pixelSize: 13
                        color: panel.secondary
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
