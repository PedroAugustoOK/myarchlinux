pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: surface

    required property Popup panel
    required property rect workArea
    property int preferredWidth: 384
    required property int preferredHeight
    property bool centered: false
    property real anchorCenterX: -1
    property bool verticallyCentered: false
    property bool keyboardRequested: false
    property bool dimBackground: false

    readonly property int widthBudget: verticallyCentered
        ? Math.min(workArea.width, Math.max(360, Math.floor(workArea.width * 0.8))) : workArea.width
    readonly property int heightBudget: verticallyCentered
        ? Math.min(workArea.height, Math.max(320, Math.floor(workArea.height * 0.76))) : workArea.height
    readonly property real rightEdge: workArea.x + workArea.width
    readonly property real centerX: anchorCenterX >= 0 ? anchorCenterX : workArea.x + workArea.width / 2

    visible: false
    color: "transparent"
    anchors {
        top: true
        left: true
    }
    margins {
        top: Math.round(surface.workArea.y + (surface.verticallyCentered
            ? (surface.workArea.height - surface.implicitHeight) / 2 : 0))
        left: surface.centered || surface.anchorCenterX >= 0
            ? Math.round(Math.max(surface.workArea.x, Math.min(surface.rightEdge - surface.implicitWidth,
                surface.centerX - surface.implicitWidth / 2)))
            : surface.rightEdge - surface.implicitWidth
    }
    implicitWidth: Math.max(1, Math.min(preferredWidth, widthBudget))
    implicitHeight: Math.max(1, Math.min(preferredHeight, heightBudget))
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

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
