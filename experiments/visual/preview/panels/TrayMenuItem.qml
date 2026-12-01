import QtQuick
import QtQuick.Layouts

// Visual derivative of TrayMenuItemDelegate.qml at pinned Minflair revision (GPLv3).
Rectangle {
    id:root
    required property var entry
    property bool animationsEnabled:true
    property bool keyboardSelected:false
    readonly property bool isHovered: area.containsMouse
    readonly property bool isPressed: area.pressed
    signal activated()
    objectName:"trayItem-"+(entry.id || "separator")
    width:parent ? parent.width : 220
    implicitWidth:entry.isSeparator ? 0 : labelMetrics.width+24+(entry.icon ? 28 : 0)+(entry.checked ? 20 : 0)+(entry.children && entry.children.length ? 20 : 0)
    implicitHeight:entry.isSeparator ? 1 : 32
    height:implicitHeight; radius:14
    color:entry.isSeparator ? "#514b5b" : isPressed ? "#3b304c" : keyboardSelected || isHovered ? "#211e27" : "transparent"
    border.width:keyboardSelected ? 1 : 0
    border.color:"#a77ef5"
    scale:isPressed ? 0.98 : isHovered ? 1.01 : 1
    Behavior on color { enabled:root.animationsEnabled; ColorAnimation { duration:150 } }
    Behavior on scale { enabled:root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutQuad } }
    TextMetrics { id:labelMetrics; font.family:"Geist"; font.pixelSize:12; text:root.entry.text || "" }
    RowLayout { anchors.fill:parent; anchors.leftMargin:12; anchors.rightMargin:12; spacing:12; visible:!root.entry.isSeparator
        Text { visible:!!root.entry.icon; Layout.preferredWidth:16; Layout.preferredHeight:16; text:root.entry.icon || ""; color:root.isHovered ? "#a77ef5" : "#d1d1d1"; font.pixelSize:14; horizontalAlignment:Text.AlignHCenter; verticalAlignment:Text.AlignVCenter }
        Text { objectName:"trayLabel"; Layout.fillWidth:true; text:root.entry.text || ""; color:root.entry.enabled===false ? "#aaa3b3" : "#d1d1d1"; font.family:"Geist"; font.pixelSize:12; elide:Text.ElideRight }
        NavigationIcon { objectName:"trayCheck"; visible:!!root.entry.checked; symbol:"check"; color:"#a77ef5"; implicitWidth:9.9375; implicitHeight:21 }
        NavigationIcon { objectName:"trayChevron"; visible:!!root.entry.children && root.entry.children.length>0; symbol:"right"; color:root.isHovered ? "#d1d1d1" : "#aaa3b3"; implicitWidth:8; implicitHeight:22; transform:Translate { x:root.isHovered ? 2.5 : 0; Behavior on x { enabled:root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutQuad } } } }
    }
    MouseArea { id:area; anchors.fill:parent; hoverEnabled:true; visible:!root.entry.isSeparator && root.entry.enabled!==false; cursorShape:Qt.PointingHandCursor; onClicked:root.activated() }
}
