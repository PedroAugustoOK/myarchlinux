import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
TestCase {
    id:test; name:"SyntheticClipboard"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false; focus:true } }
    function open(s) { s.requestNamedPanel("clipboard"); tryVerify(()=>s.centerPill.activeItem!==null); let c=s.centerPill.activeItem; tryVerify(()=>c.initialFocusItem.activeFocus); return c }
    function test_data_geometry_search_delete() {
        let s=createTemporaryObject(factory,test), c=open(s); wait(80)
        compare(c.implicitWidth,640); compare(c.implicitHeight,408); compare(s.centerPill.width,672); compare(s.centerPill.height,440); compare(s.centerPill.radius,32)
        let text=findChild(c,"clipboardItem-a1"), image=findChild(c,"clipboardItem-img1"); verify(text!==null); verify(image!==null); compare(text.height,44); compare(image.height,108); compare(findChild(image,"clipboardImagePreview").height,88)
        compare(c.filtered.length,9); c.query="SAMPLE"; compare(c.filtered.length,2); compare(c.filtered[0].itemId,"a1"); compare(c.filtered[1].itemId,"a6"); compare(c.implicitHeight,148)
        c.selectedIndex=1; keyClick(Qt.Key_Delete); compare(s.clipboardHistory.history.length,8); compare(c.filtered.length,1); compare(c.filtered[0].itemId,"a1")
        c.query="not present"; compare(c.filtered.length,0); compare(c.implicitHeight,408); verify(findChild(c,"clipboardEmpty").visible)
        keyClick(Qt.Key_Down); compare(c.selectedIndex,-1); keyClick(Qt.Key_Escape); verify(!s.controller.isOpen)
    }
    function test_keyboard_copy_and_mode_switch() {
        let s=createTemporaryObject(factory,test); s.singlePill=true; let c=open(s)
        keyClick(Qt.Key_Down); compare(c.selectedIndex,1); wait(30); compare(findChild(c,"clipboardList").highlightItem.height,108); keyClick(Qt.Key_Return); compare(s.lastClipboardIntent.itemId,"img1"); compare(s.lastClipboardIntent.type,"image"); verify(!s.controller.isOpen)
        c=open(s); keyClick(Qt.Key_Up); compare(c.selectedIndex,-1); verify(c.initialFocusItem.activeFocus); keyClick(Qt.Key_Down); compare(c.selectedIndex,0)
        s.requestNamedPanel("launcher"); tryVerify(()=>s.controller.currentPanel==="launcher" && s.centerPill.activeItem && s.centerPill.activeItem.objectName==="launcher"); tryVerify(()=>s.centerPill.activeItem.initialFocusItem.activeFocus); wait(120)
        s.requestNamedPanel("clipboard"); tryVerify(()=>s.controller.currentPanel==="clipboard" && s.centerPill.activeItem && s.centerPill.activeItem.objectName==="clipboardPanel"); tryVerify(()=>s.centerPill.activeItem.initialFocusItem.activeFocus)
    }
    function test_mouse_clear_and_animation() {
        let s=createTemporaryObject(factory,test), c=open(s); wait(80)
        let del=findChild(c,"clipboardDelete-a1"); verify(del!==null); mouseClick(del,del.width/2,del.height/2); compare(s.clipboardHistory.history.length,8); verify(s.lastClipboardIntent===null)
        s.animationsEnabled=true; c.query="sample"; compare(c.filtered.length,1); c.requestClear(); verify(c.isClearingAll); wait(70)
        let list=findChild(c,"clipboardList"); verify(list.x>0 && list.opacity<1)
        s.clipboardHistory.history=s.clipboardHistory.history.concat([{itemId:"new",text:"New fictional entry",isImage:false}]); wait(160)
        compare(s.clipboardHistory.history.length,1); compare(s.clipboardHistory.history[0].itemId,"new"); c.query=""; compare(c.filtered.length,1)
        s.animationsEnabled=false; c.requestClear(); compare(s.clipboardHistory.history.length,0)
    }
    function test_click_copy_and_interrupted_removal() {
        let s=createTemporaryObject(factory,test), c=open(s); wait(80)
        let row=findChild(c,"clipboardItem-a1"); mouseMove(row,40,20); mouseClick(row,40,20); compare(s.lastClipboardIntent.itemId,"a1"); compare(s.lastClipboardIntent.type,"text")
        c=open(s); wait(80); let image=findChild(c,"clipboardItem-img1"); mouseClick(image,40,40); compare(s.lastClipboardIntent.itemId,"img1"); compare(s.lastClipboardIntent.type,"image")
        c=open(s); s.animationsEnabled=true; c.requestDelete("a2"); verify(c.deletingId==="a2"); wait(40); s.animationsEnabled=false; verify(c.deletingId===""); verify(!s.clipboardHistory.history.some(n=>n.itemId==="a2"))
        c.requestClear(); compare(s.clipboardHistory.history.length,0); s.clipboardHistory.history=[{itemId:"late",text:"Synthetic",isImage:false}]; compare(s.clipboardHistory.history.length,1)
    }
    function test_text_delete_and_close_during_clear() {
        let s=createTemporaryObject(factory,test), c=open(s)
        c.query="ab"; c.initialFocusItem.cursorPosition=0; c.selectedIndex=-1; keyClick(Qt.Key_Delete); compare(c.query,"b")
        c.query=""; s.animationsEnabled=true; c.requestClear(); verify(c.isClearingAll); s.closePanel(); wait(400)
        compare(s.clipboardHistory.history.length,0); verify(!s.controller.isOpen)
    }
    function test_window_shortcuts_render() {
        let component=Qt.createComponent("../../experiments/visual/preview/main.qml"); compare(component.status,Component.Ready)
        let w=component.createObject(test); verify(w!==null); w.requestActivate(); wait(100); let s=findChild(w,"previewScene"); s.animationsEnabled=false; s.forceActiveFocus()
        keyClick(Qt.Key_F3); tryVerify(()=>s.centerPill.activeItem!==null); let c=s.centerPill.activeItem; tryVerify(()=>c.initialFocusItem.activeFocus)
        keyClick(Qt.Key_S); keyClick(Qt.Key_Space); keyClick(Qt.Key_A); compare(c.query,"s a"); compare(s.controller.currentPanel,"clipboard")
        keyClick(Qt.Key_Escape); verify(w.visible); verify(!s.controller.isOpen)
        keyClick(Qt.Key_F2); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="launcher"); keyClick(Qt.Key_F3); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="clipboardPanel"); keyClick(Qt.Key_Escape); verify(!s.controller.isOpen)
        keyClick(Qt.Key_F3); tryVerify(()=>s.centerPill.activeItem!==null); c=s.centerPill.activeItem; tryVerify(()=>c.initialFocusItem.activeFocus); compare(c.query,"")
        wait(80); let img=grabImage(s), positive=0; for(let y=30;y<440;y+=4) for(let x=300;x<980;x+=4){let p=img.pixel(x,y); if(p.r>0.4 || p.b>0.45) positive++} verify(positive>20)
        w.destroy()
    }
}
