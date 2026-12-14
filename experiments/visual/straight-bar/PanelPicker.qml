pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

ComboBox {
    id: picker

    required property string fontFamily
    property bool filled: false
    property bool underline: true
    property bool alignRight: false
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color accent: DesktopTheme.colors.accent

    Layout.fillWidth: true
    implicitHeight: 32
    leftPadding: ShellStyle.rowInset
    rightPadding: 25
    font.family: picker.fontFamily
    font.pixelSize: ShellStyle.textSize
    palette.button: DesktopTheme.colors.tile
    palette.buttonText: picker.foreground
    palette.base: DesktopTheme.colors.tile
    palette.text: picker.foreground
    palette.highlight: DesktopTheme.colors.border
    palette.highlightedText: picker.foreground

    background: Rectangle {
        color: picker.filled ? DesktopTheme.colors.tile : "transparent"
        border.width: picker.activeFocus ? 2 : 0
        border.color: picker.accent

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            visible: picker.underline && !picker.activeFocus && !picker.filled
            color: DesktopTheme.colors.divider
        }
    }

    contentItem: Text {
        text: picker.displayText
        color: picker.foreground
        font: picker.font
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: picker.alignRight ? Text.AlignRight : Text.AlignLeft
        elide: Text.ElideRight
    }

    indicator: Text {
        visible: picker.enabled || !picker.filled
        x: picker.width - width - ShellStyle.rowInset
        y: (picker.height - height) / 2
        text: "▾"
        color: picker.accent
        font: picker.font
    }

    delegate: ItemDelegate {
        id: option

        required property int index
        required property string modelData

        width: picker.popup.availableWidth
        implicitHeight: 30
        text: modelData
        font: picker.font
        highlighted: picker.highlightedIndex === index

        contentItem: Text {
            text: option.text
            font: option.font
            color: picker.foreground
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        background: Rectangle {
            color: option.highlighted || option.hovered ? DesktopTheme.colors.selected : "transparent"
        }
    }

    popup: Popup {
        y: picker.height + 2
        width: picker.width
        implicitHeight: Math.min(list.contentHeight + 2, 152)
        margins: 4
        padding: 1

        contentItem: ListView {
            id: list

            clip: true
            model: picker.delegateModel
            currentIndex: picker.highlightedIndex
            ScrollBar.vertical: ScrollBar {}
        }

        background: PanelFrame {}
    }
}
