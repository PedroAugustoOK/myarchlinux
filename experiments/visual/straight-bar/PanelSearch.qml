pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "appearance"
import "ShellIcons.js" as Icons

TextField {
    id: search

    required property string textFamily
    required property string iconFamily
    property bool filled: false
    property bool framed: false
    property int iconInset: filled ? ShellStyle.rowInset : 2

    implicitHeight: 32
    leftPadding: filled ? 36 : 28
    rightPadding: ShellStyle.rowInset
    verticalAlignment: TextInput.AlignVCenter
    Accessible.name: placeholderText
    placeholderTextColor: DesktopTheme.colors.muted
    color: DesktopTheme.colors.foreground
    font.family: textFamily
    font.pixelSize: ShellStyle.textSize

    background: Item {
        Rectangle {
            objectName: "panelSearchFrame"
            anchors.fill: parent
            visible: search.filled
            radius: ShellStyle.controlRadius
            color: DesktopTheme.colors.tile
            border.width: search.framed ? (search.activeFocus ? ShellStyle.focusStroke : 1) : 0
            border.color: search.activeFocus ? DesktopTheme.colors.accent : DesktopTheme.colors.divider
        }
        Text {
            x: search.iconInset
            anchors.verticalCenter: parent.verticalCenter
            text: Icons.search
            color: DesktopTheme.colors.accent
            font.family: search.iconFamily
            font.pixelSize: ShellStyle.iconSize
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: search.activeFocus ? 2 : 1
            visible: !search.framed && (!search.filled || search.activeFocus)
            color: search.activeFocus ? DesktopTheme.colors.accent : DesktopTheme.colors.divider
        }
    }
}
