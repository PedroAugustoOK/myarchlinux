pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

PanelFrame {
    id: osd

    required property string fontFamily
    required property string iconFamily
    property int displayDuration: 1100
    readonly property int messageDuration: 1600
    property bool showing: false
    property bool showingBrightness: false
    property int percentage: 0
    property real displayedPercentage: 0
    property bool muted: false
    property string statusMessage
    property bool unavailable: false
    readonly property string reading: statusMessage || (muted ? qsTr("Mudo") : qsTr("%1%").arg(percentage))
    readonly property color accent: DesktopTheme.colors.accent

    objectName: "levelOsd"
    implicitWidth: 320
    implicitHeight: Math.max(54, readingLabel.implicitHeight + 20)
    border.color: DesktopTheme.colors.border
    visible: showing
    Accessible.role: Accessible.Indicator
    Accessible.name: showingBrightness ? qsTr("Brilho") : qsTr("Volume")
    Accessible.description: reading

    function showVolume(value: real, isMuted: bool) {
        showLevel(value, false, isMuted, "", false)
    }

    function showPlaybackMute(isMuted: bool): void {
        showLevel(0, false, isMuted,
            isMuted ? qsTr("Som do sistema silenciado") : qsTr("Som do sistema restaurado"), false)
    }

    function showBrightness(value: real) {
        showLevel(value, true, false, "", false)
    }

    function showBrightnessError(reason: string): void {
        showLevel(0, true, false, reason === "write-failed" ? qsTr("Não foi possível ajustar o brilho")
            : qsTr("Controle de brilho indisponível"), true)
    }

    function showVolumeError(): void {
        showLevel(0, false, false, qsTr("Controle de volume indisponível"), true)
    }

    function showLevel(value: real, brightness: bool, isMuted: bool, message: string, failed: bool) {
        const next = Math.max(0, Math.min(100, Math.round(value)))
        const animate = ShellStyle.animationsEnabled && showing && showingBrightness === brightness
            && !statusMessage && !message && !muted && !isMuted
        if (!animate) {
            levelMotion.stop()
            displayedPercentage = next
        } else if (next !== percentage) {
            levelMotion.stop()
            levelMotion.to = next
            levelMotion.start()
        }
        statusMessage = message
        unavailable = failed
        percentage = next
        showingBrightness = brightness
        muted = isMuted
        showing = true
        timeout.restart()
    }

    NumberAnimation {
        id: levelMotion
        target: osd
        property: "displayedPercentage"
        duration: 64
        easing.type: Easing.OutCubic
    }

    Connections {
        target: ShellStyle
        function onAnimationsEnabledChanged() {
            if (!ShellStyle.animationsEnabled) {
                levelMotion.stop()
                osd.displayedPercentage = osd.percentage
            }
        }
    }

    Timer {
        id: timeout
        interval: osd.statusMessage ? osd.messageDuration : osd.displayDuration
        onTriggered: osd.showing = false
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 10
        anchors.bottomMargin: 10
        spacing: 14

        Text {
            objectName: "levelOsdIcon"
            text: osd.showingBrightness ? "\ue518" : osd.muted ? "\ue04f" : "\ue050"
            color: osd.unavailable ? DesktopTheme.colors.warning : DesktopTheme.colors.foreground
            font.family: osd.iconFamily
            font.pixelSize: 24
        }

        Item {
            objectName: "levelOsdTrackArea"
            Layout.fillWidth: true
            visible: osd.statusMessage === ""
            implicitHeight: 12

            Rectangle {
                id: track
                objectName: "levelOsdTrack"
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 6
                radius: Math.min(ShellStyle.controlRadius, height / 2)
                color: DesktopTheme.colors.border

                Rectangle {
                    objectName: "levelOsdFill"
                    width: parent.width * osd.displayedPercentage / 100
                    height: parent.height
                    radius: parent.radius
                    color: osd.muted ? DesktopTheme.colors.muted : osd.accent
                }
            }

            Rectangle {
                objectName: "levelOsdHandle"
                anchors.verticalCenter: parent.verticalCenter
                width: 12
                height: 12
                radius: ShellStyle.controlRadius
                x: (parent.width - width) * osd.displayedPercentage / 100
                color: DesktopTheme.colors.frame
                border.color: osd.muted ? DesktopTheme.colors.muted : osd.accent
                border.width: 2
            }
        }

        Text {
            id: readingLabel
            objectName: "levelOsdReading"
            Layout.fillWidth: osd.statusMessage !== ""
            Layout.preferredWidth: osd.statusMessage ? implicitWidth : 42
            Layout.minimumWidth: osd.statusMessage ? 0 : 42
            horizontalAlignment: osd.statusMessage ? Text.AlignLeft : Text.AlignRight
            wrapMode: osd.statusMessage ? Text.Wrap : Text.NoWrap
            text: osd.reading
            textFormat: Text.PlainText
            color: DesktopTheme.colors.foreground
            font.family: osd.fontFamily
            font.features: ({ tnum: 1 })
            font.pixelSize: 14
            font.weight: Font.Medium
        }
    }
}
