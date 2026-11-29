import QtQuick
import QtQuick.Window
import QtTest
import "../../experiments/visual/preview/panels" as Panels
import "../../experiments/visual/preview" as Preview

TestCase {
    id:test
    name:"NavigationIconFidelity44"; width:1280; height:720; visible:true; when:windowShown
    Rectangle {
        id:surface; width:40; height:40; color:"white"
        Panels.NavigationIcon { id:mark; x:10; y:10; width:20; height:20; color:"#030107" }
    }
    Component { id:factory; Preview.PreviewScene { width:1280; height:720; animationsEnabled:false; focus:true } }
    function raster() {
        let image=grabImage(surface), d=mark.Window.window.devicePixelRatio, scale=image.width/surface.width, a=[]
        verify(scale>0 && scale<=d)
        for(let y=0;y<40;y++) for(let x=0;x<40;x++) {
            let p=image.pixel(Math.floor(x*scale),Math.floor(y*scale)); a.push(p.r<0.65 && p.g<0.65 && p.b<0.65 ? 1 : 0)
        }
        return a
    }
    function count(a) { return a.reduce((x,y)=>x+y,0) }
    function diff(a,b) { let n=0; for(let i=0;i<a.length;i++) if(a[i]!==b[i]) n++; return n }
    function test_search_clear_clicks() {
        for(let width of [320,1280]) for(let single of [false,true]) for(let spec of [["launcher","launcherClear"],["clipboard","clipboardClearQuery"],["wallpaper","wallpaperClear"]]) {
            let scene=createTemporaryObject(factory,test,{width:width,singlePill:single})
            scene.requestNamedPanel(spec[0]); tryVerify(()=>scene.centerPill.activeItem!==null)
            let panel=scene.centerPill.activeItem; tryVerify(()=>panel.initialFocusItem.activeFocus)
            keyClick(Qt.Key_A); compare(panel.query,"a")
            let clear=findChild(panel,spec[1]); verify(clear && clear.visible)
            mouseClick(clear,clear.width/2,clear.height/2); compare(panel.query,""); verify(panel.initialFocusItem.activeFocus)
            if(spec[0]==="wallpaper") wait(100)
            scene.closePanel(); tryVerify(()=>scene.centerPill.activeItem===null); scene.destroy()
        }
    }
    function test_notification_remove_and_expand() {
        for(let width of [320,1280]) for(let single of [false,true]) {
            let scene=createTemporaryObject(factory,test,{width:width,singlePill:single})
            scene.requestNamedPanel("notificationsCenter"); tryVerify(()=>scene.centerPill.activeItem!==null)
            let panel=scene.centerPill.activeItem; wait(60)
            let group=findChild(panel,"historyGroup-example mail"), chevron=findChild(group,"groupChevron")
            verify(group && chevron && chevron.visible); compare(chevron.symbol,"down")
            mouseClick(chevron,chevron.width/2,chevron.height/2); verify(panel.expandedGroups["example mail"]); compare(chevron.symbol,"up")
            mouseClick(chevron,chevron.width/2,chevron.height/2); verify(!panel.expandedGroups["example mail"])
            let itemGroup=findChild(panel,"historyGroup-workshop chat"), removeItem=findChild(itemGroup,"removeItemButton")
            verify(removeItem && removeItem.visible); mouseClick(removeItem,removeItem.width/2,removeItem.height/2)
            verify(!scene.notificationHistory.history.some(n=>n.notificationId===2)); compare(scene.notificationHistory.history.length,3)
            tryVerify(()=>findChild(panel,"historyGroup-example mail")!==null)
            group=findChild(panel,"historyGroup-example mail"); let removeGroup=findChild(group,"removeGroupButton"); verify(removeGroup && removeGroup.visible); mouseClick(removeGroup,removeGroup.width/2,removeGroup.height/2)
            compare(scene.notificationHistory.history.length,1); verify(!panel.expandedGroups["example mail"])
            scene.destroy()
        }
    }
    function test_shapes_and_negative() {
        tryVerify(()=>mark.available); wait(50)
        let images={}
        for(let name of ["close","up","down","right","check"]) {
            mark.symbol=name; wait(40); images[name]=raster(); verify(count(images[name])>3,name+" must render")
            verify(!images[name][0],name+" must not paint outside bounds")
        }
        verify(diff(images.up,images.down)>3); verify(diff(images.right,images.down)>3)
        verify(diff(images.close,images.check)>3)
        mark.symbol="down"; mark.rotation=180; wait(40); let rotated=raster()
        verify(diff(images.down,rotated)>3,"rotation must visibly change the chevron")
        verify(diff(images.up,rotated)<diff(images.down,rotated),"rotated down must point up")
        mark.rotation=0
        mark.symbol="missing"; wait(40); compare(count(raster()),0)
        mark.symbol="close"; mark.visible=false; wait(40); compare(count(raster()),0)
        mark.visible=true; mark.color="red"; wait(40); compare(count(raster()),0)
        mark.color="#030107"
    }
}
