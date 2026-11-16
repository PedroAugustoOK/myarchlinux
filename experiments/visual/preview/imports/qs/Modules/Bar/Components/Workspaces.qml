// Partial visual implementation derived from Minflair Workspaces.qml,
// commit d2d47d005932455ba5dadf82d7b7fec48c0d0ad6. License: experiments/visual/LICENSE.
// Synthetic model only: no Hyprland imports, events, or dispatches.
import QtQuick
Item {
    id: root
    property bool compact: true
    property color bgColor: "transparent"
    property int containerPadding: 0
    property int dotSpacing: 5
    objectName: "previewWorkspaces"
    property color foreground: "#d1d1d1"
    property int activeWorkspace: 1
    property var occupiedWorkspaces: [1, 3]
    property int workspaceCount: 5
    property bool animationsEnabled: true
    signal selected(int workspace)
    readonly property int dotHeight: compact ? 6 : 8
    readonly property int activePillWidth: compact ? 18 : 24
    implicitWidth: Math.round(dots.implicitWidth + (bgColor === "transparent" ? 0 : containerPadding*2))
    implicitHeight: compact ? 20 : 32
    width: implicitWidth; height: implicitHeight
    Row {
        id: dots; anchors.centerIn: parent; spacing: root.dotSpacing
        Repeater {
            model: root.workspaceCount
            Item {
                id: slot
                required property int index
                objectName: "workspace-" + (index+1)
                readonly property bool active: index+1 === root.activeWorkspace
                readonly property bool occupied: root.occupiedWorkspaces.indexOf(index+1) >= 0
                height: root.dotHeight; width: active ? root.activePillWidth : root.dotHeight
                Rectangle {
                    objectName: "indicator-" + (slot.index+1)
                    anchors.centerIn: parent; width: parent.width; height: root.dotHeight; radius: height/2
                    color: slot.active ? "#a77ef5" : Qt.rgba(root.foreground.r,root.foreground.g,root.foreground.b, slot.occupied ? (mouse.containsMouse ? 0.95 : 0.65) : (mouse.containsMouse ? 0.45 : 0.22))
                    scale: mouse.pressed ? 0.85 : (mouse.containsMouse && !slot.active ? 1.2 : 1)
                    Behavior on color { enabled: root.animationsEnabled; ColorAnimation { duration:150 } }
                    Behavior on scale { enabled: root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutQuad } }
                }
                MouseArea { id: mouse; anchors.centerIn: parent; width: Math.max(parent.width,14); height: Math.max(parent.height,18); hoverEnabled:true; onClicked: root.selected(slot.index+1) }
                Behavior on width { enabled: root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutCubic } }
                Connections { target: root; function onAnimationsEnabledChanged() { if (!root.animationsEnabled) slot.width = Qt.binding(function() { return slot.active ? root.activePillWidth : root.dotHeight }) } }
            }
        }
    }
}
