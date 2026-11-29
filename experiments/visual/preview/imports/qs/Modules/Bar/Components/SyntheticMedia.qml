// Synthetic bands derived from Minflair MiniCavaBars.qml, d2d47d005932455ba5dadf82d7b7fec48c0d0ad6; see experiments/visual/LICENSE.
import QtQuick
Item {
    id: root
    objectName: "syntheticMedia"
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
        // Independently drawn controls and music note, not upstream SVG paths.
        Canvas {
            id: idleIcon
            objectName: "syntheticIdleIcon"
            anchors.centerIn: parent; width: 16; height: 16
            property bool media: root.showMedia
            onMediaChanged: requestPaint()
            onPaint: {
                let c=getContext("2d")
                c.reset(); c.clearRect(0,0,width,height)
                c.fillStyle="#d1d1d1"
                if (media) {
                    // Paired notes and a beam, independent of font glyphs.
                    c.beginPath(); c.ellipse(2,10,4,3); c.ellipse(10,8,4,3); c.fill()
                    c.fillRect(5,3,1.5,8.5); c.fillRect(13,1,1.5,8)
                    c.beginPath(); c.moveTo(5,3); c.lineTo(14.5,1); c.lineTo(14.5,3.5); c.lineTo(5,5.5); c.closePath(); c.fill()
                } else {
                    // Three tracks with distinct adjustment handles.
                    c.fillRect(1,3,14,1.5); c.fillRect(1,7,14,1.5); c.fillRect(1,11,14,1.5)
                    c.fillRect(4,1.5,2,4.5); c.fillRect(10,5.5,2,4.5); c.fillRect(6,9.5,2,4.5)
                }
            }
        }
    }
    SyntheticBars {
        x: root.artSize+8; anchors.verticalCenter: parent.verticalCenter
        visible: root.showMedia && root.playing
        animationsEnabled: root.animationsEnabled; levels: root.levels
    }
    MouseArea { objectName: "syntheticMediaMouse"; anchors.fill: parent; enabled: root.clickable; onClicked: root.requested() }
}
