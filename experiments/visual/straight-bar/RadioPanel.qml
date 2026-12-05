pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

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
    signal backRequested()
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
        viewport.contentY = 0
    }

    function focusHeader() {
        if (backButton.visible)
            backButton.forceActiveFocus()
        else if (radioSwitch.enabled)
            radioSwitch.forceActiveFocus()
        else
            panel.contentItem.forceActiveFocus()
    }

    function revealFocusedItem() {
        const focused = viewport.popupWindow?.activeFocusItem
        if (!panel.opened || !focused || !bodyLoader.item)
            return

        // The header and other popups are outside the scrolling body.
        let ancestor = focused
        while (ancestor && ancestor !== bodyLoader.item)
            ancestor = ancestor.parent
        if (!ancestor)
            return

        const top = focused.mapToItem(viewport.contentItem, 0, 0).y
        const bottom = top + focused.height
        if (top < viewport.contentY)
            viewport.contentY = Math.max(0, top)
        else if (bottom > viewport.contentY + viewport.height)
            viewport.contentY = Math.max(0, Math.min(viewport.contentHeight - viewport.height, bottom - viewport.height))
    }

    Connections {
        target: viewport.popupWindow
        function onActiveFocusItemChanged() {
            panel.revealFocusedItem()
        }
    }

    background: Rectangle {
        color: panel.surface
        border.color: "#51485f"
    }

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
                cornerRadius: 0
                focusBorderWidth: 2
                onClicked: panel.backRequested()
            }

            Rectangle {
                visible: !panel.showBack
                implicitWidth: 34
                implicitHeight: 34
                color: panel.raised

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
                Accessible.name: panel.radioName
                onToggled: panel.radioEnabled = checked

                indicator: Rectangle {
                    implicitWidth: 40
                    implicitHeight: 22
                    y: (radioSwitch.height - height) / 2
                    color: radioSwitch.checked ? panel.accent : "#51485e"
                    border.color: radioSwitch.checked ? panel.foreground : panel.accent
                    border.width: radioSwitch.activeFocus ? 2 : 0

                    Rectangle {
                        x: radioSwitch.checked ? parent.width - width - 4 : 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: width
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
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            contentItem: Flickable {
                id: viewport
                readonly property var popupWindow: Window.window

                contentWidth: width
                contentHeight: bodyLoader.height
                boundsBehavior: Flickable.StopAtBounds

                Loader {
                    id: bodyLoader

                    width: viewport.width
                    sourceComponent: panel.radioEnabled ? panel.body : disabledBody
                }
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
