pragma ComponentBehavior: Bound
import QtQuick
import "appearance"

Rectangle {
    id: saver

    required property date now
    required property var info
    property string warning: ""
    signal dismissed()

    readonly property bool light: DesktopTheme.mode === "light"
    readonly property color base: light ? DesktopTheme.colors.foreground : DesktopTheme.colors.frame
    readonly property color ink: light ? DesktopTheme.colors.frame : DesktopTheme.colors.foreground
    readonly property color accent: light ? Qt.tint(DesktopTheme.colors.accent, "#66ffffff") : DesktopTheme.colors.accent
    readonly property bool drifting: ShellStyle.animationsEnabled && info.motion !== false
    readonly property bool hasBattery: info.battery !== false && info.percent !== undefined
    readonly property int size: Math.max(24, Math.floor(Math.min(width * 0.22, height * 0.18, 240)))
    readonly property int caption: Math.max(11, Math.round(size * 0.17))
    readonly property string weekday: now.toLocaleDateString(Qt.locale("pt_BR"), "dddd")
    readonly property string typeface: ShellStyle.monoAvailable ? ShellStyle.monoFamily : "monospace"
    readonly property real shade: light ? 0.25 : 0.5
    color: Qt.rgba(base.r * shade, base.g * shade, base.b * shade, 1)
    clip: true

    // Rest between short moves, with no frame loop while stationary.
    property int positionIndex: 0
    readonly property var stops: [[0, 0], [-1, -0.5], [-0.35, 1], [1, 0.45], [0.4, -1]]
    readonly property var offset: stops[drifting ? positionIndex : 0]
    Timer {
        interval: 45000
        running: saver.drifting && saver.visible
        repeat: true
        onTriggered: saver.positionIndex = (saver.positionIndex + 1) % saver.stops.length
    }

    component Caption: Text {
        anchors.horizontalCenter: parent.horizontalCenter
        color: saver.ink
        font.family: saver.typeface
        font.pixelSize: saver.caption
        opacity: 0.76
    }
    component Digits: Text {
        font.family: saver.typeface
        font.pixelSize: saver.size
        font.weight: Font.Medium
        color: saver.ink
    }

    Column {
        id: block
        objectName: "saverClock"
        readonly property real dx: Math.max(0, Math.min((saver.width - width) / 3, saver.width * 0.09))
        readonly property real dy: Math.max(0, Math.min((saver.height - height) / 3, saver.height * 0.1))
        x: Math.round((saver.width - width) / 2 + saver.offset[0] * dx)
        y: Math.round((saver.height - height) / 2 + saver.offset[1] * dy)
        Behavior on x { enabled: saver.drifting; NumberAnimation { duration: 1600; easing.type: Easing.InOutSine } }
        Behavior on y { enabled: saver.drifting; NumberAnimation { duration: 1600; easing.type: Easing.InOutSine } }
        Component.onCompleted: if (ShellStyle.animationsEnabled) reveal.start()
        NumberAnimation { id: reveal; target: block; property: "opacity"; from: 0; to: 1; duration: 280 }
        Caption {
            text: saver.weekday.charAt(0).toUpperCase() + saver.weekday.slice(1)
            font.letterSpacing: Math.round(saver.caption * 0.09)
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: -Math.round(saver.size * 0.04)
            Digits { text: Qt.formatTime(saver.now, "hh") }
            Digits { text: ":"; color: saver.accent }
            Digits { text: Qt.formatTime(saver.now, "mm") }
        }
        Caption { text: saver.now.toLocaleDateString(Qt.locale("pt_BR"), "d 'de' MMMM") }
        Item { width: 1; height: saver.caption; visible: saver.hasBattery || !!saver.warning }
        Row {
            id: charge
            objectName: "saverBattery"
            anchors.horizontalCenter: parent.horizontalCenter
            visible: saver.hasBattery && !saver.warning
            spacing: saver.caption * 0.45
            opacity: 0.8
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(saver.caption * 1.15)
                height: Math.round(saver.caption * 0.62)
                color: "transparent"
                border.color: saver.accent
                radius: 2
                Rectangle {
                    x: 2; y: 2
                    height: parent.height - 4
                    width: Math.round((parent.width - 4) * (saver.info.percent ?? 0) / 100)
                    color: saver.accent
                }
                Rectangle {
                    x: parent.width; anchors.verticalCenter: parent.verticalCenter
                    width: 2; height: parent.height * 0.46
                    color: saver.accent
                }
            }
            Text {
                font.family: saver.typeface
                font.pixelSize: Math.max(10, saver.caption * 0.8)
                color: saver.ink
                text: (saver.info.percent ?? 0) + "%"
            }
        }
        Caption {
            visible: !!saver.warning
            text: saver.warning
            font.pixelSize: 13
            color: saver.accent
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        focus: true
        cursorShape: Qt.BlankCursor
        acceptedButtons: Qt.AllButtons
        // Ignore the synthetic enter caused by mapping the layer under the pointer.
        Timer { id: arming; running: true; interval: 250 }
        onPositionChanged: if (!arming.running) saver.dismissed()
        onPressed: saver.dismissed()
        onWheel: event => { event.accepted = true; saver.dismissed() }
        Keys.onPressed: event => { event.accepted = true; saver.dismissed() }
    }
}
