import QtQuick
import QtQuick.Layouts

Item {
    id:root
    required property var state
    property bool animationsEnabled:true
    property var expandedGroups: ({})
    property bool isClearingAll:false
    property var clearingIds: []
    property var pendingItemRemovals: []
    readonly property var pendingItemIds: pendingItemRemovals.map(removal => removal.notificationId)
    property real availableHeight: 450
    property Item focusedHistoryChild: null
    readonly property var groups: buildGroups()
    readonly property color textForeground: "#d1d1d1"
    readonly property color mutedText: Qt.rgba(textForeground.r, textForeground.g, textForeground.b, 0.4)
    objectName:"notificationCenter"
    implicitWidth:400; implicitHeight:Math.min(450, availableHeight)
    width:implicitWidth; height:implicitHeight
    function timeAgo(timestamp) { let seconds=Math.max(0, Math.floor((root.state.now - timestamp)/1000)); if(seconds<60) return "Just now"; let minutes=Math.floor(seconds/60); if(minutes<60) return minutes + (minutes===1 ? " minute ago" : " minutes ago"); let hours=Math.floor(minutes/60); return hours + (hours===1 ? " hour ago" : " hours ago") }
    function buildGroups() {
        let result=[], byKey={}
        for (let n of root.state.history) {
            n=Object.assign({}, n, {relative:timeAgo(n.timestamp)}); let name=(n.appName || "").trim() || "Other", key=name.toLowerCase(), group=byKey[key]
            if (!group) { group={key:key,name:name,latest:n,items:[]}; byKey[key]=group; result.push(group) }
            group.items.push(n)
            if ((n.timestamp || 0) > (group.latest.timestamp || 0)) group.latest=n
        }
        return result
    }
    function toggleMute() { root.state.dnd=!root.state.dnd }
    function activateHeaderKey(event, action) {
        if (![Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key))
            return
        event.accepted = true
        if (!event.isAutoRepeat)
            action()
    }
    function toggleGroup(key) { let next=Object.assign({},expandedGroups); next[key]=!next[key]; expandedGroups=next }
    function revealFocusedHistoryChild() {
        const child = focusedHistoryChild
        if (!child || !child.activeFocus || list.height <= 0)
            return
        list.forceLayout()
        const top = child.mapToItem(list, 0, 0).y
        const visibleHeight = Math.min(child.height, list.height)
        const offset = top < 0 ? top : Math.max(0, top + visibleHeight - list.height)
        const maxY = list.originY + Math.max(0, list.contentHeight - list.height)
        list.contentY = Math.max(list.originY, Math.min(maxY, list.contentY + offset))
    }
    function restoreGroupHeader(key) {
        if (!muteButton.activeFocus)
            return
        const index = groups.findIndex(group => group.key === key && group.items.length > 1)
        if (index < 0)
            return
        list.forceLayout()
        list.positionViewAtIndex(index, ListView.Contain)
        list.forceLayout()
        const group = list.itemAtIndex(index)
        if (group)
            group.focusHeader()
    }
    function removeItem(id, focusGroup = "") {
        if (focusGroup)
            muteButton.forceActiveFocus(Qt.TabFocusReason)
        state.history = state.history.filter(entry => entry.notificationId !== id)
        if (focusGroup)
            Qt.callLater(root.restoreGroupHeader, focusGroup)
    }
    function requestItemRemoval(id, focusGroup) {
        if (pendingItemIds.includes(id))
            return
        if (!animationsEnabled) {
            removeItem(id, focusGroup)
            return
        }
        const removal = itemRemovalTimer.createObject(root, { notificationId: id, focusGroup })
        pendingItemRemovals = pendingItemRemovals.concat([removal])
        removal.start()
    }
    function finishItemRemoval(removal) {
        const index = groups.findIndex(group => group.key === removal.focusGroup)
        const group = list.itemAtIndex(index)
        removal.stop()
        removeItem(removal.notificationId, group?.headerHasFocus ? removal.focusGroup : "")
        pendingItemRemovals = pendingItemRemovals.filter(pending => pending !== removal)
        removal.destroy()
    }
    function removeGroup(key) { root.state.history=root.state.history.filter(n => ((n.appName||"").trim() || "Other").toLowerCase() !== key) }
    function finishClear() { if (!isClearingAll) return; root.state.history=root.state.history.filter(n => clearingIds.indexOf(n.notificationId) < 0); clearingIds=[]; isClearingAll=false }
    function clearAll() {
        if (isClearingAll || !state.history.length)
            return
        clearingIds = state.history.map(item => item.notificationId)
        if (clearButton.activeFocus)
            muteButton.forceActiveFocus(Qt.TabFocusReason)
        isClearingAll = true
        if (animationsEnabled)
            clearTimer.restart()
        else
            finishClear()
    }
    onAnimationsEnabledChanged: {
        if (animationsEnabled)
            return
        for (const removal of pendingItemRemovals)
            finishItemRemoval(removal)
        if (isClearingAll) {
            clearTimer.stop()
            finishClear()
        }
    }
    Component.onDestruction: {
        if (state && pendingItemIds.length)
            state.history = state.history.filter(entry => !pendingItemIds.includes(entry.notificationId))
        if (isClearingAll)
            finishClear()
    }
    Component {
        id: itemRemovalTimer

        Timer {
            id: removal
            required property var notificationId
            required property string focusGroup
            interval: 180
            onTriggered: root.finishItemRemoval(removal)
        }
    }
    // Text wrapping can change row geometry after the viewport resizes.
    Connections {
        target: root.focusedHistoryChild
        enabled: target !== null && target.activeFocus
        function onHeightChanged() { Qt.callLater(root.revealFocusedHistoryChild) }
        function onYChanged() { Qt.callLater(root.revealFocusedHistoryChild) }
    }
    Timer { id:clearTimer; interval:180; onTriggered:root.finishClear() }
    ColumnLayout {
        anchors.fill:parent; spacing:16
        RowLayout { Layout.fillWidth:true; spacing:8
            ColumnLayout { spacing:2
                Text { text:"Notifications"; color:root.textForeground; font.family:"Geist"; font.pixelSize:16; font.bold:true }
                Text {
                    objectName: "historyCount"
                    readonly property int count: root.state.history.length
                    text: count === 0 ? "All caught up"
                                      : count + (count === 1 ? " active notification" : " active notifications")
                    color: root.mutedText
                    font.family: "Geist"
                    font.pixelSize: 10
                }
            }
            Item { Layout.fillWidth:true }
            Rectangle {
                id: muteButton

                objectName:"muteButton"; Layout.preferredWidth:58; Layout.preferredHeight:26; radius:8
                color:root.state.dnd ? "#a77ef5" : "#292530"
                activeFocusOnTab: true
                border.width: activeFocus ? 1 : 0
                border.color: root.state.dnd ? "#030107" : "#a77ef5"
                Keys.onPressed: event => root.activateHeaderKey(event, root.toggleMute)
                Accessible.role: Accessible.Button; Accessible.name: root.state.dnd ? "Unmute" : "Mute"
                Accessible.onPressAction: root.toggleMute()
                Row { objectName:"muteContent"; anchors.centerIn:parent; spacing:2
                    NotificationIcon { objectName:"muteIcon"; symbol:root.state.dnd ? "bell-off" : "bell"; tint:root.state.dnd ? "#030107" : "#a77ef5" }
                    Text { text:root.state.dnd ? "Unmute" : "Mute"; color:root.state.dnd ? "#030107" : "#d1d1d1"; font.pixelSize:11 }
                }
                MouseArea { anchors.fill:parent; onClicked:root.toggleMute() }
            }
            Rectangle {
                id: clearButton

                objectName:"clearButton"; Layout.preferredWidth:64; Layout.preferredHeight:26; radius:8; color:"#292530"
                enabled:root.state.history.length>0 && !root.isClearingAll
                opacity:enabled ? 1 : 0.4
                activeFocusOnTab: enabled
                border.width: activeFocus ? 1 : 0
                border.color: "#a77ef5"
                Keys.onPressed: event => root.activateHeaderKey(event, root.clearAll)
                Accessible.role: Accessible.Button; Accessible.name: "Clear All"
                Accessible.onPressAction: if (enabled) root.clearAll()
                Row { objectName:"clearContent"; anchors.centerIn:parent; spacing:2
                    NotificationIcon { objectName:"clearIcon"; symbol:"trash"; tint:"#a77ef5" }
                    Text { text:"Clear All"; color:"#d1d1d1"; font.pixelSize:11 }
                }
                MouseArea { objectName:"clearHistoryMouse"; anchors.fill:parent; enabled:parent.enabled; onClicked:root.clearAll() }
            }
        }
        Item { Layout.fillWidth:true; Layout.fillHeight:true; clip:true
            Column { objectName:"emptyHistory"; anchors.centerIn:parent; spacing:12; opacity:root.state.history.length===0 && !root.isClearingAll ? 1 : 0; visible:opacity>0.001
                Behavior on opacity { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutCubic } }
                NotificationIcon { objectName:"emptyBell"; anchors.horizontalCenter:parent.horizontalCenter; width:48; height:48; symbol:"bell"; tint:"#aaa3b3" }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "All caught up!"
                    color: root.textForeground
                    font.family: "Geist"
                    font.pixelSize: 12
                    font.bold: true
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "No new notifications at the moment."
                    color: root.mutedText
                    font.family: "Geist"
                    font.pixelSize: 10
                }
            }
            ListView { id:list; objectName:"historyList"; width:parent.width; height:parent.height; clip:true; spacing:8; model:root.groups; opacity:root.isClearingAll ? 0 : 1; x:root.isClearingAll ? 40 : 0; scale:root.isClearingAll ? 0.94 : 1
                visible:opacity>0.001 && (root.state.history.length>0 || root.isClearingAll)
                onWidthChanged: Qt.callLater(root.revealFocusedHistoryChild)
                onHeightChanged: Qt.callLater(root.revealFocusedHistoryChild)
                Behavior on opacity { enabled:root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutCubic } }
                Behavior on x { enabled:root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutCubic } }
                Behavior on scale { enabled:root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutCubic } }
                displaced: Transition { enabled:root.animationsEnabled; NumberAnimation { properties:"y"; duration:250; easing.type:Easing.OutCubic } }
                delegate: NotificationGroup {
                    required property int index
                    required property var modelData
                    width: list.width
                    groupData: modelData
                    expanded: root.expandedGroups[modelData.key] === true
                    animationsEnabled: root.animationsEnabled
                    pendingItemIds: root.pendingItemIds
                    onHeaderFocused: list.positionViewAtIndex(index, ListView.Contain)
                    onChildFocused: item => {
                        root.focusedHistoryChild = item
                        root.revealFocusedHistoryChild()
                    }
                    onToggleRequested: key => root.toggleGroup(key)
                    onRemoveItem: (id, focusGroup) => root.requestItemRemoval(id, focusGroup)
                    onRemoveGroup: key => root.removeGroup(key)
                }
            }
        }
    }
}
