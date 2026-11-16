import QtQuick
Item {
    id: root
    property real artSize: 20
    property bool clickable: true
    property bool showMedia: false
    property bool playing: false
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
        x: root.artSize+8; anchors.verticalCenter: parent.verticalCenter; spacing: 2; visible: root.showMedia && root.playing
        Repeater { model: 4; Rectangle { width: 2; height: [6,12,9,5][index]; radius: 1; color: "#a77ef5"; anchors.verticalCenter: parent.verticalCenter } }
    }
    MouseArea { anchors.fill: parent; enabled: root.clickable; onClicked: root.requested() }
}
