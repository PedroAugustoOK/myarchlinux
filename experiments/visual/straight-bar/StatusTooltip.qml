import QtQuick
import "appearance"

PanelFrame {
    id: hint

    required property string fontFamily
    property string message: ""
    property real maximumWidth: 280
    implicitWidth: Math.max(1, Math.min(maximumWidth, label.implicitWidth + 20))
    implicitHeight: label.implicitHeight + 16
    clip: true

    Text {
        id: label
        objectName: "statusTooltipText"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        text: hint.message
        textFormat: Text.PlainText
        color: DesktopTheme.colors.foreground
        font.family: hint.fontFamily
        font.pixelSize: 12
        wrapMode: Text.Wrap
        maximumLineCount: 3
        elide: Text.ElideRight
    }
}
