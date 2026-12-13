pragma ComponentBehavior: Bound
import QtQuick
import "appearance"

Rectangle {
    id: tag

    required property string text
    required property string fontFamily
    property bool compact: false
    property color labelColor: DesktopTheme.colors.foreground
    property real limit: 1000

    visible: text.length > 0
    implicitWidth: Math.min(limit, label.implicitWidth + 15)
    implicitHeight: label.implicitHeight + 7
    color: DesktopTheme.colors.frame
    border.color: DesktopTheme.colors.divider
    radius: Math.min(5, DesktopTheme.windowRadius)

    Text {
        id: label

        anchors.fill: parent
        anchors.leftMargin: 7
        anchors.rightMargin: 7
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.PlainText
        text: tag.text
        font.family: tag.fontFamily
        font.pixelSize: tag.compact ? 10 : 12
        color: tag.labelColor
        elide: Text.ElideRight
    }
}
