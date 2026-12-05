import QtQuick
import QtQuick.Layouts

Item {
    id: root
    required property var groupData
    property bool animationsEnabled: true
    property bool expanded: false
    property var pendingItemIds: []
    signal toggleRequested(string key)
    signal headerFocused()
    signal childFocused(Item item)
    signal removeItem(var notificationId, string focusGroup)
    signal removeGroup(string key)
    objectName: "historyGroup-" + groupData.key
    width: parent ? parent.width : 400
    readonly property bool isGroup: groupData.items.length > 1
    readonly property bool headerHasFocus: groupHover.activeFocus
    implicitHeight: isGroup ? groupCard.height : single.height
    height: implicitHeight

    function toggle() {
        toggleRequested(groupData.key)
    }

    function focusHeader() {
        groupHover.forceActiveFocus(Qt.TabFocusReason)
    }

    onExpandedChanged: {
        if (!expanded && extraColumn.children.some(child => child.activeFocus))
            focusHeader()
    }

    NotificationItem {
        id: single
        width: root.width
        visible: !root.isGroup
        notification: root.groupData.latest
        animationsEnabled: root.animationsEnabled
        removing: root.pendingItemIds.includes(notification.notificationId)
        onRemoveRequested: id => root.removeItem(id, "")
    }
    Rectangle {
        id:groupCard; width:root.width; visible:root.isGroup; height: cover.implicitHeight + 32 + extra.height; radius:20; color:"#27232e"; clip:true
        Rectangle {
            anchors.fill: cover
            anchors.margins: -16
            radius: 20
            color: groupHover.containsMouse ? "#37313f" : "#27232e"
            border.width: groupHover.activeFocus ? 1 : 0
            border.color: "#a77ef5"
            Behavior on color { enabled: root.animationsEnabled; ColorAnimation { duration: 150 } }
        }
        MouseArea {
            id: groupHover

            objectName: "historyGroupToggle"
            width: parent.width
            height: cover.implicitHeight + 32
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: root.expanded ? qsTr("Collapse notifications from %1").arg(root.groupData.name)
                : qsTr("Expand notifications from %1").arg(root.groupData.name)
            Accessible.onPressAction: root.toggle()
            onActiveFocusChanged: {
                if (activeFocus)
                    root.headerFocused()
            }
            Keys.onPressed: event => {
                if ([Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) {
                    event.accepted = true
                    if (!event.isAutoRepeat)
                        root.toggle()
                }
            }
            onClicked: root.toggle()
        }
        ColumnLayout {
            id:cover; x:16; y:16; width:parent.width-32; spacing:4
            RowLayout { Layout.fillWidth:true; spacing:8
                Rectangle { Layout.preferredWidth:24; Layout.preferredHeight:24; radius:12; color:"#a77ef5"; Text { anchors.centerIn:parent; text:"•"; color:"#030107"; font.pixelSize:16 } }
                Text { Layout.fillWidth:true; text:root.groupData.name.toUpperCase(); color:"#aaa3b3"; font.family:"Geist"; font.pixelSize:10; font.bold:true; elide:Text.ElideRight }
                Text { text:root.groupData.latest.relative || "Just now"; color:"#aaa3b3"; font.family:"Geist"; font.pixelSize:10 }
                NavigationIcon { objectName:"removeGroupButton"; symbol:"close"; color:"#d1d1d1"; implicitWidth:10.28125; implicitHeight:25; MouseArea { anchors.fill:parent; anchors.margins:-5; onClicked:root.removeGroup(root.groupData.key) } }
            }
            Text { Layout.fillWidth:true; text:root.groupData.latest.summary || ""; color:"#d1d1d1"; font.family:"Geist"; font.pixelSize:13; font.bold:true; maximumLineCount:1; elide:Text.ElideRight }
            Text { Layout.fillWidth:true; text:root.groupData.latest.body || ""; color:"#aaa3b3"; font.family:"Geist"; font.pixelSize:12; maximumLineCount:2; elide:Text.ElideRight; wrapMode:Text.Wrap }
            Row { spacing:4
                Text { text: root.expanded ? "Show less" : (root.groupData.items.length-1)+" more notification"+(root.groupData.items.length===2 ? "" : "s"); color:"#a77ef5"; font.family:"Geist"; font.pixelSize:11 }
                NavigationIcon {
                    objectName: "groupChevron"
                    anchors.verticalCenter: parent.verticalCenter
                    symbol: "down"
                    color: "#a77ef5"
                    width: 10
                    height: 10
                    rotation: root.expanded ? 180 : 0

                    Behavior on rotation {
                        enabled: root.animationsEnabled
                        NumberAnimation { duration: 250; easing.type: Easing.OutQuint }
                    }
                }
            }
        }
        Item {
            id:extra; anchors.top:cover.bottom; anchors.topMargin:16; width:parent.width; height:root.expanded ? extraColumn.implicitHeight : 0; clip:true
            Behavior on height { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutQuint } }
            Column {
                id:extraColumn; width:parent.width; spacing:4
                Repeater { model:root.groupData.items.filter(function(n){ return n.notificationId !== root.groupData.latest.notificationId })
                    NotificationItem {
                        id: row
                        required property var modelData
                        width: extraColumn.width
                        notification: modelData
                        animationsEnabled: root.animationsEnabled
                        removing: root.pendingItemIds.includes(notification.notificationId)
                        keyboardAvailable: root.expanded && y + keyboardControlHeight <= extra.height + 0.5
                        onActiveFocusChanged: {
                            if (activeFocus)
                                root.childFocused(row)
                        }
                        onRemoveRequested: id => {
                            if (activeFocus)
                                root.focusHeader()
                            root.removeItem(id, groupHover.activeFocus ? root.groupData.key : "")
                        }
                    }
                }
            }
        }
    }
}
