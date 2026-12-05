import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Synthetic visual fixture. No session clipboard or external process is accessed.
Item {
    id:root
    required property var historyState
    property bool animationsEnabled:true
    property real availableHeight: Infinity
    property alias initialFocusItem: search
    property alias query: search.text
    property int selectedIndex: filtered.length ? 0 : -1
    property string deletingId: ""
    property bool isClearingAll:false
    property var clearingIds:[]
    property var lastIntent:null
    signal copyRequested(var intent)
    signal closeRequested()
    objectName:"clipboardPanel"
    readonly property var filtered: historyState.history.filter(function(n) {
        return n.isImage ? search.text === "" : (n.text || "").toLowerCase().indexOf(search.text.toLowerCase()) >= 0
    })
    readonly property int visibleItems: search.text.trim() === "" || filtered.length===0 ? 7 : Math.min(filtered.length,7)
    readonly property int listHeight: visibleItems*44+Math.max(0,visibleItems-1)*8
    implicitWidth:640; implicitHeight:Math.min(searchRow.height + layout.spacing + listHeight, availableHeight); width:implicitWidth; height:implicitHeight
    onFilteredChanged: { selectedIndex=filtered.length ? 0 : -1; if(list) list.positionViewAtBeginning() }
    function finishDelete() { if(deletingId === "") return; let id=deletingId; deletingId=""; historyState.history=historyState.history.filter(n=>String(n.itemId)!==id) }
    function requestDelete(id) { if(deletingId!=="" || isClearingAll) return; deletingId=String(id); if(animationsEnabled) deleteTimer.restart(); else finishDelete() }
    function finishClear() { if(!isClearingAll) return; historyState.history=historyState.history.filter(n=>clearingIds.indexOf(String(n.itemId))<0); clearingIds=[]; isClearingAll=false }
    function requestClear() { if(isClearingAll || !filtered.length) return; clearingIds=historyState.history.map(n=>String(n.itemId)); isClearingAll=true; if(animationsEnabled) clearTimer.restart(); else finishClear() }
    onAnimationsEnabledChanged: if(!animationsEnabled) { if(deleteTimer.running) { deleteTimer.stop(); finishDelete() } if(clearTimer.running) { clearTimer.stop(); finishClear() } }
    Component.onDestruction: { finishDelete(); finishClear() }
    Timer { id:deleteTimer; interval:180; onTriggered:root.finishDelete() }
    Timer { id:clearTimer; interval:180; onTriggered:root.finishClear() }
    function selectItem(index) { if(index<0 || index>=filtered.length) return; let entry=filtered[index]; lastIntent={itemId:entry.itemId,type:entry.isImage ? "image" : "text"}; copyRequested(lastIntent); closeRequested() }
    function revealSelection() {
        if (selectedIndex >= 0)
            list.positionViewAtIndex(selectedIndex, ListView.Contain)
    }
    function navigate(key) {
        if(key===Qt.Key_Escape || key===Qt.Key_F3) { closeRequested(); return true }
        if(key===Qt.Key_Down) { if(filtered.length) selectedIndex=Math.min(filtered.length-1,selectedIndex+1) }
        else if(key===Qt.Key_Up) { if(selectedIndex>0) selectedIndex--; else selectedIndex=-1 }
        else if (key === Qt.Key_Return || key === Qt.Key_Enter) {
            if (filtered.length)
                selectItem(selectedIndex >= 0 ? selectedIndex : 0)
            return true
        }
        else if(key===Qt.Key_Delete) { if(selectedIndex<0 || selectedIndex>=filtered.length) return false; requestDelete(filtered[selectedIndex].itemId) }
        else return false
        revealSelection()
        return true
    }
    Column {
        id: layout
        anchors.fill:parent; spacing:12
        RowLayout { id:searchRow; objectName:"clipboardSearchRow"; width:parent.width; height:40; spacing:8
            Rectangle { Layout.fillWidth:true; Layout.preferredHeight:40; radius:14; color:"#211e27"
                RowLayout { anchors.fill:parent; anchors.leftMargin:16; anchors.rightMargin:16; spacing:12
                    SearchIcon { color:"#aaa3b3" }
                    TextField { id:search; objectName:"clipboardInput"; Layout.fillWidth:true; background:null; placeholderText:"Search clipboard history..."; placeholderTextColor:"#aaa3b3"; color:"#d1d1d1"; font.family:"Geist"; font.pixelSize:12; selectByMouse:true
                        Keys.priority:Keys.BeforeItem
                        Keys.onPressed: event=> { if(root.navigate(event.key)) event.accepted=true }
                    }
                    NavigationIcon { objectName:"clipboardClearQuery"; visible:search.text!==""; symbol:"close"; color:"#aaa3b3"; implicitWidth:10.28125; implicitHeight:25
                        MouseArea { anchors.fill:parent; anchors.margins:-5; onClicked:{search.clear(); search.forceActiveFocus()} }
                    }
                }
            }
            Rectangle { objectName:"clipboardClearAll"; Layout.preferredWidth:40; Layout.preferredHeight:40; radius:12; color:"#211e27"; visible:root.filtered.length>0 || root.isClearingAll; opacity:root.isClearingAll ? 0.4 : 1
                Text { anchors.centerIn:parent; text:"⌫"; color:"#a77ef5"; font.pixelSize:19 }
                MouseArea { anchors.fill:parent; enabled:!root.isClearingAll; onClicked:root.requestClear() }
            }
        }
        Item { width:parent.width; height:Math.max(0, layout.height - searchRow.height - layout.spacing); clip:true
            Text { objectName:"clipboardEmpty"; anchors.centerIn:parent; text:search.text === "" ? "Clipboard is empty" : "No results found"; color:"#aaa3b3"; font.family:"Geist"; font.pixelSize:13; visible:opacity>0.001; opacity:root.filtered.length===0 && !root.isClearingAll && root.deletingId==="" ? 1 : 0
                Behavior on opacity { enabled:root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutCubic } }
            }
            ListView { id:list; objectName:"clipboardList"; width:parent.width; height:parent.height; clip:true; spacing:8; model:root.filtered; currentIndex:root.selectedIndex; boundsBehavior:Flickable.StopAtBounds
                onHeightChanged: {
                    if (search.activeFocus)
                        Qt.callLater(root.revealSelection)
                }
                x:root.isClearingAll ? 40 : 0; opacity:root.isClearingAll ? 0 : 1; scale:root.isClearingAll ? 0.94 : 1
                Behavior on x { enabled:root.animationsEnabled; NumberAnimation { duration:180; easing.type:Easing.OutCubic } }
                Behavior on opacity { enabled:root.animationsEnabled; NumberAnimation { duration:180; easing.type:Easing.OutQuad } }
                Behavior on scale { enabled:root.animationsEnabled; NumberAnimation { duration:180; easing.type:Easing.OutCubic } }
                highlight:Rectangle { objectName:"clipboardHighlight"; radius:16; color:"#211e27" }
                highlightMoveDuration:root.animationsEnabled ? 150 : 0; highlightResizeDuration:root.animationsEnabled ? 150 : 0
                displaced:Transition { enabled:root.animationsEnabled; NumberAnimation { properties:"y"; duration:150; easing.type:Easing.OutCubic } }
                delegate:Item {
                    id:row; required property var modelData; required property int index
                    readonly property bool removing:root.deletingId===String(modelData.itemId)
                    objectName:"clipboardItem-"+modelData.itemId; width:list.width; height:removing ? 0 : modelData.isImage ? 108 : 44; opacity:removing ? 0 : 1; clip:true
                    Behavior on height { enabled:root.animationsEnabled; NumberAnimation { duration:180; easing.type:Easing.InOutCubic } }
                    Behavior on opacity { enabled:root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutQuad } }
                    Item { x:row.removing ? 36 : 0; width:parent.width; height:parent.height; scale:row.removing ? 0.94 : 1
                        Behavior on x { enabled:root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutCubic } }
                        Behavior on scale { enabled:root.animationsEnabled; NumberAnimation { duration:150; easing.type:Easing.OutCubic } }
                        Rectangle { anchors.fill:parent; radius:16; color:"#211e27"; visible:hover.containsMouse && root.selectedIndex!==row.index }
                        MouseArea { id:hover; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; enabled:!row.removing; onClicked:root.selectItem(row.index) }
                        Text { anchors.left:parent.left; anchors.right:deleteButton.left; anchors.leftMargin:16; anchors.rightMargin:16; anchors.verticalCenter:parent.verticalCenter; visible:!row.modelData.isImage; text:row.modelData.text; color:root.selectedIndex===row.index ? "#a77ef5" : "#d1d1d1"; font.family:"Geist"; font.pixelSize:12; font.bold:root.selectedIndex===row.index; elide:Text.ElideRight; scale:root.selectedIndex===row.index ? 1.02 : 1; transformOrigin:Item.Left
                            Behavior on scale { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutQuint } }
                        }
                        Item { objectName:"clipboardImagePreview"; x:16; anchors.verticalCenter:parent.verticalCenter; width:140; height:88; visible:row.modelData.isImage
                            Rectangle { anchors.fill:parent; radius:8; color:"#51406d"; Rectangle { x:14; y:15; width:50; height:50; radius:25; color:"#a77ef5" } Rectangle { x:65; y:37; width:54; height:32; radius:6; color:"#f57eb6" } }
                        }
                        NavigationIcon { id:deleteButton; objectName:"clipboardDelete-"+row.modelData.itemId; anchors.right:parent.right; anchors.rightMargin:12; anchors.verticalCenter:parent.verticalCenter; symbol:"close"; color:"#aaa3b3"; implicitWidth:11.4375; implicitHeight:28
                            MouseArea { anchors.fill:parent; anchors.margins:-7; enabled:!row.removing; onClicked:root.requestDelete(row.modelData.itemId) }
                        }
                    }
                }
            }
        }
    }
}
