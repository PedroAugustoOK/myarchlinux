pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: details

    required property string fontFamily
    required property var entries

    Layout.fillWidth: true
    spacing: 1

    Repeater {
        model: details.entries

        Rectangle {
            id: line

            required property var modelData

            Layout.fillWidth: true
            implicitHeight: 30
            color: "#292633"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 9
                anchors.rightMargin: 9
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    text: line.modelData[0]
                    color: "#b2a8bf"
                    font.family: details.fontFamily
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
                Text {
                    Layout.maximumWidth: line.width * 0.58
                    text: line.modelData[1]
                    color: "#e9e1f1"
                    font.family: details.fontFamily
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                }
            }
        }
    }
}
