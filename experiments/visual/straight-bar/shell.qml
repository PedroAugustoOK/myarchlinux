pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

ShellRoot {
    SystemClock {
        id: systemClock
        precision: SystemClock.Minutes
    }

    Variants {
        model: Array.from(Quickshell.screens).slice(0, 1)

        PanelWindow {
            id: barWindow

            required property ShellScreen modelData
            screen: modelData
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: bar.implicitHeight
            exclusiveZone: bar.implicitHeight
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.namespace: "myarch-straight-bar"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            TopBar {
                id: bar
                anchors.fill: parent
                clockDate: systemClock.date
                activePanel: wifi.visible ? "wifi" : bluetooth.visible ? "bluetooth" : ""
                activeWorkspace: Hyprland.focusedWorkspace?.id ?? 0
                occupiedWorkspaces: Hyprland.workspaces.values
                    .filter(workspace => workspace.id > 0 && workspace.toplevels.values.length > 0)
                    .map(workspace => workspace.id)
                onPanelRequested: name => {
                    const target = name === "wifi" ? wifi : bluetooth
                    const other = name === "wifi" ? bluetooth : wifi
                    other.closePanel()
                    if (target.visible)
                        target.closePanel()
                    else
                        target.openPanel()
                }
            }

            LauncherSurface {
                screen: barWindow.screen
                fontFamily: bar.textFamily
                onVisibleChanged: {
                    if (visible) {
                        wifi.closePanel()
                        bluetooth.closePanel()
                    }
                }
            }

            RadioSurface {
                id: wifi

                screen: barWindow.screen
                barHeight: bar.implicitHeight
                WlrLayershell.namespace: "myarch-wifi"
                panel: WifiPanel {
                    parent: wifi.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }

            RadioSurface {
                id: bluetooth

                screen: barWindow.screen
                barHeight: bar.implicitHeight
                WlrLayershell.namespace: "myarch-bluetooth"
                panel: BluetoothPanel {
                    parent: bluetooth.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }
        }
    }
}
