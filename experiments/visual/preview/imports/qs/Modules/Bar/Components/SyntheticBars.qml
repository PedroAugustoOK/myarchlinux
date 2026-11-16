// Synthetic visualizer derived from Minflair MiniCavaBars.qml; see experiments/visual/LICENSE.
import QtQuick
Row {
        id: root; objectName: "visualizer"; spacing: 2
    property bool animationsEnabled: true
    property real maxBarHeight: 20
    property var levels: [20, 60, 35, 12]
        Repeater { model: 4; Item {
            required property int index
            width: 2; height: root.maxBarHeight
            Rectangle {
                objectName: "bar-" + index; anchors.centerIn: parent; width: 2; radius: 1; color: "#a77ef5"
                height: Math.max(3, Math.min(root.maxBarHeight, 3 + (root.levels[index] / 100) * (root.maxBarHeight - 3)))
                Behavior on height { enabled: root.animationsEnabled; NumberAnimation { duration: 100; easing.type: Easing.OutQuad } }
            }
        } }
    }
