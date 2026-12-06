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
    property int cornerRadius: 8
    property int focusBorderWidth: 1
    property bool iconTile: false
    property bool selected: false
    property color detailColor: "#b2a8bf"
    property color textColor: "#e9e1f1"
    property color trailingColor: "#cbb8f4"
    property color fill: "#292633"

    implicitHeight: detail ? 39 : 32
    topPadding: 4
    bottomPadding: 4
    leftPadding: 9
    rightPadding: 9

    background: Rectangle {
        radius: row.cornerRadius
        color: row.down || row.hovered ? "#423650" : row.selected ? "#514262" : row.fill
        border.color: "#cbb8f4"
        border.width: row.activeFocus ? row.focusBorderWidth : 0
    }

    contentItem: RowLayout {
        spacing: 8

        Rectangle {
            visible: row.glyph !== ""
            Layout.preferredWidth: row.iconTile ? 26 : leadingIcon.implicitWidth
            Layout.preferredHeight: row.iconTile ? 26 : leadingIcon.implicitHeight
            radius: row.cornerRadius
            color: row.iconTile ? "#514262" : "transparent"

            Text {
                id: leadingIcon

                anchors.centerIn: parent
                text: row.glyph
                color: "#cbb8f4"
                font.family: row.iconFamily
                font.pixelSize: 17
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: row.text
                color: row.textColor
                font.family: row.fontFamily
                font.pixelSize: 13
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: row.detail !== ""
                text: row.detail
                color: row.detailColor
                font.family: row.fontFamily
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        Text {
            visible: row.trailing !== ""
            text: row.trailing
            color: row.trailingColor
            font.family: row.fontFamily
            font.pixelSize: row.trailingPixelSize
        }
    }
}
