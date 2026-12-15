pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

ColumnLayout {
    id: details

    required property string fontFamily
    required property var entries

    Layout.fillWidth: true
    spacing: 1

    Repeater {
        model: details.entries

        Item {
            id: line

            required property var modelData

            Layout.fillWidth: true
            implicitHeight: Math.max(36, label.implicitHeight, value.implicitHeight)

            Text {
                id: label
                anchors.left: parent.left
                anchors.right: value.left
                anchors.rightMargin: ShellStyle.inlineGap
                anchors.verticalCenter: parent.verticalCenter
                text: line.modelData[0]
                textFormat: Text.PlainText
                color: DesktopTheme.colors.muted
                font.family: details.fontFamily
                font.pixelSize: ShellStyle.captionSize
                wrapMode: Text.Wrap
            }
            Text {
                id: value
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * 0.58
                text: line.modelData[1]
                textFormat: Text.PlainText
                color: DesktopTheme.colors.foreground
                font.family: details.fontFamily
                font.pixelSize: ShellStyle.captionSize
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.Wrap
            }
        }
    }
}
