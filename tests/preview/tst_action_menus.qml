import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
TestCase {
    id:test; name:"InertActionMenus"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false; focus:true } }
    function open(s,name) { mouseMove(s,5,700); s.requestNamedPanel(name); tryVerify(()=>s.centerPill.activeItem!==null && s.centerPill.activeItem.objectName===(name==="screenshot"?"screenCapture":"powerMenu")); let p=s.centerPill.activeItem; tryVerify(()=>p.initialFocusItem.activeFocus); return p }
    function test_power_keyboard_confirm_and_cancel() {
        let s=createTemporaryObject(factory,test), p=open(s,"powerMenu"), menu=p.initialFocusItem
        compare(p.actions.length,5); compare(s.centerPill.width,320); compare(s.centerPill.height,48); compare(s.centerPill.radius,12); compare(menu.currentIndex,0)
        keyClick(Qt.Key_Left); compare(menu.currentIndex,0); keyClick(Qt.Key_Right); keyClick(Qt.Key_Return); compare(p.pendingActionIndex,1)
        let confirm=findChild(p,"powerConfirmMenu"); verify(confirm.activeFocus); compare(confirm.currentIndex,0); keyClick(Qt.Key_Space); compare(p.pendingActionIndex,-1); verify(menu.activeFocus)
        keyClick(Qt.Key_Right); keyClick(Qt.Key_Right); compare(menu.currentIndex,3); keyClick(Qt.Key_Return); compare(p.pendingActionIndex,3); keyClick(Qt.Key_Right); keyClick(Qt.Key_Return)
        compare(s.lastActionIntent.action,"reboot"); verify(!s.controller.isOpen)
        p=open(s,"powerMenu"); compare(p.pendingActionIndex,-1); compare(p.initialFocusItem.currentIndex,0); keyClick(Qt.Key_Return); compare(s.lastActionIntent.action,"lock"); verify(!s.controller.isOpen)
    }
    function test_screenshot_dynamic_and_inert() {
        let s=createTemporaryObject(factory,test); s.singlePill=true; let p=open(s,"screenshot"), m=p.initialFocusItem
        compare(p.actions.length,8); compare(s.centerPill.width,512); compare(s.centerPill.height,48); compare(s.centerPill.radius,12)
        for(let i=0;i<7;i++) keyClick(Qt.Key_Right); compare(m.currentIndex,7)
        s.syntheticState.recordingRunning=true; compare(p.actions.length,7); verify(m.currentIndex>=0 && m.currentIndex<7); compare(s.centerPill.width,448)
        for(let i=0;i<7;i++) keyClick(Qt.Key_Right); compare(m.currentIndex,6); keyClick(Qt.Key_Return); compare(s.lastActionIntent.action,"stop_record"); verify(!s.syntheticState.recordingRunning); verify(!s.controller.isOpen)
        p=open(s,"screenshot"); compare(p.initialFocusItem.currentIndex,0); keyClick(Qt.Key_Space); compare(s.lastActionIntent.action,"full"); verify(!s.controller.isOpen)
        p=open(s,"screenshot"); for(let i=0;i<5;i++) keyClick(Qt.Key_Right); keyClick(Qt.Key_Return); compare(s.lastActionIntent.action,"ocr"); verify(!s.controller.isOpen)
        p=open(s,"screenshot"); for(let i=0;i<6;i++) keyClick(Qt.Key_Right); keyClick(Qt.Key_Return); compare(s.lastActionIntent.action,"record_area"); verify(s.syntheticState.recordingRunning); verify(!s.controller.isOpen)
    }
    function test_hover_click_and_switch() {
        let s=createTemporaryObject(factory,test), p=open(s,"powerMenu"); wait(60)
        let cell=findChild(p,"action-logout"); verify(cell!==null); mouseMove(cell,30,24); tryCompare(p.initialFocusItem,"currentIndex",2); wait(330)
        let tip=findChild(cell,"actionTooltip-logout"); verify(tip!==null); verify(tip.visible)
        mouseClick(cell,30,24); compare(p.pendingActionIndex,2)
        s.requestNamedPanel("screenshot"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="screenCapture"); verify(s.controller.isOpen)
        s.requestNamedPanel("calendar"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.implicitWidth===320); compare(s.centerPill.width,352); compare(s.centerPill.radius,32)
    }
    function test_window_shortcuts() {
        let comp=Qt.createComponent("../../experiments/visual/preview/main.qml"); compare(comp.status,Component.Ready); let w=comp.createObject(test); w.requestActivate(); wait(100)
        let s=findChild(w,"previewScene"); s.animationsEnabled=false; s.forceActiveFocus(); keyClick(Qt.Key_F4); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="powerMenu"); tryVerify(()=>s.centerPill.activeItem.initialFocusItem.activeFocus)
        keyClick(Qt.Key_Escape); verify(w.visible); verify(!s.controller.isOpen); keyClick(Qt.Key_F5); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="screenCapture"); tryVerify(()=>s.centerPill.activeItem.initialFocusItem.activeFocus)
        keyClick(Qt.Key_F3); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="clipboardPanel"); tryVerify(()=>s.centerPill.activeItem.initialFocusItem.activeFocus)
        keyClick(Qt.Key_F4); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="powerMenu"); tryVerify(()=>s.centerPill.activeItem.initialFocusItem.activeFocus)
        keyClick(Qt.Key_Escape); verify(w.visible); verify(!s.controller.isOpen); w.destroy()
    }
    function test_remaining_confirmations_and_motion() {
        let s=createTemporaryObject(factory,test), p=open(s,"powerMenu")
        for(let index=1;index<5;index++) { p.initialFocusItem.currentIndex=index; keyClick(Qt.Key_Return); compare(p.pendingActionIndex,index); let confirm=findChild(p,"powerConfirmMenu"); verify(confirm.activeFocus); keyClick(Qt.Key_Space); compare(p.pendingActionIndex,-1) }
        s.animationsEnabled=true; p.initialFocusItem.currentIndex=4; keyClick(Qt.Key_Return); compare(p.pendingActionIndex,4); wait(80); s.animationsEnabled=false; compare(p.pendingActionIndex,4); keyClick(Qt.Key_Escape); verify(!s.controller.isOpen)
        s.requestNamedPanel("screenshot"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="screenCapture"); let cap=s.centerPill.activeItem
        s.animationsEnabled=true; s.syntheticState.recordingRunning=true; wait(450); compare(s.centerPill.width,448); s.animationsEnabled=false
        s.requestNamedPanel("clipboard"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="clipboardPanel"); compare(s.centerPill.width,672); compare(s.centerPill.radius,32)
    }
    function test_record_and_shutdown_icons_differ() {
        let s=createTemporaryObject(factory,test), p=open(s,"powerMenu"); p.initialFocusItem.currentIndex=4; wait(80)
        let power=findChild(findChild(p,"action-shutdown"),"actionIcon"); verify(power!==null); let powerPos=power.mapToItem(s,0,0); let powerImg=grabImage(s); let color=String(power.ink)
        s.requestNamedPanel("screenshot"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="screenCapture"); let c=s.centerPill.activeItem; c.initialFocusItem.currentIndex=7; wait(80)
        let record=findChild(findChild(c,"action-record_full"),"actionIcon"); verify(record!==null); compare(String(record.ink),color); let recPos=record.mapToItem(s,0,0); let recImg=grabImage(s), changed=0, visible=0
        for(let y=0;y<16;y++) for(let x=0;x<16;x++) {let a=powerImg.pixel(Math.floor(powerPos.x)+x,Math.floor(powerPos.y)+y), b=recImg.pixel(Math.floor(recPos.x)+x,Math.floor(recPos.y)+y); if(a.r<0.4 || b.r<0.4) visible++; if(Math.abs(a.r-b.r)>0.15 || Math.abs(a.b-b.b)>0.15) changed++}
        verify(visible>10); verify(changed>5,"record icon must differ from shutdown")
        c.initialFocusItem.currentIndex=0; wait(40); verify(String(record.ink)!==color); compare(c.actions.length,8)
    }
    function test_positive_render() {
        let s=createTemporaryObject(factory,test), p=open(s,"screenshot"); wait(120); let img=grabImage(s), positive=0
        for(let y=10;y<65;y++) for(let x=380;x<900;x+=2) {let px=img.pixel(x,y); if(px.b>0.5 && px.r>0.4) positive++} verify(positive>40,"highlight must render")
    }
}
