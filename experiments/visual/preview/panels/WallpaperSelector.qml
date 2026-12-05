import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Synthetic gallery; sources are supplied by the laboratory, never discovered from disk.
Item {
    id: root
    property var wallpaperState
    property bool animationsEnabled: true
    property alias initialFocusItem: search
    property alias query: search.text
    property alias contentX: gallery.contentX
    property real availableWidth: 1008
    property real availableHeight: Infinity
    readonly property int visibleCards: Math.max(1, Math.min(4, Math.floor((availableWidth + cardSpacing) / (cardItemWidth + cardSpacing))))
    readonly property int cardItemWidth: Math.round(240 * cardItemHeight / 162)
    readonly property int cardItemHeight: Math.max(0, Math.min(162, Math.floor(availableHeight - searchBarHeight - cardSpacing)))
    readonly property int cardSpacing:16
    readonly property int searchBarHeight:38
    readonly property real galleryWidth: visibleCards * cardItemWidth + Math.max(0, visibleCards - 1) * cardSpacing
    property int selectedIndex:-1
    property var results:[]
    signal wallpaperRequested(string wallpaperId)
    signal closeRequested()
    implicitWidth: Math.max(Math.min(240, availableWidth), galleryWidth)
    implicitHeight: searchBarHeight + cardSpacing + cardItemHeight
    width:implicitWidth; height:implicitHeight; objectName:"wallpaperSelector"
    function filter() {
        scroll.stop(); gallery.contentX=0
        let q=search.text.toLowerCase(), all=wallpaperState ? wallpaperState.items : []
        results=all.filter(w=>w.name.toLowerCase().includes(q))
        let idx=results.findIndex(w=>w.id===(wallpaperState ? wallpaperState.appliedId : ""))
        selectedIndex=results.length ? Math.max(0,idx) : -1
        if(selectedIndex>=0) { gallery.forceLayout(); ensureVisible(selectedIndex, false) }
    }
    function ensureVisible(index, animate) {
        if(index<0 || index>=results.length) return
        let step=cardItemWidth+cardSpacing, max=Math.max(0,(results.length-visibleCards)*step)
        const origin = gallery.originX
        let target = gallery.contentX - origin
        const first = Math.floor((target + 5) / step), last = first + visibleCards - 1
        if(index<first) target=index*step
        else if(index>last) target=(index-visibleCards+1)*step
        target=origin+Math.max(0,Math.min(max,target)); scroll.stop()
        if(animationsEnabled && animate!==false) {scroll.from=gallery.contentX;scroll.to=target;scroll.start()}
        else gallery.contentX=target
    }
    function select(index) { if(!results.length) return; selectedIndex=Math.max(0,Math.min(index,results.length-1)); ensureVisible(selectedIndex,true) }
    function activate() { if(selectedIndex>=0 && results[selectedIndex]) { wallpaperRequested(results[selectedIndex].id); closeRequested() } }
    function navigate(key) {
        if(key===Qt.Key_Escape || key===Qt.Key_F8) {closeRequested();return true}
        if(key===Qt.Key_Right) select(selectedIndex+1)
        else if(key===Qt.Key_Left) select(selectedIndex-1)
        else if(key===Qt.Key_Down || key===Qt.Key_PageDown) select(selectedIndex+4)
        else if(key===Qt.Key_Up || key===Qt.Key_PageUp) select(selectedIndex-4)
        else if(key===Qt.Key_Home) select(0)
        else if(key===Qt.Key_End) select(results.length-1)
        else if(key===Qt.Key_Return || key===Qt.Key_Enter) activate()
        else return false
        return true
    }
    function scheduleGalleryResize() {
        scroll.stop()
        resizeSettle.restart()
    }
    onVisibleCardsChanged: scheduleGalleryResize()
    onCardItemWidthChanged: scheduleGalleryResize()
    Timer {
        id: resizeSettle; interval: 0; repeat: false
        onTriggered: {
            if (root.selectedIndex >= 0) {
                gallery.forceLayout()
                root.ensureVisible(root.selectedIndex, false)
            }
        }
    }
    onAnimationsEnabledChanged: if(!animationsEnabled) {scroll.stop(); ensureVisible(selectedIndex,false)}
    Connections { target:root.wallpaperState; function onItemsChanged(){root.filter()} }
    Component.onCompleted:filter()
    NumberAnimation { id:scroll; target:gallery; property:"contentX"; duration:350; easing.type:Easing.OutQuint }
    Column {
        anchors.fill:parent; spacing:root.cardSpacing
        Rectangle {
            objectName:"wallpaperSearch"; width:parent.width; height:root.searchBarHeight; radius:14; color:"#211e27"
            RowLayout { anchors.fill:parent; anchors.leftMargin:16; anchors.rightMargin:16; spacing:12
                SearchIcon { color:"#aaa3b3" }
                TextField {
                    id:search; objectName:"wallpaperInput"; Layout.fillWidth:true; background:null
                    placeholderText:"Search wallpapers..."; placeholderTextColor:"#aaa3b3"; color:"#d1d1d1"; font.family:"Geist"; font.pixelSize:14; selectByMouse:true
                    onTextChanged:root.filter()
                    Keys.priority:Keys.BeforeItem
                    Keys.onPressed:event=>{if(root.navigate(event.key)) event.accepted=true}
                }
                NavigationIcon { objectName:"wallpaperClear"; visible:search.text!==""; symbol:"close"; color:"#aaa3b3"; implicitWidth:10.28125; implicitHeight:25
                    MouseArea { anchors.fill:parent; anchors.margins:-5; onClicked:{search.clear();search.forceActiveFocus()} }
                }
            }
        }
        Item {
            width: root.galleryWidth
            height: root.cardItemHeight
            anchors.horizontalCenter: parent.horizontalCenter
            Text { objectName:"wallpaperEmpty"; anchors.centerIn:parent; visible:root.results.length===0; text:search.text==="" ? "No synthetic wallpapers available" : "No wallpapers found"; color:"#aaa3b3"; font.family:"Geist"; font.pixelSize:13 }
            ListView {
                id:gallery; objectName:"wallpaperGallery"; anchors.fill:parent; orientation:ListView.Horizontal; spacing:16; clip:true
                model:root.results; currentIndex:root.selectedIndex; highlightFollowsCurrentItem:false
                boundsBehavior:Flickable.StopAtBounds; flickableDirection:Flickable.HorizontalFlick
                add:Transition { NumberAnimation { properties:"opacity"; from:0; to:1; duration:root.animationsEnabled ? 250 : 0; easing.type:Easing.OutQuint } }
                populate:Transition { NumberAnimation { properties:"opacity"; from:0; to:1; duration:root.animationsEnabled ? 250 : 0; easing.type:Easing.OutQuint } }
                delegate: WallpaperCard {
                    required property var modelData
                    width: root.cardItemWidth
                    height: root.cardItemHeight
                    wallpaper: modelData
                    selected: root.selectedIndex === index
                    animationsEnabled: root.animationsEnabled
                    onActivated: i => { root.select(i); root.activate() }
                }
                ScrollBar.horizontal:ScrollBar { policy:ScrollBar.AlwaysOff }
            }
        }
    }
}
