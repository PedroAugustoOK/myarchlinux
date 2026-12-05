import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    required property var notification
    property bool animationsEnabled: true
    property bool expanded: false
    property bool removing: false
    property bool keyboardAvailable: false
    readonly property real keyboardControlHeight: content.y + itemHeader.height
    signal removeRequested(var notificationId)
    objectName: "historyItem"
    width: parent ? parent.width : 368
    implicitHeight: content.implicitHeight + 32
    height: removing ? 0 : implicitHeight
    radius: 20
    color: hover.containsMouse ? "#37313f" : "#27232e"
    border.width: activeFocus && activeFocusOnTab ? 1 : 0
    border.color: "#a77ef5"
    opacity: removing ? 0 : 1
    scale: removing ? 0.94 : 1
    clip: true
    activeFocusOnTab: keyboardAvailable && !removing
    Keys.onPressed: event => {
        const dismiss = event.key === Qt.Key_Delete
        if (!activeFocusOnTab || (!dismiss && ![Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)))
            return
        event.accepted = true
        if (event.isAutoRepeat)
            return
        if (dismiss)
            root.remove()
        else
            root.expanded = !root.expanded
    }
    Behavior on height { enabled: root.animationsEnabled; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Behavior on opacity { enabled: root.animationsEnabled; NumberAnimation { duration: 180 } }
    Behavior on scale { enabled: root.animationsEnabled; NumberAnimation { duration: 180 } }
    Behavior on color { enabled: root.animationsEnabled; ColorAnimation { duration: 150 } }
    function remove() { if (removing) return; removing=true; if (animationsEnabled) removeTimer.restart(); else removeRequested(notification.notificationId) }
    onAnimationsEnabledChanged: if (!animationsEnabled && removing && removeTimer.running) { removeTimer.stop(); removeRequested(notification.notificationId) }
    Timer { id: removeTimer; interval: 180; onTriggered: root.removeRequested(root.notification.notificationId) }
    MouseArea { id: hover; anchors.fill: parent; enabled: !root.removing; hoverEnabled: true; onClicked: root.expanded=!root.expanded; cursorShape: Qt.PointingHandCursor }
    ColumnLayout {
        id: content; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 16; spacing: 4
        RowLayout {
            id: itemHeader
            Layout.fillWidth: true; spacing: 8
            Rectangle { Layout.preferredWidth: 24; Layout.preferredHeight: 24; radius: 12; color: "#a77ef5"; Text { anchors.centerIn: parent; text: root.notification.urgency === "critical" ? "!" : "•"; color:"#030107"; font.bold:true; font.pixelSize:16 } }
            Text { Layout.fillWidth:true; text: root.notification.appName || "Other"; color:"#aaa3b3"; font.family:"Geist"; font.pixelSize:10; font.bold:true; elide:Text.ElideRight }
            Text { text: root.notification.relative || "Just now"; color:"#aaa3b3"; font.family:"Geist"; font.pixelSize:10 }
            NavigationIcon { objectName:"removeItemButton"; symbol:"close"; color:"#d1d1d1"; implicitWidth:10.28125; implicitHeight:25; MouseArea { anchors.fill:parent; anchors.margins:-5; enabled:!root.removing; onClicked:root.remove() } }
        }
        Text { objectName:"historyItemTitle"; Layout.fillWidth:true; text:root.notification.summary || ""; color:"#d1d1d1"; font.family:"Geist"; font.pixelSize:13; font.bold:true; maximumLineCount:1; elide:Text.ElideRight }
        Text { objectName:"historyItemBody"; Layout.fillWidth:true; visible:text!==""; text:root.notification.body || ""; color:"#aaa3b3"; font.family:"Geist"; font.pixelSize:12; wrapMode:Text.Wrap; maximumLineCount:root.expanded ? 12 : 2; elide:Text.ElideRight }
    }
}
