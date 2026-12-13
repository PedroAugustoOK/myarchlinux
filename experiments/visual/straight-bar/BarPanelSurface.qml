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
    property real anchorCenterX: -1
    property bool verticallyCentered: false
    property bool keyboardRequested: false
    property bool dimBackground: false

    visible: false
    color: "transparent"
    anchors {
        top: !surface.verticallyCentered
        left: surface.anchorCenterX >= 0
        right: !surface.centered && surface.anchorCenterX < 0
    }
    margins {
        top: surface.verticallyCentered ? 0 : surface.barHeight + 8
        left: surface.anchorCenterX < 0 ? 0 : Math.round(Math.max(8, Math.min(surface.screen.width - surface.implicitWidth - 8, surface.anchorCenterX - surface.implicitWidth / 2)))
        right: 8
    }
    implicitWidth: Math.min(preferredWidth, screen.width - 16)
    implicitHeight: Math.min(preferredHeight, screen.height - (verticallyCentered ? 0 : barHeight) - 16)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            visible: surface.visible
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "myarch-panel-dismiss"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            color: surface.dimBackground ? "#55000000" : "transparent"
            MouseArea {
                anchors.fill: parent
                onPressed: surface.closePanel()
            }
        }
    }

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
