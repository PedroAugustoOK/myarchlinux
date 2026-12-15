pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

RowLayout {
    id: heading

    required property string title
    required property string fontFamily
    property string iconFamily
    property string glyph
    property int lineLimit: 1

    spacing: ShellStyle.inlineGap
    implicitHeight: Math.max(ShellStyle.headingHeight, label.implicitHeight)

    Text {
        visible: heading.glyph !== ""
        Layout.preferredWidth: ShellStyle.iconColumn
        Layout.alignment: Qt.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        text: heading.glyph
        color: DesktopTheme.colors.accent
        font.family: heading.iconFamily
        font.pixelSize: ShellStyle.iconSize
    }

    Text {
        id: label

        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.alignment: Qt.AlignVCenter
        text: heading.title
        textFormat: Text.PlainText
        wrapMode: heading.lineLimit > 1 ? Text.Wrap : Text.NoWrap
        maximumLineCount: heading.lineLimit
        elide: Text.ElideRight
        color: DesktopTheme.colors.foreground
        font.family: heading.fontFamily
        font.pixelSize: ShellStyle.titleSize
        font.weight: Font.Medium
    }
}
