import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Source-derived visual fixture. All activations are inert signals.
Item {
    id:root
    property bool animationsEnabled:true
    property real availableHeight: Infinity
    property alias initialFocusItem: search
    property alias query: search.text
    property int selectedIndex: results.length ? 0 : -1
    property int expandedIndex: -1
    property int actionIndex: -1
    property var lastIntent: null
    readonly property color resultForeground: "#d1d1d1"
    signal activationRequested(var intent)
    signal closeRequested()
    readonly property var apps: [
        {type:"app",name:"Workshop Browser",icon:"◉",subtitle:"Browse examples",actions:["New window","Private window"]},
        {type:"app",name:"Studio Terminal",icon:"▣",subtitle:"Terminal demo",actions:["New session","Open settings"]},
        {type:"app",name:"Notes Laboratory",icon:"✎",subtitle:"Synthetic notes",actions:[]},
        {type:"app",name:"Image Viewer Demo",icon:"▧",subtitle:"View images",actions:[]},
        {type:"app",name:"File Explorer Demo",icon:"▤",subtitle:"Files",actions:["New window"]},
        {type:"app",name:"Sound Workshop",icon:"♫",subtitle:"Audio demo",actions:[]},
        {type:"app",name:"Configuration Demo",icon:"⚙",subtitle:"Settings",actions:[]},
        {type:"app",name:"Calendar Demo",icon:"▦",subtitle:"Dates",actions:[]},
        {type:"app",name:"Design Preview",icon:"◇",subtitle:"A deliberately long synthetic subtitle for testing elision",actions:[]}
    ]
    readonly property var results: buildResults(query)
    readonly property bool searching: query.trim()!==""
    readonly property string emptyMessage: {
        let m=query.replace(/^\s+/, "").match(/^(g|yt|w|gh|ddg)\s+$/i)
        return m ? "Type what to search on " + ({g:"Google",yt:"YouTube",w:"Wikipedia",gh:"GitHub",ddg:"DuckDuckGo"}[m[1].toLowerCase()]) : "No results found"
    }
    readonly property int visibleItems: !searching || results.length===0 ? 7 : Math.min(results.length,7)
    readonly property int extraHeight: expandedIndex>=0 && results[expandedIndex] && results[expandedIndex].actions ? results[expandedIndex].actions.length*34+Math.max(0,results[expandedIndex].actions.length-1)*4+8 : 0
    readonly property int listHeight: visibleItems*44+Math.max(0,visibleItems-1)*8+Math.min(extraHeight,200)
    objectName:"launcher"; implicitWidth:640; implicitHeight:Math.min(searchRow.height + layout.spacing + listHeight, availableHeight)
    width:implicitWidth; height:implicitHeight
    function buildResults(raw) {
        let text=raw.trim(), lower=text.toLowerCase(), out=[]
        if(lower.startsWith(">")) {
            let term=lower.slice(1).trim(), commands=["Settings","Keybinds","Package Manager","Pomodoro"]
            for(let name of commands) if(name.toLowerCase().indexOf(term)>=0) out.push({type:"command",name:name,subtitle:"Synthetic command",actions:[]})
            if(!out.length && term) out.push({type:"run",name:text.slice(1).trim(),subtitle:"Run in kitty (simulated)",actions:[]})
            return out
        }
        let match=raw.replace(/^\s+/,"").match(/^(g|yt|w|gh|ddg)\s+(.*)$/i)
        if(match) return match[2].trim() ? [{type:"search",name:match[2].trim(),subtitle:"Search "+match[1].toUpperCase()+" (simulated)",actions:[]}] : []
        if(lower.replace(/\s/g,"")==="12+8") return [{type:"calculator",name:"12 + 8 = 20",subtitle:"Copy result (simulated)",actions:[]}]
        for(let app of apps) if(app.name.toLowerCase().indexOf(lower)>=0) out.push(app)
        return out
    }
    function resetSelection() { selectedIndex=results.length ? 0 : -1; expandedIndex=-1; actionIndex=-1; if(list) list.positionViewAtBeginning() }
    onResultsChanged: resetSelection()
    function revealSelection() {
        if (selectedIndex < 0 || list.height <= 0)
            return
        if (actionIndex < 0) {
            list.positionViewAtIndex(selectedIndex, ListView.Contain)
            return
        }
        list.forceLayout()
        let row = list.itemAtIndex(selectedIndex)
        if (!row) {
            list.positionViewAtIndex(selectedIndex, ListView.Contain)
            list.forceLayout()
            row = list.itemAtIndex(selectedIndex)
        }
        const action = row?.actionAt(actionIndex)
        if (!action || action.mapToItem(row, 0, action.height).y > row.height + 0.5)
            return
        const top = action.mapToItem(list, 0, 0).y
        const visibleHeight = Math.min(action.height, list.height)
        const offset = top < 0 ? top : Math.max(0, top + visibleHeight - list.height)
        const maxY = list.originY + Math.max(0, list.contentHeight - list.height)
        list.contentY = Math.max(list.originY, Math.min(maxY, list.contentY + offset))
    }
    function navigate(key) {
        if(key===Qt.Key_Escape || key===Qt.Key_F2) { closeRequested(); return true }
        if(key===Qt.Key_Down) {
            if(selectedIndex>=0 && expandedIndex===selectedIndex && actionIndex < results[selectedIndex].actions.length-1) actionIndex++
            else if(results.length) { expandedIndex=-1; actionIndex=-1; selectedIndex=Math.min(results.length-1,selectedIndex+1) }
        } else if(key===Qt.Key_Up) {
            if(expandedIndex===selectedIndex && actionIndex>=0) actionIndex--
            else if(results.length) { expandedIndex=-1; actionIndex=-1; selectedIndex=Math.max(0,selectedIndex-1) }
        } else if(key===Qt.Key_Right) {
            if(selectedIndex>=0 && results[selectedIndex].actions && results[selectedIndex].actions.length && expandedIndex!==selectedIndex) { expandedIndex=selectedIndex; actionIndex=0 }
            else return false
        } else if(key===Qt.Key_Left) {
            if(expandedIndex>=0) { expandedIndex=-1; actionIndex=-1 } else return false
        } else if(key===Qt.Key_Return || key===Qt.Key_Enter) {
            if(selectedIndex>=0 && results[selectedIndex]) { let r=results[selectedIndex]; lastIntent={type:r.type,name:r.name,action:expandedIndex===selectedIndex && actionIndex>=0 ? r.actions[actionIndex] : ""}; activationRequested(lastIntent); closeRequested() }
            return true
        } else return false
        revealSelection()
        return true
    }
    Column {
        id: layout
        anchors.fill:parent; spacing:12
        Rectangle {
            id: searchRow
            objectName:"launcherSearch"; width:parent.width; height:40; radius:14; color:"#211e27"
            RowLayout { anchors.fill:parent; anchors.leftMargin:16; anchors.rightMargin:16; spacing:12
                SearchIcon { color:"#aaa3b3" }
                TextField {
                    id:search; objectName:"launcherInput"; Layout.fillWidth:true; background:null
                    placeholderText:"Search apps, > commands or math..."; placeholderTextColor:"#aaa3b3"; color:"#d1d1d1"; font.family:"Geist"; font.pixelSize:12; selectByMouse:true
                    Keys.priority:Keys.BeforeItem
                    Keys.onPressed: event => { if(root.navigate(event.key)) event.accepted=true }
                }
                NavigationIcon { objectName:"launcherClear"; visible:search.text!==""; symbol:"close"; color:"#aaa3b3"; implicitWidth:10.28125; implicitHeight:25
                    MouseArea { anchors.fill:parent; anchors.margins:-5; onClicked:{ search.clear(); search.forceActiveFocus() } }
                }
            }
        }
        Item {
            width:parent.width; height:Math.max(0, layout.height - searchRow.height - layout.spacing); clip:true
            Text { objectName:"launcherEmpty"; anchors.centerIn:parent; text:root.emptyMessage; color:"#aaa3b3"; font.family:"Geist"; font.pixelSize:13; visible:root.results.length===0 && root.searching }
            ListView {
                id:list; objectName:"launcherList"; anchors.fill:parent; model:root.results; spacing:8; clip:true; currentIndex:root.selectedIndex; boundsBehavior:Flickable.StopAtBounds
                onHeightChanged: {
                    if (search.activeFocus)
                        Qt.callLater(root.revealSelection)
                }
                highlight:Rectangle { radius:16; color:"#211e27" }
                highlightMoveDuration:root.animationsEnabled ? 150 : 0
                delegate:Item {
                    id:row; required property var modelData; required property int index
                    objectName:"launcherResult-"+index; width:list.width; height:44+(root.expandedIndex===index ? (modelData.actions.length*34+Math.max(0,modelData.actions.length-1)*4+8) : 0); clip:true
                    function actionAt(actionIndex) { return actionRepeater.itemAt(actionIndex) }
                    onHeightChanged: {
                        if (root.expandedIndex === index && root.actionIndex >= 0 && search.activeFocus)
                            Qt.callLater(root.revealSelection)
                    }
                    Behavior on height { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutQuint } }
                    Rectangle { width:parent.width; height:44; radius:16; color:"#211e27"; visible:hover.containsMouse && root.selectedIndex!==row.index }
                    MouseArea { id:hover; width:parent.width; height:44; hoverEnabled:true; acceptedButtons:Qt.LeftButton|Qt.RightButton; cursorShape:Qt.PointingHandCursor
                        onClicked: mouse => { root.selectedIndex=row.index; if(mouse.button===Qt.RightButton && row.modelData.actions.length) { root.expandedIndex=root.expandedIndex===row.index ? -1 : row.index; root.actionIndex=-1 } else if(mouse.button===Qt.LeftButton) root.navigate(Qt.Key_Return) }
                    }
                    RowLayout { x:16; y:0; width:parent.width-32; height:44; spacing:12
                        Text { text:row.modelData.icon || "◇"; color:root.selectedIndex===row.index ? "#a77ef5" : "#aaa3b3"; font.pixelSize:20; Layout.preferredWidth:24; horizontalAlignment:Text.AlignHCenter }
                        Text {
                            text: row.modelData.name
                            color: root.selectedIndex === row.index ? "#a77ef5" : root.resultForeground
                            font.family: "Geist"
                            font.pixelSize: 12
                            font.bold: root.selectedIndex === row.index
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: row.modelData.subtitle || ""
                            color: Qt.rgba(root.resultForeground.r, root.resultForeground.g, root.resultForeground.b, 0.4)
                            font.family: "Geist"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                            Layout.maximumWidth: row.width / 3
                        }
                        NavigationIcon { objectName:"launcherChevron-"+row.index; visible:row.modelData.actions.length>0; symbol:"down"; rotation:root.expandedIndex===row.index ? 180 : 0; color:"#aaa3b3"; implicitWidth:7.671875; implicitHeight:31
                            Behavior on rotation { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutQuint } }
                            MouseArea { anchors.fill:parent; anchors.margins:-8; onClicked:{root.selectedIndex=row.index; root.expandedIndex=root.expandedIndex===row.index ? -1 : row.index; root.actionIndex=-1} }
                        }
                    }
                    Column { x:52; y:52; width:parent.width-68; spacing:4
                        onPositioningComplete: {
                            if (root.expandedIndex === row.index && root.actionIndex >= 0 && search.activeFocus)
                                Qt.callLater(root.revealSelection)
                        }
                        Repeater { id: actionRepeater; model:root.expandedIndex===row.index ? row.modelData.actions : []
                            Rectangle { required property string modelData; required property int index; objectName:"launcherAction-" + index; width:parent.width; height:34; radius:10; color:root.actionIndex===index && root.selectedIndex===row.index ? "#312a3b" : "transparent"
                                Text { anchors.left:parent.left; anchors.leftMargin:12; anchors.verticalCenter:parent.verticalCenter; text:parent.modelData; color:"#d1d1d1"; font.family:"Geist"; font.pixelSize:12 }
                                MouseArea { anchors.fill:parent; onClicked:{root.actionIndex=parent.index; root.navigate(Qt.Key_Return)} }
                            }
                        }
                    }
                }
            }
        }
    }
}
