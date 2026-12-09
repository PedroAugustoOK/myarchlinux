pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

Item {
    id: banner
    required property string fontFamily
    property string title: ""
    property string message: ""
    // Negative values mean that no progress was supplied by the application.
    property real progress: -1
    implicitHeight: progress >= 0 ? 82 : 64

    PanelFrame { anchors.fill: parent }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 3

        Text {
            Layout.fillWidth: true
            text: banner.title
            textFormat: Text.PlainText
            color: DesktopTheme.colors.foreground
            font.family: banner.fontFamily
            font.pixelSize: 14
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            text: banner.message
            textFormat: Text.PlainText
            color: DesktopTheme.colors.muted
            font.family: banner.fontFamily
            font.pixelSize: 12
            elide: Text.ElideRight
        }
        Rectangle {
            objectName: "notificationBannerProgress"
            Layout.fillWidth: true
            Layout.topMargin: 5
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
