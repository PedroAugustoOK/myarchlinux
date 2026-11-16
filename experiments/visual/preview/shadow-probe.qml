import QtQuick
import QtQuick.Window
import Original as Original
import Adapted as Adapted
Window {
    id: win
    visible: true; width: 440; height: 220; color: "white"
    Item {
        id: frame; width: 400; height: 180; anchors.centerIn: parent
        Rectangle { anchors.fill: parent; color: "white" }
        Original.IslandBackground { id: original; x:40; y:60; width:120; height:60; radius:18 }
        Adapted.IslandBackground { id: adapted; x:240; y:60; width:120; height:60; radius:18; color:"#888888"; shadowColor:"#cc000000"; compositorShadow:true; shadowRange:20; shadowSpread:2 }
    }
    Timer { interval:1000; running:true; onTriggered: {
        const api=frame.GraphicsInfo.api
        frame.grabToImage(function(a) {
            if (!a.saveToFile("shadow-on.png")) { Qt.exit(2); return }
            original.enableShadow=false; adapted.enableShadow=false; off.api=api; off.start()
        })
    }}
    Timer { id:off; property int api; interval:300; onTriggered: frame.grabToImage(function(b) {
        if (!b.saveToFile("shadow-off.png")) { Qt.exit(3); return }
        Qt.exit(api===GraphicsInfo.OpenGL ? 11 : api===GraphicsInfo.Software ? 12 : 13)
    }) }
}
