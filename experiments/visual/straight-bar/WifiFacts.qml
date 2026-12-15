pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

ColumnLayout {
    id: facts
    required property var entries
    required property string fontFamily
    Layout.fillWidth: true
    spacing: 5

    PanelDivider {}

    Repeater {
        model: facts.entries
        RowLayout {
            id: fact
            required property var modelData
            Layout.fillWidth: true
            spacing: ShellStyle.inlineGap

            Text {
                Layout.fillWidth: true
                Layout.preferredWidth: 82
                Layout.alignment: Qt.AlignTop
                text: fact.modelData[0]
                textFormat: Text.PlainText
                color: DesktopTheme.colors.muted
                font.family: facts.fontFamily
                font.pixelSize: ShellStyle.captionSize
                wrapMode: Text.Wrap
            }

            TextEdit {
                Layout.preferredWidth: 138
                Layout.minimumWidth: 0
                Layout.fillWidth: true
                text: fact.modelData[1]
                textFormat: TextEdit.PlainText
                readOnly: true
                selectByMouse: true
                wrapMode: TextEdit.Wrap
                horizontalAlignment: TextEdit.AlignRight
                color: DesktopTheme.colors.foreground
                selectionColor: DesktopTheme.colors.accent
                selectedTextColor: DesktopTheme.colors.frame
                font.family: "monospace"
                font.pixelSize: ShellStyle.captionSize
            }
        }
    }
}
