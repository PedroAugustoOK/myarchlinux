pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

RowLayout {
    id: field

    required property var modelData
    required property string fontFamily
    property bool compact: false
    readonly property bool tokens: modelData[2] === "tokens"
    readonly property bool link: modelData[2] === "link" && /^https?:\/\//i.test(modelData[1])

    spacing: compact ? 6 : 12

    Text {
        Layout.preferredWidth: field.compact ? 85 : 133
        Layout.alignment: Qt.AlignTop
        text: field.modelData[0]
        textFormat: Text.PlainText
        color: DesktopTheme.colors.muted
        font.family: field.fontFamily
        font.pixelSize: field.compact ? 10 : 12
        wrapMode: Text.Wrap
    }

    Flow {
        id: tokenList
        visible: field.tokens
        Layout.fillWidth: true
        spacing: 4

        Repeater {
            model: field.tokens ? field.modelData[1].trim().split(/\s+/) : []
            delegate: PackageDetailTag {
                required property string modelData
                text: modelData
                fontFamily: field.fontFamily
                compact: field.compact
                limit: tokenList.width
            }
        }
    }

    Text {
        visible: !field.tokens
        Layout.fillWidth: true
        textFormat: Text.PlainText
        text: field.modelData[1]
        color: field.link && sourceLink.containsMouse ? DesktopTheme.colors.accent : DesktopTheme.colors.foreground
        font.family: field.fontFamily
        font.underline: field.link && sourceLink.containsMouse
        font.pixelSize: field.compact ? 10 : 13
        wrapMode: Text.WrapAnywhere

        MouseArea {
            id: sourceLink
            anchors.fill: parent
            enabled: field.link
            hoverEnabled: field.link
            cursorShape: Qt.PointingHandCursor
            onClicked: Qt.openUrlExternally(field.modelData[1])
        }
    }
}
