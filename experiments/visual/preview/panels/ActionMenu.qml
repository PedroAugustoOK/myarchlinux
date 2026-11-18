import QtQuick
import QtQuick.Controls as Controls

// Small source-derived menu. Icons are local geometric substitutes.
ListView {
    id:root
    property var actionModel:[]
    property bool animationsEnabled:true
    signal actionTriggered(int index)
    signal closeRequested()
    objectName:"actionMenu"
    width:64*actionModel.length; height:48
    orientation:ListView.Horizontal; spacing:0; model:actionModel; currentIndex:0
    clip:true; focus:true; keyNavigationEnabled:false
    highlightFollowsCurrentItem:true; highlightMoveDuration:animationsEnabled ? 250 : 0
    onWidthChanged: resizeTimer.restart()
    Timer { id:resizeTimer; interval:0; repeat:false; onTriggered:root.positionViewAtIndex(root.currentIndex,ListView.Contain) }
    onActionModelChanged: if(currentIndex>=actionModel.length) currentIndex=Math.max(0,actionModel.length-1)
    Keys.onPressed:event=>{
        if(event.key===Qt.Key_Left) currentIndex=Math.max(0,currentIndex-1)
        else if(event.key===Qt.Key_Right) currentIndex=Math.min(actionModel.length-1,currentIndex+1)
        else if(event.key===Qt.Key_Return || event.key===Qt.Key_Enter || event.key===Qt.Key_Space) actionTriggered(currentIndex)
        else if(event.key===Qt.Key_Escape) closeRequested()
        else return
        if (event.key===Qt.Key_Left || event.key===Qt.Key_Right) positionViewAtIndex(currentIndex,ListView.Contain)
        event.accepted=true
    }
    highlight:Item { width:64; height:48; Rectangle { anchors.fill:parent; anchors.margins:2; radius:12; color:"#a77ef5" } }
    delegate:Item {
        id:cell; required property var modelData; required property int index
        objectName:"action-"+modelData.id; width:64; height:48
        Rectangle { anchors.fill:parent; anchors.margins:2; radius:12; color:hover.hovered && root.currentIndex!==cell.index ? "#211e27" : "transparent" }
        Canvas {
            id:icon; objectName:"actionIcon"; anchors.centerIn:parent; width:16; height:16
            property color ink:root.currentIndex===cell.index ? "#030107" : "#d1d1d1"
            onInkChanged:requestPaint()
            onPaint: {
                let c=getContext("2d"); c.reset(); c.strokeStyle=ink; c.lineWidth=1.7; c.lineCap="round"; c.lineJoin="round"; c.beginPath()
                let id=cell.modelData.id
                if(id==="lock") { c.rect(3,7,10,7); c.moveTo(5,7); c.lineTo(5,5); c.arc(8,5,3,Math.PI,0); c.lineTo(11,7) }
                else if(id==="suspend") { c.arc(8,8,6,0.8,5.2); c.arc(11,5,5,2,4.5,true) }
                else if(id==="record_full") { c.rect(2,4,8,8); c.moveTo(10,6); c.lineTo(14,4); c.lineTo(14,12); c.lineTo(10,10) }
                else if(id==="shutdown") { c.arc(8,8,6,-0.8,4.0); c.moveTo(8,1); c.lineTo(8,8) }
                else if(id==="reboot") { c.arc(8,8,5,0,5.2); c.moveTo(12,1); c.lineTo(12,5); c.lineTo(8,5) }
                else if(id==="logout") { c.rect(2,2,8,12); c.moveTo(7,8); c.lineTo(14,8); c.moveTo(11,5); c.lineTo(14,8); c.lineTo(11,11) }
                else if(id==="cancel") { c.moveTo(3,3); c.lineTo(13,13); c.moveTo(13,3); c.lineTo(3,13) }
                else if(id==="confirm") { c.moveTo(2,8); c.lineTo(6,12); c.lineTo(14,3) }
                else if(id==="stop_record") { c.rect(4,4,8,8) }
                else if(id==="full_3s" || id==="area_3s") { c.arc(8,8,6,0,2*Math.PI); c.moveTo(8,4); c.lineTo(8,8); c.lineTo(11,10) }
                else if(id==="ocr") { c.moveTo(3,12); c.lineTo(7,3); c.lineTo(11,12); c.moveTo(5,9); c.lineTo(9,9); c.moveTo(12,5); c.lineTo(14,5) }
                else { c.rect(2,3,12,9); c.moveTo(5,14); c.lineTo(11,14); if(id==="area" || id==="record_area") { c.moveTo(5,6); c.lineTo(11,6); c.lineTo(11,10); c.lineTo(5,10); c.closePath() } }
                c.stroke()
            }
        }
        Controls.ToolTip { objectName:"actionTooltip-"+cell.modelData.id; text:cell.modelData.label; visible:hover.hovered; delay:300; timeout:3000 }
        HoverHandler { id:hover; cursorShape:Qt.PointingHandCursor; onHoveredChanged:if(hovered) root.currentIndex=cell.index }
        TapHandler { onTapped:{root.currentIndex=cell.index; root.actionTriggered(cell.index)} }
    }
}
