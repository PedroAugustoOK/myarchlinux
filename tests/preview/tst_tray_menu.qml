import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
TestCase {
    id:test; name:"SyntheticTrayMenu"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false; focus:true } }
    function open(s,id) { mouseMove(s,5,700); s.requestNamedPanel(id); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="trayMenu"); return s.centerPill.activeItem }
    function test_identity_and_reordering() {
        let s=createTemporaryObject(factory,test); s.requestNamedPanel("systemTray_999"); verify(!s.controller.isOpen); s.requestNamedPanel("systemTray_01"); verify(!s.controller.isOpen)
        let p=open(s,"systemTray_0"); compare(p.app.id,"demo-audio"); let a=s.trayApplications; s.trayApplications=[a[1],a[0],a[2]]; compare(p.app.id,"demo-audio"); compare(findChild(p,"trayTitle").text,"Audio Workshop")
        s.trayApplications=[a[1],a[2]]; verify(!s.controller.isOpen); tryVerify(()=>s.centerPill.activeItem===null)
        p=open(s,"systemTray_0"); compare(p.app.id,"demo-sync")
    }
    function test_pending_identity_after_index_change() {
        let s=createTemporaryObject(factory,test); s.animationsEnabled=true; s.requestNamedPanel("calendar"); tryVerify(()=>s.controller.isOpen); wait(80)
        let a=s.trayApplications; s.requestNamedPanel("systemTray_1"); compare(s.pendingTrayApp.id,"demo-sync"); s.trayApplications=[a[1]]
        tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="trayMenu",2000); compare(s.centerPill.activeItem.app.id,"demo-sync"); compare(s.controller.currentPanel,"systemTray_1")
        s.requestNamedPanel("systemTray_1"); verify(s.controller.isOpen)
    }
    function test_mouse_nested_and_inert() {
        let s=createTemporaryObject(factory,test), p=open(s,"systemTray_0"); wait(100)
        let disabled=findChild(p,"trayItem-disabled"); verify(disabled!==null); mouseClick(disabled,40,16); verify(s.lastTrayIntent===null); compare(p.menuStack.length,1)
        let output=findChild(p,"trayItem-output"); verify(output!==null); mouseMove(output,40,16); compare(output.scale,1.01); mousePress(output,40,16,Qt.LeftButton); compare(output.scale,0.98); mouseRelease(output,40,16,Qt.LeftButton); compare(p.menuStack.length,2); compare(findChild(p,"trayTitle").text,"Output Device")
        let advanced=findChild(p,"trayItem-advanced"); verify(advanced!==null); mouseClick(advanced,40,16); compare(p.menuStack.length,3); compare(findChild(p,"trayTitle").text,"Advanced")
        wait(60); let back=findChild(p,"trayBack"); mouseClick(back,8,12); compare(p.menuStack.length,2); mouseClick(back,8,12); compare(p.menuStack.length,1); compare(p.contentOpacity,1); compare(p.contentSlideX,0); wait(60)
        let mute=findChild(p,"trayItem-mute"); verify(findChild(mute,"trayCheck").visible); mouseClick(mute,40,16); compare(s.lastTrayIntent.applicationId,"demo-audio"); compare(s.lastTrayIntent.itemId,"mute"); verify(!s.controller.isOpen)
        p=open(s,"systemTray_0"); verify(!findChild(findChild(p,"trayItem-mute"),"trayCheck").visible)
    }
    function test_switch_and_animated_navigation() {
        let s=createTemporaryObject(factory,test), p=open(s,"systemTray_0"); s.showSyntheticNotification(); s.cycleVolumeOsd(); compare(s.transientState.notificationOpacity,0); compare(s.transientState.osdOpacity,0); s.transientState.clear(); s.animationsEnabled=true
        let output=p.displayedItems.findIndex(n=>n.id==="output"); p.activate(output); compare(p.menuStack.length,2); verify(p.contentSlideX>0); verify(p.contentOpacity<1)
        let advanced=p.displayedItems.findIndex(n=>n.id==="advanced"); p.activate(advanced); compare(p.menuStack.length,3); p.back(); compare(p.menuStack.length,2); verify(p.contentSlideX<0)
        s.animationsEnabled=false; compare(p.contentSlideX,0); compare(p.contentOpacity,1)
        s.requestNamedPanel("systemTray_1"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.app.id==="demo-sync"); p=s.centerPill.activeItem; compare(p.menuStack.length,1); compare(findChild(p,"trayTitle").text,"Sync Laboratory")
        s.requestNamedPanel("calendar"); tryVerify(()=>s.controller.currentPanel==="calendar"); compare(s.controller.activeIslandTarget,"center")
    }
    function test_geometry_separators_scroll() {
        let s=createTemporaryObject(factory,test), many=[]
        many.push({isSeparator:true},{id:"first",text:"First",enabled:true},{isSeparator:true},{isSeparator:true},{id:"blank",text:"",enabled:true},{id:"hidden",text:"Hidden",visible:false})
        for(let i=0;i<22;i++) many.push({id:"item"+i,text:"A long synthetic option "+i+" with additional detail for elision and extra very long wording exceeding the available width",enabled:true})
        many.push({isSeparator:true}); s.trayApplications=[{id:"long",title:"Very long synthetic application menu title",children:many}]
        let p=open(s,"systemTray_0"); wait(100); compare(p.displayedItems.length,24); verify(!p.displayedItems[0].isSeparator); verify(!p.displayedItems[p.displayedItems.length-1].isSeparator)
        compare(p.implicitWidth,340); compare(p.implicitHeight,380); compare(s.centerPill.width,372); compare(s.centerPill.height,412); compare(s.centerPill.radius,32)
        let first=findChild(p,"trayItem-first"), sep=findChild(p,"trayItem-separator"); compare(first.height,32); compare(sep.height,1); verify(sep.y>first.y)
        let label=findChild(findChild(p,"trayItem-item0"),"trayLabel"); verify(label.truncated,"long label must elide within the menu")
        let scroll=findChild(p,"trayScroll"); verify(scroll.contentHeight>scroll.height); scroll.contentItem.contentY=scroll.contentHeight-scroll.height; verify(scroll.contentItem.contentY>0)
        p.changeStack([p.app,{id:"nested",text:"Nested",children:[{id:"child",text:"Child",enabled:true}]}]); compare(scroll.contentItem.contentY,0); p.back(); compare(scroll.contentItem.contentY,0)
        s.requestNamedPanel("systemTray_0"); tryVerify(()=>s.centerPill.activeItem===null)
        s.trayApplications=[{id:"empty",title:"Empty",children:[]}]; p=open(s,"systemTray_0"); compare(p.implicitWidth,220); compare(p.implicitHeight,120); compare(s.centerPill.width,252); compare(s.centerPill.height,152)
    }
    function test_single_f7_and_tray_click() {
        let s=createTemporaryObject(factory,test); s.trayVisible=true; wait(80); let icon=findChild(s,"syntheticTrayIcon-0"); verify(icon!==null); mouseClick(icon,6,6); tryVerify(()=>s.controller.currentPanel==="systemTray_0"); compare(s.controller.activeIslandTarget,"center")
        s.requestNamedPanel("systemTray_0"); s.singlePill=true; let p=open(s,"systemTray_1"); compare(p.app.id,"demo-sync"); compare(s.controller.activeIslandTarget,"center")
        let comp=Qt.createComponent("../../experiments/visual/preview/main.qml"); compare(comp.status,Component.Ready); let w=comp.createObject(test); w.requestActivate(); wait(100); let scene=findChild(w,"previewScene"); scene.animationsEnabled=false; scene.forceActiveFocus(); keyClick(Qt.Key_F7); tryVerify(()=>scene.centerPill.activeItem && scene.centerPill.activeItem.objectName==="trayMenu"); w.destroy()
    }
}
