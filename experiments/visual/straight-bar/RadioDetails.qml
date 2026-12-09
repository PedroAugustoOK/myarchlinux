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
            implicitHeight: 44

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 0
                anchors.rightMargin: 0
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    text: line.modelData[0]
                    color: DesktopTheme.colors.muted
                    font.family: details.fontFamily
                    font.pixelSize: 17
                    elide: Text.ElideRight
                }
                Text {
                    Layout.maximumWidth: line.width * 0.58
                    text: line.modelData[1]
                    color: DesktopTheme.colors.foreground
                    font.family: "monospace"
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                }
            }
        }
    }
}
