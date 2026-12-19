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
    property bool markSelection: false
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
        radius: ShellStyle.controlRadius
        color: picker.filled ? DesktopTheme.colors.tile : "transparent"
        border.width: picker.activeFocus ? ShellStyle.focusStroke : 0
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
        textFormat: Text.PlainText
        color: picker.markSelection && !picker.enabled ? DesktopTheme.colors.muted : picker.foreground
        font: picker.font
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: picker.alignRight ? Text.AlignRight : Text.AlignLeft
        elide: Text.ElideRight
    }

    indicator: Text {
        visible: picker.enabled || (!picker.filled && !picker.markSelection)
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
        readonly property bool applied: index === picker.currentIndex

        width: picker.popup.availableWidth
        implicitHeight: picker.markSelection ? ShellStyle.menuRowHeight : 30
        Binding on leftPadding {
            when: picker.markSelection
            value: ShellStyle.rowInset + 4
        }
        text: modelData
        font: picker.font
        highlighted: picker.highlightedIndex === index

        contentItem: Text {
            text: option.text
            textFormat: Text.PlainText
            font: option.font
            color: picker.foreground
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        background: Rectangle {
            radius: ShellStyle.controlRadius
            color: {
                if (option.highlighted || (picker.markSelection && option.applied))
                    return DesktopTheme.colors.selected
                if (option.hovered)
                    return picker.markSelection ? DesktopTheme.colors.tile : DesktopTheme.colors.selected
                return "transparent"
            }
            border.color: picker.accent
            border.width: picker.markSelection && option.highlighted ? ShellStyle.focusStroke : 0

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 2 * ShellStyle.focusStroke
                anchors.verticalCenter: parent.verticalCenter
                width: ShellStyle.focusStroke
                height: parent.height - 2 * ShellStyle.rowInset
                color: picker.accent
                visible: picker.markSelection && option.applied
            }
        }
    }

    popup: Popup {
        y: picker.height + 2
        width: picker.width
        implicitHeight: Math.min(list.contentHeight + 2 * padding, 152)
        margins: 4
        padding: ShellStyle.dropdownInset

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
