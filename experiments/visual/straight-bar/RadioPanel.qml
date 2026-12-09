pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    required property string title
    required property string radioName
    required property string glyph
    required property string disabledGlyph
    required property string disabledMessage
    required property Component body
    property string subtitle
    property bool radioEnabled: true
    property bool radioWritable: true
    property bool showBack: false
    property string statusMessage
    signal backRequested()
    signal powerRequested(bool enabled)
    property string disabledTitle: title + " desativado"
    property int preferredHeight: 520
    readonly property int preferredWidth: 384
    readonly property int panelHeight: radioEnabled ? preferredHeight : 172
    readonly property color raised: DesktopTheme.colors.raised
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color muted: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent

    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(panelHeight, parent.height - y - 8)
    padding: width < 330 ? 14 : 22
    focus: true
    closePolicy: Popup.CloseOnEscape

    function resetScroll() {
        scroll.resetScroll()
    }

    function focusHeader() {
        if (backButton.visible)
            backButton.forceActiveFocus()
        else if (radioSwitch.enabled)
            radioSwitch.forceActiveFocus()
        else
            panel.contentItem.forceActiveFocus()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 12

        RowLayout {
            spacing: 10

            RadioRow {
                id: backButton

                objectName: panel.objectName + "Back"
                Layout.preferredWidth: 32
                visible: panel.showBack
                text: "←"
                Accessible.name: qsTr("Voltar")
                fontFamily: panel.fontFamily
                onClicked: panel.backRequested()
            }

            Item {
                visible: !panel.showBack
                implicitWidth: 26
                implicitHeight: 34

                Text {
                    anchors.centerIn: parent
                    text: panel.glyph
                    color: panel.accent
                    font.family: panel.iconFamily
                    font.pixelSize: 22
                }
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
                    visible: text !== ""
                    color: panel.muted
                    font.family: panel.fontFamily
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }

            Switch {
                id: radioSwitch

                objectName: panel.objectName + "Toggle"
                visible: !panel.showBack
                checked: panel.radioEnabled
                enabled: panel.radioWritable
                opacity: enabled ? 1 : 0.6
                Accessible.name: panel.radioName
                onToggled: {
                    panel.powerRequested(checked)
                    // The backend remains authoritative even when a request fails.
                    checked = Qt.binding(() => panel.radioEnabled)
                }

                indicator: Rectangle {
                    implicitWidth: 46
                    implicitHeight: 24
                    y: (radioSwitch.height - height) / 2
                    color: radioSwitch.checked ? panel.accent : panel.raised
                    border.color: radioSwitch.checked ? panel.foreground : panel.accent
                    border.width: radioSwitch.activeFocus ? 2 : 0

                    Rectangle {
                        x: radioSwitch.checked ? parent.width - width - 4 : 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: width
                        color: radioSwitch.checked ? DesktopTheme.colors.frame : DesktopTheme.colors.muted
                    }
                }
            }
        }

        PanelScroll {
            id: scroll

            objectName: panel.objectName + "Scroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealFocus: panel.opened
            body: panel.radioEnabled ? panel.body : disabledBody
        }

        Text {
            Layout.fillWidth: true
            visible: panel.statusMessage !== ""
            text: panel.statusMessage
            color: panel.muted
            font.family: panel.fontFamily
            font.pixelSize: 11
            wrapMode: Text.Wrap
        }
    }

    Component {
        id: disabledBody

        Item {
            implicitHeight: 106
            objectName: panel.objectName + "Disabled"

            Column {
                anchors.centerIn: parent
                width: parent.width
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
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: panel.disabledMessage
                    color: panel.muted
                    font.family: panel.fontFamily
                    font.pixelSize: 11
                }
            }
        }
    }
}
