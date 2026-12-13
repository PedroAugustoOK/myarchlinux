pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Button {
    id: row

    required property string fontFamily
    property string iconFamily: fontFamily
    property string glyph
    property string detail
    property string trailing
    property string trailingFamily: fontFamily
    property int textPixelSize: 13
    property int detailPixelSize: 11
    property int glyphPixelSize: 17
    property int textAlignment: Text.AlignLeft
    property color glyphColor: DesktopTheme.colors.accent
    property int trailingPixelSize: 17
    property bool selected: false
    property bool showFocusOutline: true
    property color detailColor: DesktopTheme.colors.muted
    property color textColor: DesktopTheme.colors.foreground
    property color trailingColor: DesktopTheme.colors.accent
    property color fill: "transparent"

    implicitHeight: detail ? 39 : 32
    topPadding: 4
    bottomPadding: 4
    leftPadding: 9
    rightPadding: 9

    background: Rectangle {
        color: row.selected ? DesktopTheme.colors.selected : row.down || row.hovered ? DesktopTheme.colors.tile : row.fill
        border.color: DesktopTheme.colors.accent
        border.width: row.activeFocus && row.showFocusOutline ? 2 : 0

    }

    contentItem: RowLayout {
        spacing: 8

        Text {
            visible: row.glyph !== ""
            text: row.glyph
            color: row.glyphColor
            font.family: row.iconFamily
            font.pixelSize: row.glyphPixelSize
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
                font.pixelSize: row.textPixelSize
                horizontalAlignment: row.textAlignment
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: row.detail !== ""
                text: row.detail
                textFormat: Text.PlainText
                color: row.detailColor
                font.family: row.fontFamily
                font.pixelSize: row.detailPixelSize
                elide: Text.ElideRight
            }
        }

        Text {
            visible: row.trailing !== ""
            text: row.trailing
            textFormat: Text.PlainText
            color: row.trailingColor
            font.family: row.trailingFamily
            font.pixelSize: row.trailingPixelSize
        }
    }
}
