pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Button {
    id: row

    required property string fontFamily
    property string iconFamily: fontFamily
    property string glyph
    property string detail
    property string trailing
    property int trailingPixelSize: 17
    property bool selected: false
    property color detailColor: "#b2a8bf"
    property color textColor: "#e9e1f1"
    property color trailingColor: "#cbb8f4"
    property color fill: "transparent"

    implicitHeight: detail ? 39 : 32
    topPadding: 4
    bottomPadding: 4
    leftPadding: 9
    rightPadding: 9

    background: Rectangle {
        color: row.selected ? "#393047" : row.down || row.hovered ? "#292633" : row.fill
        border.color: "#cbb8f4"
        border.width: row.activeFocus ? 2 : 0

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 2
            visible: row.selected
            color: "#cbb8f4"
        }
    }

    contentItem: RowLayout {
        spacing: 8

        Text {
            visible: row.glyph !== ""
            text: row.glyph
            color: "#cbb8f4"
            font.family: row.iconFamily
            font.pixelSize: 17
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: row.text
                textFormat: Text.PlainText
                color: row.textColor
                font.family: row.fontFamily
                font.pixelSize: 13
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: row.detail !== ""
                text: row.detail
                textFormat: Text.PlainText
                color: row.detailColor
                font.family: row.fontFamily
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        Text {
            visible: row.trailing !== ""
            text: row.trailing
            textFormat: Text.PlainText
            color: row.trailingColor
            font.family: row.fontFamily
            font.pixelSize: row.trailingPixelSize
        }
    }
}
