import QtQuick
Item {
    id: root
    property bool available: false
    signal requested(int index)
    property bool compact: false
    property bool hasBackground: false
    property real maxWidth: 88
    property int itemSize: 12
    property int iconSize: 12
    property int hitPadding: 2
    property real itemSpacing: 5
    property real sideMargin: 0
    readonly property bool shouldShow: available
    implicitWidth: available ? Math.min(maxWidth, 2*itemSize+itemSpacing) : 0
    implicitHeight: 12
    Row { spacing: root.itemSpacing; anchors.centerIn: parent; visible: root.available
        Repeater { model: 2; Rectangle { required property int index; objectName:"syntheticTrayIcon-"+index; width: root.itemSize; height: root.itemSize; radius: width/2; color: index ? "#a77ef5" : "#d1d1d1"; MouseArea { anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:root.requested(parent.index) } } }
    }
}
