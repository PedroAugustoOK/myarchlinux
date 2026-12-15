import QtQuick
import "appearance"

PanelFrame {
    id: hint

    required property string fontFamily
    property string message: ""
    property real maximumWidth: 280
    // Layer-shell surfaces use whole logical pixels; round up before allocating
    // their size so fractional glyph advances never force an extra line.
    implicitWidth: Math.max(1, Math.min(maximumWidth, Math.ceil(label.implicitWidth + 20) + 2))
    implicitHeight: Math.ceil(label.implicitHeight + 16)
    clip: true

    Text {
        id: label
        objectName: "statusTooltipText"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 8
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        text: hint.message
        textFormat: Text.PlainText
        color: DesktopTheme.colors.foreground
        font.family: hint.fontFamily
        font.pixelSize: ShellStyle.captionSize
        wrapMode: Text.Wrap
    }
}
