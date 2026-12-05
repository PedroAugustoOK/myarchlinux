pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: surface

    required property Popup panel
    required property int barHeight
    property int preferredWidth: 384
    required property int preferredHeight
    property bool centered: false
    property bool keyboardRequested: false

    visible: false
    color: "transparent"
    anchors {
        top: true
        right: !surface.centered
    }
    margins {
        top: surface.barHeight + 8
        right: 8
    }
    implicitWidth: Math.min(preferredWidth, screen.width - 16)
    implicitHeight: Math.min(preferredHeight, screen.height - barHeight - 16)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: keyboardRequested ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand

    function openPanel(requestKeyboard: bool): void {
        keyboardRequested = requestKeyboard
        visible = true
        Qt.callLater(() => {
            if (surface.visible)
                surface.panel.open()
        })
    }

    function closePanel() {
        panel.close()
        visible = false
    }

    Connections {
        target: surface.panel
        function onClosed() {
            surface.visible = false
        }
    }
}
