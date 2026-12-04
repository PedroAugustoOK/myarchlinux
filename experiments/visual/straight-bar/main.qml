pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window

Window {
    id: preview

    readonly property int windowGap: 8

    width: 1100
    height: 620
    minimumWidth: 320
    minimumHeight: 220
    visible: true
    color: "#2c323d"
    title: "MyArchLinux — Straight Top Bar Preview"

    TopBar {
        id: bar
        objectName: "topBar"
        width: parent.width
        height: implicitHeight
    }

    Shortcut {
        sequence: "T"
        onActivated: bar.twelveHourClock = !bar.twelveHourClock
    }

    Grid {
        id: windowGrid
        objectName: "windowGrid"
        anchors.top: bar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: preview.windowGap
        columns: 2
        spacing: preview.windowGap

        Repeater {
            model: 4

            Rectangle {
                width: (windowGrid.width - windowGrid.spacing) / 2
                height: (windowGrid.height - windowGrid.spacing) / 2
                color: "#0d0e12"

                Text {
                    x: 12
                    y: 12
                    text: "demo ~ $"
                    color: "#afb1bc"
                    font.family: bar.nerdFontAvailable ? bar.terminalFamily : "monospace"
                    font.pixelSize: 12
                }
            }
        }
    }
}
