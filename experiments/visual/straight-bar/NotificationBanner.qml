pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Item {
    id: banner
    required property string fontFamily
    property string iconFamily: "sans-serif"
    property string title: ""
    property string message: ""
    property string origin: ""
    property string entryId: ""
    property string previousEntryId: ""
    property string imageSource: ""
    property string iconSource: ""
    property string initials: ""
    property string glyph: "\ue7f5"
    property bool critical: false
    property bool interactive: true
    property bool animateUpdates: true
    property int groupCount: 0
    property bool showStack: true
    property bool dismissSource: false
    property real progress: -1
    readonly property bool compact: width < 340
    readonly property bool hasProgress: Number.isFinite(progress) && progress >= 0
    readonly property int progressValue: hasProgress ? Math.min(100, Math.round(progress)) : 0
    readonly property int inset: ShellStyle.compactInset
    readonly property int stackDepth: showStack ? Math.min(2, Math.max(0, groupCount)) : 0
    readonly property int stackInset: stackDepth * 4
    signal activated()
    signal contextDismissed()
    signal dismissed()
    implicitHeight: content.implicitHeight + 2 * inset + stackInset
    Accessible.role: interactive ? Accessible.Button : Accessible.AlertMessage
    Accessible.name: title || qsTr("Notificação")
    Accessible.description: [critical ? qsTr("Urgente") : "", origin, message,
        groupCount > 0 ? qsTr("Avisos da mesma origem · %1").arg(groupCount) : "",
        hasProgress ? qsTr("Progresso · %1%").arg(progressValue) : ""].filter(Boolean).join("\n")
    Accessible.onPressAction: if (interactive) activated()

    onEntryIdChanged: {
        if (entryId && previousEntryId && animateUpdates && ShellStyle.animationsEnabled)
            swapMotion.restart()
        previousEntryId = entryId
    }

    ParallelAnimation {
        id: swapMotion
        objectName: "notificationBannerMotion"
        NumberAnimation { target: contentOffset; property: "y"; from: -5; to: 0; duration: 105; easing.type: Easing.OutCubic }
        NumberAnimation { target: content; property: "opacity"; from: 0.78; to: 1; duration: 105; easing.type: Easing.OutCubic }
    }

    Connections {
        target: ShellStyle
        function onAnimationsEnabledChanged() {
            if (!ShellStyle.animationsEnabled) {
                swapMotion.stop()
                contentOffset.y = 0
                content.opacity = 1
            }
        }
    }

    Repeater {
        model: banner.stackDepth
        PanelFrame {
            required property int index
            readonly property int depth: banner.stackDepth - index
            x: depth * 6
            y: depth * 4
            width: banner.width - 2 * x
            height: banner.height - banner.stackInset
            border.color: DesktopTheme.colors.border
        }
    }

    PanelFrame {
        id: face
        anchors.fill: parent
        anchors.bottomMargin: banner.stackInset
        border.color: banner.critical ? DesktopTheme.colors.error : DesktopTheme.colors.accent
    }

    MouseArea {
        anchors.fill: face
        enabled: banner.interactive
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) banner.contextDismissed()
            else banner.activated()
        }
    }

    RowLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: banner.inset
        spacing: ShellStyle.inlineGap
        transform: Translate { id: contentOffset }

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
            Layout.alignment: Qt.AlignVCenter
            spacing: 3
            RowLayout {
                Layout.fillWidth: true
                spacing: ShellStyle.inlineGap
                Text {
                    objectName: "notificationBannerTitle"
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
                    visible: banner.showStack && banner.groupCount > 0
                    text: "+" + banner.groupCount
                    color: DesktopTheme.colors.muted
                    font.family: banner.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                }
            }
            Text {
                objectName: "notificationBannerOrigin"
                Layout.fillWidth: true
                visible: text !== ""
                text: banner.origin
                textFormat: Text.PlainText
                color: DesktopTheme.colors.muted
                font.family: banner.fontFamily
                font.pixelSize: ShellStyle.captionSize
                elide: Text.ElideRight
            }
            Text {
                objectName: "notificationBannerMessage"
                Layout.fillWidth: true
                visible: text !== ""
                text: banner.message
                textFormat: Text.PlainText
                color: DesktopTheme.colors.foreground
                font.family: banner.fontFamily
                font.pixelSize: ShellStyle.captionSize
                elide: Text.ElideRight
                maximumLineCount: 4
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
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

        ToolButton {
            id: closeButton
            objectName: "notificationBannerDismiss"
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24
            visible: banner.interactive
            focusPolicy: Qt.NoFocus
            Accessible.name: banner.dismissSource ? qsTr("Dispensar notificações desta origem")
                : qsTr("Dispensar esta notificação")
            onClicked: banner.dismissed()
            background: Rectangle {
                radius: ShellStyle.controlRadius
                color: closeButton.down ? DesktopTheme.colors.selected
                    : closeButton.hovered ? DesktopTheme.colors.raised : "transparent"
            }
            contentItem: Text {
                text: "×"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.family: banner.fontFamily
                font.pixelSize: 17
                color: DesktopTheme.colors.foreground
            }
        }
    }
}
