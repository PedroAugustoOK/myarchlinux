import QtQuick
Item {
    id:root
    required property var syntheticState
    property bool animationsEnabled:true
    property alias initialFocusItem:menu
    readonly property var actions: [
        {id:"full",label:"Full Screen"},{id:"full_3s",label:"Full (3s)"},{id:"area",label:"Select Area"},{id:"area_3s",label:"Area (3s)"},
        {id:"window",label:"Current Window"},{id:"ocr",label:"Extract Text"}
    ].concat(syntheticState.recordingRunning ? [{id:"stop_record",label:"Stop Record"}] : [{id:"record_area",label:"Record Area"},{id:"record_full",label:"Record Full"}])
    signal intent(string actionId)
    signal closeRequested()
    objectName:"screenCapture"; implicitWidth:64*actions.length; implicitHeight:48; width:implicitWidth; height:implicitHeight
    ActionMenu { id:menu; objectName:"captureMenu"; anchors.fill:parent; actionModel:root.actions; animationsEnabled:root.animationsEnabled
        onActionTriggered:index=>{
            if(index<0 || index>=root.actions.length) return
            let id=root.actions[index].id; root.intent(id)
            if(id==="record_area" || id==="record_full") root.syntheticState.recordingRunning=true
            else if(id==="stop_record") root.syntheticState.recordingRunning=false
            root.closeRequested()
        }
        onCloseRequested:root.closeRequested()
    }
}
