pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: surface

    required property string fontFamily

    visible: false
    color: "transparent"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "myarch-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    LauncherPanel {
        id: launcher

        parent: surface.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: surface.fontFamily
        onClosed: surface.visible = false
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            if (surface.visible) {
                launcher.close()
                surface.visible = false
            } else {
                surface.visible = true
                Qt.callLater(() => {
                    if (surface.visible)
                        launcher.open()
                })
            }
        }
    }
}
