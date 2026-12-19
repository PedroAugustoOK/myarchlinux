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
    Component.onCompleted: {
        // Qt 6.12 lets hover and the keyboard cursor move independently.
        if ("highlightOnHover" in picker)
            picker.highlightOnHover = false
    }

    background: Rectangle {
        radius: ShellStyle.controlRadius
        color: picker.filled ? DesktopTheme.colors.tile : "transparent"
        border.width: picker.activeFocus && !picker.popup.visible ? ShellStyle.focusStroke : 0
        border.color: ShellStyle.menuFocusInk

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
        leftPadding: ShellStyle.rowInset
        rightPadding: ShellStyle.rowInset
        hoverEnabled: true
        text: modelData
        font: picker.font
        highlighted: picker.highlightedIndex === index
        Accessible.role: Accessible.RadioButton
        Accessible.checkable: true
        Accessible.checked: applied
        Accessible.name: modelData

        contentItem: RowLayout {
            spacing: ShellStyle.inlineGap
            Text {
                Layout.fillWidth: true
                text: option.text
                textFormat: Text.PlainText
                font: option.font
                color: picker.foreground
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                objectName: "pickerAppliedMark"
                Layout.preferredWidth: ShellStyle.captionSize
                opacity: option.applied ? 1 : 0
                Accessible.ignored: true
                text: "✓"
                horizontalAlignment: Text.AlignHCenter
                font: option.font
                color: picker.foreground
            }
        }

        background: Rectangle {
            radius: ShellStyle.controlRadius
            color: option.applied ? DesktopTheme.colors.selected
                : option.hovered ? DesktopTheme.colors.tile : "transparent"
            border.color: ShellStyle.menuFocusInk
            border.width: option.highlighted ? ShellStyle.focusStroke : 0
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
