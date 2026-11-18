import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
TestCase {
    id:test; name:"SyntheticWallpaper"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false; focus:true } }
    function open(s) { s.requestNamedPanel("wallpaper"); tryVerify(()=>s.centerPill.activeItem!==null); let p=s.centerPill.activeItem; tryVerify(()=>p.initialFocusItem.activeFocus); return p }
    function test_geometry_search_keyboard_and_intent() {
        let s=createTemporaryObject(factory,test), p=open(s)
        compare(p.implicitWidth,1008); compare(p.implicitHeight,216); compare(s.centerPill.width,1040); compare(s.centerPill.height,248)
        compare(p.results.length,8); compare(p.selectedIndex,0)
        let card=findChild(p,"wallpaperCard-0"); verify(card!==null); compare(card.width,240); compare(card.height,162)
        let image=findChild(card,"wallpaperImage-0"); tryCompare(image,"status",Image.Ready); compare(image.fillMode,Image.PreserveAspectCrop)
        let fallback=findChild(card,"wallpaperSoftwareImage"); tryCompare(fallback,"status",Image.Ready); wait(100)
        let pos=card.mapToItem(s,0,0), pixels=grabImage(s); let middle=pixels.pixel(Math.round(pos.x+100),Math.round(pos.y+60)), corner=pixels.pixel(Math.round(pos.x),Math.round(pos.y)); verify(middle.g>0.2 || middle.r>0.2,"fixture image must be visible"); verify(Math.abs(middle.g-corner.g)>0.1,"image and rounded corner must differ")
        wait(120); keyClick(Qt.Key_End); compare(p.selectedIndex,7); tryCompare(p,"contentX",1024)
        keyClick(Qt.Key_PageUp); compare(p.selectedIndex,3); keyClick(Qt.Key_Home); compare(p.selectedIndex,0)
        keyClick(Qt.Key_C); keyClick(Qt.Key_H); keyClick(Qt.Key_R); compare(p.query,"chr"); compare(p.results.length,1)
        keyClick(Qt.Key_Space); keyClick(Qt.Key_X); compare(p.query,"chr x"); compare(p.results.length,0)
        keyClick(Qt.Key_Backspace); keyClick(Qt.Key_Backspace); compare(p.results.length,1)
        keyClick(Qt.Key_Return); compare(s.lastWallpaperIntent.id,"wall-3"); verify(!s.controller.isOpen)
        tryVerify(()=>s.centerPill.activeItem===null); p=open(s); compare(p.query,""); compare(p.selectedIndex,2)
        keyClick(Qt.Key_Escape); verify(!s.controller.isOpen)
    }
    function test_empty_models_and_switching() {
        let s=createTemporaryObject(factory,test); s.singlePill=true; let p=open(s)
        s.wallpaperState.items=[]; compare(p.results.length,0); compare(p.selectedIndex,-1); verify(findChild(p,"wallpaperEmpty").visible)
        keyClick(Qt.Key_End); keyClick(Qt.Key_Return); verify(s.lastWallpaperIntent===null)
        s.requestNamedPanel("calendar"); tryVerify(()=>s.controller.currentPanel==="calendar"); verify(s.centerPill.activeItem!==p)
    }
    function test_mouse_and_image_restriction() {
        let s=createTemporaryObject(factory,test), p=open(s); wait(120)
        let card=findChild(p,"wallpaperCard-1"); verify(card!==null)
        mouseMove(s,5,700); mouseMove(card,120,80); tryVerify(()=>card.hovered); wait(30)
        mouseClick(card,120,80); compare(s.lastWallpaperIntent.id,"wall-2"); verify(!s.controller.isOpen)
        p=open(s); compare(p.selectedIndex,1); p.query="PORTRAIT"; compare(p.results.length,1)
        let clear=findChild(p,"wallpaperClear"); verify(clear.visible); mouseClick(clear,clear.width/2,clear.height/2)
        compare(p.query,""); verify(p.initialFocusItem.activeFocus)
        s.wallpaperState.items=[{id:"../../outside",name:"Invalid asset",source:"file:///not-a-lab-image"}]
        tryVerify(()=>findChild(p,"wallpaperCard-0")!==null)
        card=findChild(p,"wallpaperCard-0"); compare(card.assetIndex,0); compare(card.bundledSource.toString(),"")
    }
    function test_navigation_and_interrupted_scroll() {
        let s=createTemporaryObject(factory,test), p=open(s); wait(100)
        keyClick(Qt.Key_Right); compare(p.selectedIndex,1); keyClick(Qt.Key_Left); compare(p.selectedIndex,0)
        keyClick(Qt.Key_Down); compare(p.selectedIndex,4); keyClick(Qt.Key_Up); compare(p.selectedIndex,0)
        keyClick(Qt.Key_PageDown); compare(p.selectedIndex,4); keyClick(Qt.Key_End); compare(p.selectedIndex,7)
        p.query="horizon"; compare(p.results.length,1); compare(p.selectedIndex,0); compare(p.contentX,0)
        s.requestNamedPanel("launcher"); tryVerify(()=>s.controller.currentPanel==="launcher")
    }
    function test_scroll_animation_interruption() {
        let s=createTemporaryObject(factory,test), p=open(s); wait(120)
        p.animationsEnabled=true; keyClick(Qt.Key_End); compare(p.selectedIndex,7)
        wait(50); verify(p.contentX>0 && p.contentX<1024)
        p.animationsEnabled=false; compare(p.contentX,1024)
        p.animationsEnabled=true; keyClick(Qt.Key_Home); wait(50)
        p.query="portrait"; compare(p.selectedIndex,0); compare(p.contentX,0)
        wait(400); compare(p.contentX,0)
    }
    function test_compact_geometry() {
        for (let w of [320,640,1024,1280,1920]) {
            let s=createTemporaryObject(factory,test); s.width=w; let p=open(s)
            let count=Math.max(1,Math.min(4,Math.floor((w-48)/256)))
            compare(p.visibleCards,count); compare(p.implicitWidth,count*240+(count-1)*16)
            verify(s.centerPill.x>=16 && s.centerPill.x+s.centerPill.width<=w-16)
            s.destroy()
        }
    }
    function test_window_shortcut_and_escape() {
        let component=Qt.createComponent("../../experiments/visual/preview/main.qml"); compare(component.status,Component.Ready)
        let win=component.createObject(test); verify(win!==null); win.requestActivate(); wait(100)
        let s=findChild(win,"previewScene"); s.animationsEnabled=false; s.forceActiveFocus(); keyClick(Qt.Key_F8)
        tryVerify(()=>s.centerPill.activeItem!==null); let p=s.centerPill.activeItem; tryVerify(()=>p.initialFocusItem.activeFocus)
        keyClick(Qt.Key_W); keyClick(Qt.Key_Space); keyClick(Qt.Key_C); compare(p.query,"w c"); compare(s.controller.currentPanel,"wallpaper")
        keyClick(Qt.Key_Escape); verify(win.visible); verify(!s.controller.isOpen); win.destroy()
    }
}
