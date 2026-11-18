import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
TestCase {
    id:test; name:"CompactGeometry"; width:1920; height:1080; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { animationsEnabled:false; focus:true } }
    function open(s, name) { s.requestNamedPanel(name); tryVerify(()=>s.centerPill.activeItem!==null); return s.centerPill.activeItem }
    function contained(item, container, margin) {
        let a=item.mapToItem(container,0,0), b=item.mapToItem(container,item.width,item.height)
        return a.x>=margin-0.6 && b.x<=container.width-margin+0.6
    }
    function test_calendar_and_wallpaper() {
        for(let single of [false,true]) for(let w of [320,640,1024,1280,1920]) {
            let s=createTemporaryObject(factory,test,{width:w,height:720,singlePill:single}), c=open(s,"calendar"); wait(40)
            verify(contained(s.centerPill,s,16),"calendar surface width "+w)
            let prev=findChild(c,"calendarPrevious"), next=findChild(c,"calendarNext"), grid=findChild(c,"calendarGrid")
            verify(contained(prev,s,16)); verify(contained(next,s,16)); verify(contained(grid,s,16),"calendar grid width "+w)
            let month=c.viewMonth; mouseClick(next,12,12); compare(c.viewMonth,(month+1)%12)
            s.closePanel(); tryVerify(()=>s.centerPill.activeItem===null)
            let p=open(s,"wallpaper"); tryVerify(()=>p.initialFocusItem.activeFocus); wait(40)
            verify(contained(s.centerPill,s,16),"wallpaper surface width "+w)
            verify(contained(findChild(p,"wallpaperSearch"),s,16)); compare(p.visibleCards,Math.min(4,Math.floor((w-48)/256)))
            keyClick(Qt.Key_End); wait(50); compare(p.selectedIndex,7)
            let list=findChild(p,"wallpaperGallery"), card=list.itemAtIndex(7); verify(card!==null)
            verify(contained(card,list,0),"selected card outside gallery at "+w)
            s.closePanel(); tryVerify(()=>s.centerPill.activeItem===null); s.destroy()
        }
    }
    function test_resize_selection_and_keyboard() {
        let s=createTemporaryObject(factory,test,{width:1280,height:720}), p=open(s,"wallpaper"); tryVerify(()=>p.initialFocusItem.activeFocus); wait(100)
        keyClick(Qt.Key_End); wait(50); compare(p.selectedIndex,7)
        s.width=320; wait(100); compare(p.visibleCards,1); compare(p.selectedIndex,7)
        let list=findChild(p,"wallpaperGallery"), card=list.itemAtIndex(7); verify(card!==null); verify(contained(card,list,0))
        keyClick(Qt.Key_Home); wait(50); compare(p.selectedIndex,0); keyClick(Qt.Key_C); keyClick(Qt.Key_H); keyClick(Qt.Key_R); compare(p.query,"chr"); compare(p.results.length,1)
        keyClick(Qt.Key_Escape); verify(!s.controller.isOpen)
    }
    function test_compact_focus_and_action_scroll() {
        for(let name of ["launcher","clipboard","powerMenu","screenshot"]) {
            let s=createTemporaryObject(factory,test,{width:320,height:720}), panel=open(s,name)
            tryVerify(()=>panel.initialFocusItem.activeFocus); wait(70); verify(contained(s.centerPill,s,16))
            if(name==="launcher" || name==="clipboard") {
                let input=panel.initialFocusItem; verify(contained(input,s,16)); keyClick(Qt.Key_S); keyClick(Qt.Key_Space); compare(input.text,"s ")
            } else {
                let menu=panel.initialFocusItem, last=name==="powerMenu" ? 4 : 7
                for(let i=0;i<last;i++) keyClick(Qt.Key_Right)
                compare(menu.currentIndex,last); wait(80)
                let cell=menu.itemAtIndex(last); verify(cell!==null); tryVerify(()=>contained(cell,menu,0),1000,"last action must scroll fully into view")
            }
            keyClick(Qt.Key_Escape); verify(!s.controller.isOpen); tryVerify(()=>s.centerPill.activeItem===null); s.destroy()
        }
    }
    function test_action_resize_after_selection() {
        let s=createTemporaryObject(factory,test,{width:1280,height:720}), p=open(s,"screenshot"); tryVerify(()=>p.initialFocusItem.activeFocus); wait(80)
        let menu=p.initialFocusItem; for(let i=0;i<7;i++) keyClick(Qt.Key_Right); compare(menu.currentIndex,7)
        s.width=320; wait(100); let cell=menu.itemAtIndex(7); verify(cell!==null); verify(contained(cell,menu,0),"selection must remain visible after resize")
    }
    function test_action_mouse_scroll() {
        let s=createTemporaryObject(factory,test,{width:320,height:720}), p=open(s,"screenshot"); wait(100)
        let menu=p.initialFocusItem; compare(menu.contentX,0)
        mousePress(menu,240,24,Qt.LeftButton); mouseMove(menu,180,24,50); mouseMove(menu,100,24,50); mouseRelease(menu,100,24,Qt.LeftButton); wait(100)
        verify(menu.contentX>0,"mouse drag must expose later actions")
    }
    function test_notification_controls() {
        let s=createTemporaryObject(factory,test,{width:320,height:720}), panel=open(s,"notificationsCenter"); wait(100)
        let mute=findChild(panel,"muteButton"), clear=findChild(panel,"clearButton")
        verify(contained(mute,s,16),"mute must remain accessible"); verify(contained(clear,s,16),"clear must remain accessible")
        let old=s.notificationHistory.dnd; mouseClick(mute,mute.width/2,mute.height/2); compare(s.notificationHistory.dnd,!old)
    }
    function test_collision_and_transient_priority() {
        for(let single of [false,true]) {
            let s=createTemporaryObject(factory,test,{width:320,height:720,singlePill:single}), t=s.transientState
            t.showOsd("Volume","70%",0.7,false,true,"♫",1000); wait(20); verify(s.centerPill.hasActiveOsd)
            t.showNotification("Demo","Critical","Synthetic body",true); wait(20); verify(t.notificationActive && !s.centerPill.hasActiveOsd)
            let p=open(s,"wallpaper"); wait(40); compare(t.notificationOpacity,0)
            if(!single) { verify(!s.leftPill.visible); verify(!s.rightPill.visible) }
            s.closePanel(); tryVerify(()=>s.centerPill.activeItem===null); tryVerify(()=>t.notificationOpacity>0.9)
            t.clear(); wait(40); if(!single) {verify(s.leftPill.visible); verify(s.rightPill.visible)}
            s.destroy()
        }
    }
    function test_animated_resize_and_pending_switch() {
        let s=createTemporaryObject(factory,test,{width:1280,height:720}); s.animationsEnabled=true; let p=open(s,"wallpaper"); wait(600)
        tryVerify(()=>p.initialFocusItem.activeFocus); keyClick(Qt.Key_End); wait(70); s.width=320; wait(500)
        verify(contained(s.centerPill,s,16)); compare(p.visibleCards,1); compare(p.selectedIndex,7)
        let list=findChild(p,"wallpaperGallery"), card=list.itemAtIndex(7); verify(card!==null); verify(contained(card,list,0))
        s.requestNamedPanel("calendar"); s.animationsEnabled=false; tryVerify(()=>s.controller.currentPanel==="calendar"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem!==p)
        verify(contained(s.centerPill,s,16)); s.singlePill=true; verify(!s.controller.isOpen)
    }
    function test_wallpaper_click() {
        let s=createTemporaryObject(factory,test,{width:320,height:720}), p=open(s,"wallpaper"); wait(100)
        let card=findChild(p,"wallpaperCard-0"); verify(card!==null && contained(card,s,16)); mouseClick(card,120,80)
        compare(s.lastWallpaperIntent.id,"wall-1"); verify(!s.controller.isOpen)
    }
    function test_negative_control() {
        let s=createTemporaryObject(factory,test,{width:320,height:720}), p=open(s,"calendar"); wait(40)
        verify(contained(s.centerPill,s,16)); s.centerPill.x=-20; verify(!contained(s.centerPill,s,16),"overflow must fail the predicate")
    }
    function test_panel_width_inventory() {
        for(let w of [320,640,1024,1280,1920]) for(let name of ["dashboard","music","controlCenter","notificationsCenter","launcher","clipboard","powerMenu","screenshot","systemUsage","systemTray_0"]) {
            let s=createTemporaryObject(factory,test,{width:w,height:720}); s.requestNamedPanel(name)
            let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); wait(20)
            let pos=pill.mapToItem(s,0,0)
            console.log("COMPACT_PANEL",w,name,"x",pos.x,"width",pill.width,"inside",contained(pill,s,16))
            s.destroy()
        }
    }
}
