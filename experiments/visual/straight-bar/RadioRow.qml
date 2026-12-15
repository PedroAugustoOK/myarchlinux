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
    property int textPixelSize: ShellStyle.textSize
    property int detailPixelSize: ShellStyle.captionSize
    property int glyphPixelSize: ShellStyle.iconSize
    property int textAlignment: Text.AlignLeft
    property color glyphColor: DesktopTheme.colors.accent
    property int trailingPixelSize: 17
    property bool selected: false
    property bool primaryAction: false
    property bool emphasizeSelection: false
    property bool showFocusOutline: true
    property bool outlineFocused: activeFocus
    property color focusOutlineColor: primaryAction ? DesktopTheme.colors.frame : DesktopTheme.colors.accent
    property color detailColor: selected ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
    property color textColor: primaryAction ? DesktopTheme.colors.frame : DesktopTheme.colors.foreground
    property color trailingColor: DesktopTheme.colors.accent
    property color fill: primaryAction ? DesktopTheme.colors.accent : "transparent"

    implicitHeight: detail ? 42 : 32
    topPadding: 4
    bottomPadding: 4
    leftPadding: ShellStyle.rowInset
    rightPadding: ShellStyle.rowInset

    background: Rectangle {
        radius: ShellStyle.controlRadius
        color: row.selected ? DesktopTheme.colors.selected
            : !row.primaryAction && (row.down || row.hovered) ? DesktopTheme.colors.tile : row.fill
        border.color: row.focusOutlineColor
        border.width: {
            if ((row.outlineFocused && row.showFocusOutline) || (row.primaryAction && row.down))
                return ShellStyle.focusStroke
            return row.primaryAction && row.enabled && row.hovered ? 1 : 0
        }

        Rectangle {
            objectName: "radioSelectionMarker"
            anchors.left: parent.left
            anchors.leftMargin: 2 * ShellStyle.focusStroke
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height - 2 * ShellStyle.rowInset
            width: ShellStyle.focusStroke
            color: row.glyphColor
            visible: row.selected && row.emphasizeSelection
        }
    }

    contentItem: RowLayout {
        spacing: ShellStyle.inlineGap

        Text {
            visible: row.glyph !== ""
            Layout.preferredWidth: Math.max(ShellStyle.iconColumn, implicitWidth)
            Layout.alignment: Qt.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            text: row.glyph
            color: row.glyphColor
            font.family: row.iconFamily
            font.pixelSize: row.glyphPixelSize
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: row.text
                textFormat: Text.PlainText
                color: row.textColor
                font.family: row.fontFamily
                font.pixelSize: row.textPixelSize
                font.weight: row.selected && row.emphasizeSelection ? Font.DemiBold : Font.Normal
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
            Layout.maximumWidth: Math.max(0, row.availableWidth / 2)
            elide: Text.ElideRight
            text: row.trailing
            textFormat: Text.PlainText
            color: row.trailingColor
            font.family: row.trailingFamily
            font.pixelSize: row.trailingPixelSize
        }
    }
}
