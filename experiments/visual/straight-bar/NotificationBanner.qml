pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

Item {
    id: banner
    required property string fontFamily
    property string iconFamily: "sans-serif"
    property string title: ""
    property string message: ""
    property string imageSource: ""
    property string iconSource: ""
    property string initials: ""
    property string glyph: "\ue7f5"
    property bool critical: false
    property int groupCount: 0
    property real progress: -1
    signal activated()
    signal hoverChanged(bool hovered)
    implicitHeight: progress >= 0 ? 98 : 84

    PanelFrame {
        anchors.fill: parent
        border.color: banner.critical ? DesktopTheme.colors.error : DesktopTheme.colors.accent
    }

    TapHandler { onTapped: banner.activated() }
    HoverHandler { onHoveredChanged: banner.hoverChanged(hovered) }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        NotificationAvatar {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            fontFamily: banner.fontFamily
            iconFamily: banner.iconFamily
            imageSource: banner.imageSource
            iconSource: banner.iconSource
            initials: banner.initials
            glyph: banner.glyph
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 3
            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: banner.title
                    textFormat: Text.PlainText
                    color: DesktopTheme.colors.foreground
                    font.family: banner.fontFamily
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }
                Text {
                    objectName: "notificationGroupCount"
                    visible: banner.groupCount > 0
                    text: "+" + banner.groupCount
                    color: DesktopTheme.colors.muted
                    font.family: banner.fontFamily
                    font.pixelSize: 12
                }
            }
            Text {
                Layout.fillWidth: true
                Layout.fillHeight: true
                text: banner.message
                textFormat: Text.PlainText
                color: DesktopTheme.colors.muted
                font.family: banner.fontFamily
                font.pixelSize: 13
                elide: Text.ElideRight
                maximumLineCount: 2
                wrapMode: Text.Wrap
            }
            Rectangle {
                objectName: "notificationBannerProgress"
                Layout.fillWidth: true
                implicitHeight: 4
                visible: banner.progress >= 0
                color: DesktopTheme.colors.divider
                Rectangle {
                    width: parent.width * Math.max(0, Math.min(100, banner.progress)) / 100
                    height: parent.height
                    color: DesktopTheme.colors.accent
                }
            }
        }
    }
}
