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
        activePanel: wifi.visible ? "wifi" : bluetooth.visible ? "bluetooth" : volume.visible ? "volume" : ""
        onPanelRequested: name => {
            const target = name === "wifi" ? wifi : name === "bluetooth" ? bluetooth : volume
            for (const panel of [wifi, bluetooth, volume]) {
                if (panel !== target)
                    panel.close()
            }
            if (target.visible)
                target.close()
            else
                target.open()
        }
    }

    Shortcut {
        sequence: "T"
        enabled: !launcher.visible && !wifi.visible && !bluetooth.visible && !volume.visible
        onActivated: bar.twelveHourClock = !bar.twelveHourClock
    }

    Shortcut {
        sequence: "F2"
        enabled: !launcher.visible
        onActivated: {
            wifi.close()
            bluetooth.close()
            volume.close()
            launcher.open()
        }
    }

    LauncherPanel {
        id: launcher

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
    }

    WifiPanel {
        id: wifi

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    BluetoothPanel {
        id: bluetooth

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    VolumePanel {
        id: volume

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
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
