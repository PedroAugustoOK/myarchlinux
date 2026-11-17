import QtQuick
import QtQuick.Layouts
Item {
    id:root
    property bool animationsEnabled:true
    property int pendingActionIndex:-1
    property alias initialFocusItem:menu
    readonly property var actions:[{id:"lock",label:"Lock",confirm:false},{id:"suspend",label:"Suspend",confirm:true},{id:"logout",label:"Logout",confirm:true},{id:"reboot",label:"Reboot",confirm:true},{id:"shutdown",label:"Shutdown",confirm:true}]
    signal intent(string actionId)
    signal closeRequested()
    objectName:"powerMenu"; implicitWidth:320; implicitHeight:48; width:implicitWidth; height:implicitHeight
    function activate(index) { if(index<0 || index>=actions.length) return; if(actions[index].confirm) pendingActionIndex=index; else { intent(actions[index].id); closeRequested() } }
    onPendingActionIndexChanged: { if(pendingActionIndex<0) menu.forceActiveFocus(); else { confirmation.currentIndex=0; confirmation.forceActiveFocus() } }
    ActionMenu {
        id:menu; objectName:"powerMainMenu"; anchors.fill:parent; actionModel:root.actions; animationsEnabled:root.animationsEnabled
        opacity:root.pendingActionIndex<0 ? 1 : 0; scale:root.pendingActionIndex<0 ? 1 : 0.95; visible:opacity>0; enabled:root.pendingActionIndex<0
        onActionTriggered:index=>root.activate(index); onCloseRequested:root.closeRequested()
        Behavior on opacity { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutCubic } }
        Behavior on scale { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutBack } }
    }
    RowLayout {
        anchors.fill:parent; spacing:0; opacity:root.pendingActionIndex>=0 ? 1 : 0; scale:root.pendingActionIndex>=0 ? 1 : 0.95; visible:opacity>0; enabled:root.pendingActionIndex>=0
        Item { Layout.preferredWidth:16 }
        Text { objectName:"powerConfirmation"; Layout.fillWidth:true; text:"Confirm "+(root.pendingActionIndex>=0 ? root.actions[root.pendingActionIndex].label : "")+"?"; font.family:"Geist"; font.pixelSize:12; font.bold:true; color:"#d1d1d1"; elide:Text.ElideRight }
        ActionMenu { id:confirmation; objectName:"powerConfirmMenu"; Layout.preferredWidth:128; Layout.preferredHeight:48; actionModel:[{id:"cancel",label:"Cancel"},{id:"confirm",label:"Confirm"}]; animationsEnabled:root.animationsEnabled
            onActionTriggered:index=>{ if(index===0) root.pendingActionIndex=-1; else if(root.pendingActionIndex>=0) { root.intent(root.actions[root.pendingActionIndex].id); root.closeRequested() } }
            onCloseRequested:root.closeRequested()
        }
        Behavior on opacity { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutCubic } }
        Behavior on scale { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutBack } }
    }
}
