import QtQuick
import QtQuick.Window
import QtTest
import "../../experiments/visual/preview" as Preview
import "../../experiments/visual/preview/panels" as Panels

TestCase {
    id: test
    name: "NotificationIconFidelity43"
    width:1280; height:720; visible:true; when:windowShown
    Rectangle {
        id:surface; width:60; height:60; color:"#030107"
        Panels.NotificationIcon { id:sample; x:6; y:6; width:48; height:48; tint:"#d1d1d1" }
    }
    Component { id:factory; Preview.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    function pixels(image) {
        let d=sample.Window.window.devicePixelRatio, data=[], pixelScale=image.width/surface.width
        verify(pixelScale>0 && pixelScale<=d,"grab dimensions must be compatible with window DPR")
        for(let y=0;y<60;y++) for(let x=0;x<60;x++) {
            let c=image.pixel(Math.floor(x*pixelScale),Math.floor(y*pixelScale))
            data.push(c.r>0.4 && c.g>0.4 && c.b>0.4 ? 1 : 0)
        }
        return data
    }
    function sum(data) { return data.reduce((a,b)=>a+b,0) }
    function test_pixels_and_negative_controls() {
        tryVerify(()=>sample.available); wait(50)
        let normal=pixels(grabImage(surface)); verify(sum(normal)>100,"bell must render visible foreground")
        verify(!normal[0],"background outside icon must be dark")
        sample.symbol="bell-off"; wait(50); let muted=pixels(grabImage(surface)), changed=0
        for(let i=0;i<normal.length;i++) if(normal[i]!==muted[i]) changed++
        verify(changed>20,"mute state must change the rendered drawing")
        sample.symbol="trash"; wait(50); verify(sum(pixels(grabImage(surface)))>100,"trash must render")
        sample.tint="#ff0000"; wait(50); verify(sum(pixels(grabImage(surface)))===0,"incorrect color must fail foreground check")
        sample.tint="#d1d1d1"; sample.visible=false; wait(30); compare(sum(pixels(grabImage(surface))),0)
        sample.visible=true; sample.symbol="missing"; wait(50); compare(sum(pixels(grabImage(surface))),0)
        sample.symbol="bell"
    }
    function test_small_symbols_render() {
        sample.width=12; sample.height=12; sample.tint="#d1d1d1"; sample.visible=true
        sample.symbol="bell"; wait(40); let bell=pixels(grabImage(surface)); verify(sum(bell)>3)
        sample.symbol="bell-off"; wait(40); let off=pixels(grabImage(surface)); verify(sum(off)>3)
        let different=0; for(let i=0;i<bell.length;i++) if(bell[i]!==off[i]) different++
        verify(different>0,"12-unit bell-off must differ from bell")
        sample.symbol="trash"; wait(40); verify(sum(pixels(grabImage(surface)))>3)
        sample.tint="#ff0000"; wait(40); compare(sum(pixels(grabImage(surface))),0)
        sample.symbol="missing"; sample.tint="#d1d1d1"; wait(40); compare(sum(pixels(grabImage(surface))),0)
        sample.width=48; sample.height=48; sample.symbol="bell"
    }
    function test_controls_and_history() {
        for (let width of [320,1280]) for (let single of [false,true]) {
            let scene=createTemporaryObject(factory,test,{width:width,singlePill:single})
            scene.requestNamedPanel("notificationsCenter"); tryVerify(()=>scene.centerPill.activeItem!==null)
            let panel=scene.centerPill.activeItem, mute=findChild(panel,"muteButton"), clear=findChild(panel,"clearButton")
            let mi=findChild(panel,"muteIcon"), ci=findChild(panel,"clearIcon"), cm=findChild(panel,"clearHistoryMouse")
            compare(panel.implicitWidth,400); compare(panel.implicitHeight,450)
            compare(scene.centerPill.width,width===320 ? 288 : 432); compare(scene.centerPill.height,482)
            compare(mute.width,58); compare(clear.width,64); compare(mi.width,12); compare(ci.width,12)
            for(let name of ["muteContent","clearContent"]) { let row=findChild(panel,name); verify(row.width<=row.parent.width,"button content must fit") }
            let p=mute.mapToItem(scene,0,0), q=clear.mapToItem(scene,0,0)
            verify(p.x>=0 && q.x+clear.width<=width,"header controls must fit viewport")
            compare(mute.Accessible.name,"Mute"); compare(clear.Accessible.name,"Clear All")
            verify(cm.enabled); compare(mi.symbol,"bell"); compare(mi.tint,Qt.color("#a77ef5")); compare(ci.tint,Qt.color("#a77ef5"))
            mouseClick(mute,29,13); verify(scene.notificationHistory.dnd)
            compare(mi.symbol,"bell-off"); compare(mi.tint,Qt.color("#030107")); compare(mute.Accessible.name,"Unmute")
            mouseClick(mute,29,13); verify(!scene.notificationHistory.dnd); compare(mi.symbol,"bell")
            mute.Accessible.pressAction(); verify(scene.notificationHistory.dnd)
            mute.Accessible.pressAction(); verify(!scene.notificationHistory.dnd)
            scene.notificationHistory.history=[]; verify(!cm.enabled && !clear.enabled); compare(clear.opacity,0.4)
            clear.Accessible.pressAction(); compare(scene.notificationHistory.history.length,0)
            let empty=findChild(panel,"emptyBell"); verify(empty.visible); compare(empty.width,48); compare(empty.height,48)
            mouseClick(clear,32,13); compare(scene.notificationHistory.history.length,0)
            mouseClick(mute,29,13); verify(scene.notificationHistory.dnd && !cm.enabled); compare(mi.symbol,"bell-off")
            mouseClick(mute,29,13); verify(!scene.notificationHistory.dnd)
            scene.notificationHistory.history=[{notificationId:11,appName:"Demo",summary:"Test",body:"",timestamp:1}]
            verify(clear.enabled); clear.Accessible.pressAction(); compare(scene.notificationHistory.history.length,0)
            scene.notificationHistory.history=[{notificationId:11,appName:"Demo",summary:"Test",body:"",timestamp:1}]
            scene.animationsEnabled=true; mouseClick(clear,32,13); verify(panel.isClearingAll && !cm.enabled)
            scene.notificationHistory.history=scene.notificationHistory.history.concat([{notificationId:12,appName:"New",summary:"New",body:"",timestamp:2}])
            tryVerify(()=>!panel.isClearingAll); compare(scene.notificationHistory.history.length,1); compare(scene.notificationHistory.history[0].notificationId,12)
            mouseClick(mute,29,13); verify(scene.notificationHistory.dnd)
            mouseClick(clear,32,13); verify(panel.isClearingAll && !cm.enabled); compare(mi.symbol,"bell-off")
            scene.animationsEnabled=false; compare(scene.notificationHistory.history.length,0)
            scene.closePanel(); tryVerify(()=>scene.centerPill.activeItem===null)
            scene.requestNamedPanel("notificationsCenter"); tryVerify(()=>scene.centerPill.activeItem!==null)
            verify(findChild(scene.centerPill.activeItem,"emptyBell").visible)
            scene.notificationHistory.history=[{notificationId:13,appName:"Demo",summary:"Closing",body:"",timestamp:3}]
            scene.animationsEnabled=true
            let reopened=scene.centerPill.activeItem, reopenedClear=findChild(reopened,"clearButton")
            mouseClick(reopenedClear,32,13); verify(reopened.isClearingAll)
            scene.closePanel(); tryVerify(()=>scene.centerPill.activeItem===null,2000)
            compare(scene.notificationHistory.history.length,0); scene.destroy()
        }
    }
}
