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
    property bool interactive: true
    property int groupCount: 0
    property real progress: -1
    readonly property bool compact: width < 340
    readonly property bool hasProgress: Number.isFinite(progress) && progress >= 0
    readonly property int progressValue: hasProgress ? Math.min(100, Math.round(progress)) : 0
    signal activated()
    signal hoverChanged(bool hovered)
    implicitHeight: hasProgress ? 98 : 84
    Accessible.role: interactive ? Accessible.Button : Accessible.AlertMessage
    Accessible.name: title || qsTr("Notificação")
    Accessible.description: [critical ? qsTr("Urgente") : "", message,
        groupCount > 0 ? qsTr("Avisos da mesma origem · %1").arg(groupCount) : "",
        hasProgress ? qsTr("Progresso · %1%").arg(progressValue) : ""].filter(Boolean).join("\n")
    Accessible.onPressAction: if (interactive) activated()

    PanelFrame {
        anchors.fill: parent
        border.color: banner.critical ? DesktopTheme.colors.error : DesktopTheme.colors.accent
    }

    TapHandler { enabled: banner.interactive; onTapped: banner.activated() }
    HoverHandler { enabled: banner.interactive; onHoveredChanged: banner.hoverChanged(hovered) }

    RowLayout {
        anchors.fill: parent
        anchors.margins: banner.compact ? ShellStyle.compactInset : ShellStyle.panelInset
        anchors.topMargin: ShellStyle.compactInset
        anchors.bottomMargin: ShellStyle.compactInset
        spacing: ShellStyle.inlineGap

        NotificationAvatar {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: banner.compact ? 34 : 40
            Layout.preferredHeight: banner.compact ? 34 : 40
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
                spacing: ShellStyle.inlineGap
                Text {
                    Layout.fillWidth: true
                    text: banner.title
                    textFormat: Text.PlainText
                    color: DesktopTheme.colors.foreground
                    font.family: banner.fontFamily
                    font.pixelSize: ShellStyle.textSize
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }
                Text {
                    objectName: "notificationBannerUrgency"
                    visible: banner.critical
                    text: qsTr("Urgente")
                    color: DesktopTheme.colors.error
                    font.family: banner.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                }
                Text {
                    objectName: "notificationGroupCount"
                    visible: banner.groupCount > 0
                    text: "+" + banner.groupCount
                    color: DesktopTheme.colors.muted
                    font.family: banner.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                }
            }
            Text {
                objectName: "notificationBannerMessage"
                Layout.fillWidth: true
                Layout.fillHeight: true
                text: banner.message
                textFormat: Text.PlainText
                color: DesktopTheme.colors.muted
                font.family: banner.fontFamily
                font.pixelSize: ShellStyle.captionSize
                elide: Text.ElideRight
                maximumLineCount: 2
                wrapMode: Text.Wrap
            }
            RowLayout {
                Layout.fillWidth: true
                visible: banner.hasProgress
                spacing: ShellStyle.inlineGap

                Rectangle {
                    objectName: "notificationBannerProgress"
                    Layout.fillWidth: true
                    implicitHeight: 4
                    color: DesktopTheme.colors.divider
                    Rectangle {
                        width: parent.width * banner.progressValue / 100
                        height: parent.height
                        color: DesktopTheme.colors.accent
                    }
                }

                Text {
                    objectName: "notificationBannerProgressValue"
                    text: qsTr("%1%").arg(banner.progressValue)
                    color: DesktopTheme.colors.foreground
                    font.family: banner.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                }
            }
        }
    }
}
