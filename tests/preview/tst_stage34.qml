import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
TestCase {
    id:test; name:"Stage34Compact"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { animationsEnabled:false; focus:true } }
    function inside(item,scene) { let p=item.mapToItem(scene,0,0); return p.x>=15.5 && p.x+item.width<=scene.width-15.5 }
    function test_music_routes() {
        for(let mode of ["center","right","single"]) for(let w of [320,640,1024,1280,1920]) {
            let s=createTemporaryObject(factory,test,{width:w,height:w===1024 ? 768 : w===1920 ? 1080 : 720}); s.singlePill=mode==="single"; s.rightMode=mode==="right" ? "music" : "control_center"; s.mediaMode=2
            s.syntheticState.longTitle="A long fictional title for compact layout validation"
            s.requestNamedPanel("music"); let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); wait(50)
            compare(s.controller.activeIslandTarget,mode==="right" ? "right" : "center")
            verify(inside(pill,s),"music capsule "+mode+" "+w)
            for(let name of ["musicArtwork","musicProgress","music-play","music-next","music-shuffle","music-loop","musicVisualizer"]) {
                let item=findChild(pill.activeItem,name); verify(item!==null && inside(item,s),name+" "+mode+" "+w)
            }
            let play=findChild(pill.activeItem,"music-play"); mouseClick(play,play.width/2,play.height/2); compare(s.mediaMode,1)
            s.destroy()
        }
    }
    function test_music_states() {
        for(let playing of [0,1,2]) {
            let s=createTemporaryObject(factory,test,{width:320,height:720}); s.mediaMode=playing; s.rightMode="music"; s.requestNamedPanel("music")
            let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); wait(80)
            verify(inside(pill,s)); let play=findChild(pill.activeItem,"music-play"); compare(play.enabled,playing!==0)
            if(playing!==0) { let shuffle=findChild(pill.activeItem,"music-shuffle"); mouseClick(shuffle,shuffle.width/2,shuffle.height/2); verify(s.syntheticState.shuffle) }
            s.destroy()
        }
    }
    function test_dashboard_compact() {
        for(let single of [false,true]) for(let w of [320,640,1024,1280,1920]) {
            let s=createTemporaryObject(factory,test,{width:w,height:w===1024 ? 768 : w===1920 ? 1080 : 720,singlePill:single}); s.requestNamedPanel("dashboard")
            let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); let d=pill.activeItem; wait(80)
            verify(inside(pill,s),"dashboard capsule "+w); console.log("DASH_DIM",w,d.width,d.height,d.contentHeight)
            for(let name of ["profileCard","contributionsCard","updatesCard","quoteCard"]) {
                let card=findChild(d,name); verify(card!==null && inside(card,s),"dashboard card "+name+" "+w)
            }
            if(d.contentHeight>d.height) {
                mouseDrag(d,5,d.height-30,0,-350,Qt.LeftButton); wait(100); verify(d.contentY>0,"dashboard must scroll by mouse")
                d.contentY=d.contentHeight-d.height; wait(30); let card=findChild(d,"quoteCard"), pos=card.mapToItem(d,0,0); verify(pos.y+card.height<=d.height+1,"last card must be reachable")
            }
            s.destroy()
        }
    }
    function test_control_center_viewport() {
        for(let single of [false,true]) for(let w of [320,640,1024,1280,1920]) {
            let s=createTemporaryObject(factory,test,{width:w,height:w===1024 ? 768 : w===1920 ? 1080 : 720,singlePill:single}); s.requestNamedPanel("controlCenter")
            let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); let v=pill.activeItem; wait(120)
            verify(inside(pill,s),"control capsule"); if(w!==320) {s.destroy(); continue} verify(v.contentWidth>v.width)
            mouseDrag(v,200,Math.min(v.height-10,100),-170,0,Qt.LeftButton); wait(100); verify(v.contentX>0,"horizontal drag must expose controls")
            v.contentX=v.contentWidth-v.width; wait(40)
            let bt=findChild(v,"bluetoothTile"); verify(bt!==null && inside(bt,s),"right tile visible after scroll")
            mouseClick(bt,bt.width-20,bt.height/2,Qt.LeftButton); compare(v.activePageIndex,2)
            s.destroy()
        }
    }
    function test_usage_compact() {
        for(let single of [false,true]) for(let w of [320,640,1024,1280,1920]) {
            let s=createTemporaryObject(factory,test,{width:w,height:w===1024 ? 768 : w===1920 ? 1080 : 720,singlePill:single}); s.requestNamedPanel("systemUsage")
            tryVerify(()=>s.centerPill.activeItem!==null); let panel=s.centerPill.activeItem; wait(80)
            verify(inside(s.centerPill,s),"usage capsule "+w)
            console.log("USAGE_DIM",w,panel.width,panel.height,s.centerPill.height)
            for(let kind of ["storage","memory","cpu","gpu"]) {
                let card=findChild(panel,kind+"Card"); verify(card!==null && inside(card,s),"card "+kind+" "+w)
                let pos=card.mapToItem(s,0,0); verify(pos.y>=0 && pos.y+card.height<=s.height,"card vertical "+kind+" "+w)
            }
            if(w===320) {
                let selector=findChild(panel,"storageSelector"); verify(selector!==null && inside(selector,s)); mouseClick(selector,selector.width/2,selector.height/2); tryVerify(()=>selector.popup.visible); verify(inside(selector.popup.contentItem,s),"selector popup bounds")
                keyClick(Qt.Key_Down); keyClick(Qt.Key_Return); compare(panel.diskIndex,1)
            }
            s.destroy()
        }
    }
    function test_resize_and_switch() {
        for(let name of ["dashboard","music","systemUsage","controlCenter"]) {
            let s=createTemporaryObject(factory,test,{width:1280,height:720}); s.animationsEnabled=false; s.requestNamedPanel(name)
            let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); let item=pill.activeItem
            for(let w of [320,640,1280]) {s.width=w; wait(80); verify(inside(pill,s),name+" resize "+w); compare(pill.activeItem,item)}
            s.requestNamedPanel("calendar"); tryVerify(()=>s.controller.currentPanel==="calendar"); s.closePanel(); tryVerify(()=>s.centerPill.activeItem===null); s.destroy()
        }
    }
    function test_absent_gpu() {
        let s=createTemporaryObject(factory,test,{width:320,height:720}); s.usageState.hasGpu=false; s.requestNamedPanel("systemUsage")
        tryVerify(()=>s.centerPill.activeItem!==null); let panel=s.centerPill.activeItem; wait(80)
        verify(inside(s.centerPill,s)); verify(!findChild(panel,"gpuCard").visible)
        s.usageState.hasGpu=true; wait(80); verify(findChild(panel,"gpuCard").visible)
    }
    function test_notification_hover_and_dismiss() {
        let s=createTemporaryObject(factory,test,{width:320,height:720}); mouseMove(s,5,700); let t=s.transientState
        t.showNotification("Example","Short","Synthetic body",false,800); wait(80)
        let area=findChild(t,"notificationMouse"); mouseMove(area,area.width/2,area.height/2); wait(80); let held=t.remainingRatio
        wait(200); verify(t.notificationActive); fuzzyCompare(t.remainingRatio,held,0.04)
        mouseClick(area,area.width/2,area.height/2); verify(!t.notificationActive); s.destroy()
    }
    function test_resize_during_opening() {
        for(let name of ["dashboard","music","systemUsage","controlCenter"]) {
            let s=createTemporaryObject(factory,test,{width:1280,height:720}); s.animationsEnabled=true; s.requestNamedPanel(name)
            let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); wait(80); s.width=320
            for(let i=0;i<5;i++) {wait(100); verify(inside(pill,s),name+" opening bounds")}
            s.closePanel(); wait(60); s.requestNamedPanel("calendar"); tryVerify(()=>s.controller.currentPanel==="calendar",2000)
            s.animationsEnabled=false; s.destroy()
        }
    }
    function test_compact_transients() {
        for(let single of [false,true]) for(let w of [320,640,1024,1280,1920]) {
            let s=createTemporaryObject(factory,test,{width:w,height:w===1024 ? 768 : w===1920 ? 1080 : 720,singlePill:single}); let t=s.transientState
            for(let body of ["A short message.","A long synthetic message which must wrap into no more than two lines while preserving the timer and icon within the compact surface."]) {
                t.showNotification("Demo app","Synthetic title",body,true); wait(80)
                verify(inside(s.centerPill,s),"notification bounds "+w)
                if(w===320 && !single) { verify(!s.leftPill.visible); verify(!s.rightPill.visible) }
                let layer=findChild(t,"notificationLayer"), track=findChild(t,"notificationTimerTrack"), b=findChild(t,t.slotBActive ? "notificationSlotB" : "notificationSlotA")
                for(let name of ["notificationApp","notificationTitle","notificationMessage"]) {
                    let text=findChild(b,name); if(!text.visible) continue
                    let pos=text.mapToItem(layer,0,0), ty=track.mapToItem(layer,0,0).y
                    verify(pos.x>=-0.5 && pos.x+text.width<=layer.width+0.5 && pos.y+text.paintedHeight<=ty+0.5,name+" compact text")
                }
                t.clear()
            }
            t.showOsd("A deliberately long synthetic OSD title","An extended synthetic value",0.5,false,false,"♫",1000); wait(50)
            verify(inside(s.centerPill,s),"OSD bounds "+w); let title=findChild(t,"osdTitle"), val=findChild(t,"osdValue")
            let badge=findChild(t,"osdBadgeText"); verify(inside(title,s),"OSD title"); verify(inside(badge,s),"OSD badge")
            if (w === 320) {
                t.showOsd("A deliberately long synthetic title ".repeat(5),
                          "An extended synthetic value ".repeat(5), 0, true, false, "◉", 1000)
                tryVerify(() => title.truncated && badge.truncated)
                verify(inside(s.centerPill, s))
                const titleEdge = title.mapToItem(s.centerPill, title.width, 0).x
                const badgeStart = findChild(t, "osdBadge").mapToItem(s.centerPill, 0, 0).x
                verify(titleEdge <= badgeStart)
                verify(inside(badge, s))
            }
            t.clear(); t.showOsd("Volume","A long synthetic value",0.5,false,true,"♫",1000); wait(50)
            verify(inside(s.centerPill,s)); verify(inside(findChild(t,"osdValue"),s),"progress OSD value")
            t.clear(); s.destroy()
        }
    }
}
