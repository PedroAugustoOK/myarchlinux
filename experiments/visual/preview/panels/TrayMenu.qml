import QtQuick
import QtQuick.Controls

// Visual derivative of TrayMenu.qml, Minflair d2d47d005932455ba5dadf82d7b7fec48c0d0ad6 (GPLv3).
Item {
    id:root
    required property var app
    property bool animationsEnabled:true
    property real availableHeight: Infinity
    property var menuStack:[]
    property real contentSlideX:0
    property real contentOpacity:1
    property int previousDepth:1
    property int selectedIndex: -1
    readonly property Item initialFocusItem: root
    readonly property var currentNode:menuStack.length ? menuStack[menuStack.length-1] : null
    readonly property var displayedItems:normalize(currentNode && currentNode.children ? currentNode.children : [])
    signal closeRequested()
    signal actionRequested(string appId,string itemId,var path,bool checked)
    objectName:"trayMenu"
    implicitWidth:Math.max(220,Math.min(340,Math.max(headerLabel.implicitWidth+40,itemsColumn.implicitWidth)))
    implicitHeight:Math.min(availableHeight, Math.max(120, Math.min(380, header.height + 17 + itemsColumn.implicitHeight)))
    width:implicitWidth; height:implicitHeight
    function normalize(items) {
        let out=[],pending=null
        for(let n of items) {
            if(!n || n.visible===false) continue
            if(n.isSeparator) { if(out.length && !pending) pending=n; continue }
            if(!n.text) continue
            if(pending) {out.push(pending); pending=null} out.push(n)
        }
        return out
    }
    function canSelect(entry) {
        return entry && !entry.isSeparator && entry.enabled !== false
    }
    function moveSelection(step) {
        for (let i = selectedIndex + step; i >= 0 && i < displayedItems.length; i += step) {
            if (canSelect(displayedItems[i])) {
                selectedIndex = i
                ensureSelectionVisible()
                return
            }
        }
    }
    function ensureSelectionVisible() {
        const row = items.itemAt(selectedIndex)
        const view = scroll.contentItem
        if (!row || !view)
            return

        const top = row.y
        const bottom = top + row.height
        if (top < view.contentY)
            view.contentY = top
        else if (bottom > view.contentY + view.height)
            view.contentY = Math.min(bottom - view.height, Math.max(0, view.contentHeight - view.height))
    }
    function resetToRoot() { changeStack(app ? [app] : []) }
    function changeStack(next) {
        let depth=next.length, old=menuStack.length
        const returningFrom = depth < old ? menuStack[depth] : null
        motion.stop(); menuStack=next
        if(scroll.contentItem) scroll.contentItem.contentY=0
        const parentIndex = returningFrom ? displayedItems.indexOf(returningFrom) : -1
        selectedIndex = canSelect(displayedItems[parentIndex]) ? parentIndex : displayedItems.findIndex(canSelect)
        Qt.callLater(ensureSelectionVisible)
        if(depth<=1) {contentSlideX=0; contentOpacity=1; previousDepth=1; return}
        contentSlideX=depth>old ? 14 : -14; contentOpacity=0.2; previousDepth=depth
        if(animationsEnabled) motion.restart(); else {contentSlideX=0; contentOpacity=1}
    }
    function back() { if(menuStack.length>1) changeStack(menuStack.slice(0,-1)); else closeRequested() }
    function activate(index) {
        let entry=displayedItems[index]; if(!canSelect(entry)) return
        if(entry.children && entry.children.length) { let next=menuStack.slice(); next.push(entry); changeStack(next) }
        else {actionRequested(app.id,entry.id,menuStack.slice(1).map(n=>n.id),!!entry.checked); closeRequested()}
    }
    Keys.onUpPressed: moveSelection(-1)
    Keys.onDownPressed: moveSelection(1)
    Keys.onReturnPressed: event => { if (!event.isAutoRepeat) activate(selectedIndex) }
    Keys.onEnterPressed: event => { if (!event.isAutoRepeat) activate(selectedIndex) }
    Keys.onRightPressed: event => {
        const entry = displayedItems[selectedIndex]
        if (!event.isAutoRepeat && entry && entry.children && entry.children.length)
            activate(selectedIndex)
    }
    Keys.onLeftPressed: event => { if (!event.isAutoRepeat && menuStack.length > 1) back() }
    Keys.onEscapePressed: event => { if (!event.isAutoRepeat) back() }
    onAppChanged: if(menuStack.length && (!app || !menuStack[0] || menuStack[0].id!==app.id)) resetToRoot()
    onAnimationsEnabledChanged:if(!animationsEnabled){motion.stop();contentSlideX=0;contentOpacity=1}
    Component.onCompleted:resetToRoot()
    ParallelAnimation { id:motion; NumberAnimation { target:root; property:"contentSlideX"; to:0; duration:250; easing.type:Easing.OutCubic } NumberAnimation { target:root; property:"contentOpacity"; to:1; duration:250; easing.type:Easing.OutCubic } }
    Row {
        id:header; width:parent.width; height:24; spacing:12
        Text { id:backIcon; objectName:"trayBack"; visible:root.menuStack.length>1; text:"‹"; width:visible ? 16 : 0; height:24; color:backMouse.containsMouse ? "#a77ef5" : "#aaa3b3"; font.pixelSize:22; verticalAlignment:Text.AlignVCenter
            MouseArea { id:backMouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:root.back() }
        }
        Text { id:headerLabel; objectName:"trayTitle"; width:parent.width-(backIcon.visible ? 28 : 0); height:24; text:root.menuStack.length>1 ? (root.currentNode.text || "Back") : (root.app ? root.app.title : ""); color:"#d1d1d1"; font.family:"Geist"; font.bold:true; font.pixelSize:16; verticalAlignment:Text.AlignVCenter; elide:Text.ElideRight }
    }
    Rectangle { objectName:"trayDivider"; x:0; y:header.height+8; width:parent.width; height:1; color:"#514b5b" }
    ScrollView {
        id:scroll; objectName:"trayScroll"; x:0; y:header.height+17; width:parent.width; height:Math.max(0,parent.height-y); clip:true
        onHeightChanged: Qt.callLater(root.ensureSelectionVisible)
        contentWidth:availableWidth; contentHeight:itemsColumn.implicitHeight; ScrollBar.horizontal.policy:ScrollBar.AlwaysOff
        ScrollBar.vertical:ScrollBar { id:vbar; active:true; policy:ScrollBar.AsNeeded; width:4; contentItem:Rectangle { implicitWidth:4; radius:2; color:"#a77ef5"; opacity:vbar.active ? 0.6 : 0; Behavior on opacity { enabled:root.animationsEnabled; NumberAnimation { duration:150 } } } }
        Column { id:itemsColumn; width:scroll.availableWidth; spacing:8; opacity:root.contentOpacity; transform:Translate { x:root.contentSlideX }
            onPositioningComplete: {
                if (root.activeFocus)
                    Qt.callLater(root.ensureSelectionVisible)
            }
            Repeater {
                id:items
                model:root.displayedItems
                TrayMenuItem { required property var modelData; required property int index; width:itemsColumn.width; entry:modelData; animationsEnabled:root.animationsEnabled; keyboardSelected:root.activeFocus && root.selectedIndex===index; onActivated:root.activate(index) }
            }
        }
    }
}
