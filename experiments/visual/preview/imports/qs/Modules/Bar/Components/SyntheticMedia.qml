// Synthetic bands derived from Minflair MiniCavaBars.qml, d2d47d005932455ba5dadf82d7b7fec48c0d0ad6; see experiments/visual/LICENSE.
import QtQuick
Item {
    id: root
    property real artSize: 20
    property bool clickable: true
    property bool showMedia: false
    property bool playing: false
    property bool animationsEnabled: true
    property var levels: [20, 60, 35, 12]
    signal requested()
    implicitHeight: 36
    Item {
        anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
        width: root.artSize; height: root.artSize
        Rectangle { anchors.fill: parent; radius: width/2; color: "#574168"; visible: root.showMedia }
        // Synthetic control sliders, not an upstream icon or media asset.
        Column {
            anchors.centerIn: parent; spacing: 3; visible: !root.showMedia
            Repeater { model: 3; Rectangle { width: 15; height: 2; radius: 1; color: "#d1d1d1" } }
        }
        Text { anchors.centerIn: parent; text: "♪"; font.pixelSize: 12; color: "#d1d1d1"; visible: root.showMedia }
    }
    Row {
        objectName: "visualizer"; x: root.artSize+8; anchors.verticalCenter: parent.verticalCenter; spacing: 2; visible: root.showMedia && root.playing
        Repeater { model: 4; Item {
            required property int index
            width: 2; height: 20
            Rectangle {
                objectName: "bar-" + index; anchors.centerIn: parent; width: 2; radius: 1; color: "#a77ef5"
                height: Math.max(3, Math.min(20, 3 + (root.levels[index] / 100) * 17))
                Behavior on height { enabled: root.animationsEnabled; NumberAnimation { duration: 100; easing.type: Easing.OutQuad } }
            }
        } }
    }
    MouseArea { anchors.fill: parent; enabled: root.clickable; onClicked: root.requested() }
}
