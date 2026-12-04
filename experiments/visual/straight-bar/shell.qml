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
                activeWorkspace: Hyprland.focusedWorkspace?.id ?? 0
                occupiedWorkspaces: Hyprland.workspaces.values
                    .filter(workspace => workspace.id > 0 && workspace.toplevels.values.length > 0)
                    .map(workspace => workspace.id)
            }

            LauncherSurface {
                screen: barWindow.screen
                fontFamily: bar.textFamily
            }
        }
    }
}
