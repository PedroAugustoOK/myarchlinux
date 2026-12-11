pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

PanelFrame {
    id: osd

    required property string fontFamily
    required property string iconFamily
    property int displayDuration: 1600
    property bool showing: false
    property bool showingBrightness: false
    property int percentage: 0
    property bool muted: false
    property string statusMessage
    readonly property string reading: statusMessage || (muted ? qsTr("Mudo") : qsTr("%1%").arg(percentage))
    readonly property color accent: DesktopTheme.colors.accent

    objectName: "levelOsd"
    implicitWidth: 320
    implicitHeight: 46
    visible: showing
    Accessible.role: Accessible.Indicator
    Accessible.name: showingBrightness ? qsTr("Brilho") : qsTr("Volume")
    Accessible.description: reading

    function showVolume(value: real, isMuted: bool) {
        showLevel(value, false, isMuted)
    }

    function showBrightness(value: real) {
        showLevel(value, true, false)
    }

    function showBrightnessError(reason: string): void {
        showLevel(0, true, false)
        statusMessage = reason === "write-failed" ? qsTr("Não foi possível ajustar o brilho")
            : qsTr("Controle de brilho indisponível")
    }

    function showLevel(value: real, brightness: bool, isMuted: bool) {
        statusMessage = ""
        percentage = Math.max(0, Math.min(100, Math.round(value)))
        showingBrightness = brightness
        muted = isMuted
        showing = true
        timeout.restart()
    }

    Timer {
        id: timeout
        interval: osd.displayDuration
        onTriggered: osd.showing = false
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        Text {
            text: osd.showingBrightness ? "\ue518" : osd.muted ? "\ue04f" : "\ue050"
            color: osd.accent
            font.family: osd.iconFamily
            font.pixelSize: 21
        }

        Rectangle {
            Layout.fillWidth: true
            visible: osd.statusMessage === ""
            implicitHeight: 5
            color: DesktopTheme.colors.border

            Rectangle {
                width: parent.width * osd.percentage / 100
                height: parent.height
                color: osd.muted ? DesktopTheme.colors.muted : osd.accent
            }
        }

        Text {
            objectName: "levelOsdReading"
            Layout.fillWidth: osd.statusMessage !== ""
            Layout.preferredWidth: osd.statusMessage ? implicitWidth : 42
            horizontalAlignment: osd.statusMessage ? Text.AlignLeft : Text.AlignRight
            elide: Text.ElideRight
            text: osd.reading
            color: DesktopTheme.colors.foreground
            font.family: osd.fontFamily
            font.features: ({ tnum: 1 })
            font.pixelSize: 14
            font.weight: Font.Medium
        }
    }
}
