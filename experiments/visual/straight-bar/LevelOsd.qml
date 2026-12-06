pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: osd

    required property string fontFamily
    required property string iconFamily
    property int displayDuration: 1600
    property bool showing: false
    property bool showingBrightness: false
    property int percentage: 0
    property bool muted: false
    readonly property string reading: muted ? qsTr("Mudo") : qsTr("%1%").arg(percentage)
    readonly property color accent: "#cbb8f4"

    objectName: "levelOsd"
    implicitWidth: 320
    implicitHeight: 46
    visible: showing
    color: "#1d1b25"
    border.color: "#51485f"
    Accessible.role: Accessible.Indicator
    Accessible.name: showingBrightness ? qsTr("Brilho") : qsTr("Volume")
    Accessible.description: reading

    function showVolume(value: real, isMuted: bool) {
        showLevel(value, false, isMuted)
    }

    function showBrightness(value: real) {
        showLevel(value, true, false)
    }

    function showLevel(value: real, brightness: bool, isMuted: bool) {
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
            implicitHeight: 6
            color: "#51485f"

            Rectangle {
                width: parent.width * osd.percentage / 100
                height: parent.height
                color: osd.muted ? "#8a7d9d" : osd.accent
            }
        }

        Text {
            objectName: "levelOsdReading"
            Layout.preferredWidth: 42
            horizontalAlignment: Text.AlignRight
            text: osd.reading
            color: "#e9e1f1"
            font.family: osd.fontFamily
            font.features: ({ tnum: 1 })
            font.pixelSize: 14
            font.weight: Font.Medium
        }
    }
}
