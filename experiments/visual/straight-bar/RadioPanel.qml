pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    required property string title
    required property string glyph
    required property string disabledGlyph
    required property string disabledMessage
    required property Component body
    property string subtitle
    property bool radioEnabled: true
    property bool radioWritable: true
    property string disabledTitle: title + " desativado"
    property int preferredHeight: 520
    readonly property int preferredWidth: 384
    readonly property int panelHeight: radioEnabled ? preferredHeight : 172
    readonly property color surface: "#1d1b25"
    readonly property color tile: "#292633"
    readonly property color raised: "#383045"
    readonly property color foreground: "#e9e1f1"
    readonly property color muted: "#b2a8bf"
    readonly property color accent: "#cbb8f4"

    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(panelHeight, parent.height - y - 8)
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape

    function resetScroll() {
        const viewport = scroll.contentItem as Flickable
        if (viewport)
            viewport.contentY = 0
    }

    background: Rectangle {
        radius: 16
        color: panel.surface
        border.color: "#51485f"
    }

    contentItem: ColumnLayout {
        spacing: 12

        RowLayout {
            spacing: 10

            Text {
                text: panel.glyph
                color: panel.accent
                font.family: panel.iconFamily
                font.pixelSize: 25
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    Layout.fillWidth: true
                    text: panel.title
                    color: panel.foreground
                    font.family: panel.fontFamily
                    font.pixelSize: 20
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: panel.subtitle
                    color: panel.muted
                    font.family: panel.fontFamily
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }

            Switch {
                id: radioSwitch

                objectName: panel.objectName + "Toggle"
                checked: panel.radioEnabled
                enabled: panel.radioWritable
                opacity: enabled ? 1 : 0.6
                Accessible.name: panel.title
                onToggled: panel.radioEnabled = checked

                indicator: Rectangle {
                    implicitWidth: 40
                    implicitHeight: 22
                    y: (radioSwitch.height - height) / 2
                    radius: height / 2
                    color: radioSwitch.checked ? panel.accent : "#51485e"
                    border.color: panel.accent
                    border.width: radioSwitch.activeFocus ? 1 : 0

                    Rectangle {
                        x: radioSwitch.checked ? parent.width - width - 4 : 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: width
                        radius: width / 2
                        color: radioSwitch.checked ? "#332842" : "#b2a8bf"
                    }
                }
            }
        }

        ScrollView {
            id: scroll

            objectName: panel.objectName + "Scroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth
            contentHeight: bodyLoader.height
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            Loader {
                id: bodyLoader
                width: scroll.availableWidth
                sourceComponent: panel.radioEnabled ? panel.body : disabledBody
            }
        }
    }

    Component {
        id: disabledBody

        Item {
            implicitHeight: 106
            objectName: panel.objectName + "Disabled"

            Column {
                anchors.centerIn: parent
                spacing: 6

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: panel.disabledGlyph
                    color: panel.accent
                    font.family: panel.iconFamily
                    font.pixelSize: 27
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: panel.disabledTitle
                    color: panel.foreground
                    font.family: panel.fontFamily
                    font.pixelSize: 13
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: panel.disabledMessage
                    color: panel.muted
                    font.family: panel.fontFamily
                    font.pixelSize: 11
                }
            }
        }
    }
}
