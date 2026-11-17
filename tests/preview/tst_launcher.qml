import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
TestCase {
    id:test; name:"SyntheticLauncher"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false; focus:true } }
    function open(s) { s.requestNamedPanel("launcher"); tryVerify(()=>s.centerPill.activeItem!==null); let l=s.centerPill.activeItem; tryVerify(()=>l.initialFocusItem.activeFocus); return l }
    function test_keyboard_search_and_actions() {
        let s=createTemporaryObject(factory,test), l=open(s)
        compare(l.implicitWidth,640); compare(l.implicitHeight,408); compare(s.centerPill.width,672); compare(s.centerPill.height,440); compare(l.results.length,9)
        keyClick(Qt.Key_S); keyClick(Qt.Key_T); keyClick(Qt.Key_U); keyClick(Qt.Key_D); keyClick(Qt.Key_I); keyClick(Qt.Key_O); keyClick(Qt.Key_Space); keyClick(Qt.Key_T)
        compare(l.query,"studio t"); compare(s.controller.currentPanel,"launcher"); compare(l.results.length,1)
        l.initialFocusItem.clear(); compare(l.results.length,9)
        keyClick(Qt.Key_Right); compare(l.expandedIndex,0); compare(l.actionIndex,0); verify(l.implicitHeight>408)
        keyClick(Qt.Key_Down); compare(l.actionIndex,1); keyClick(Qt.Key_Left); compare(l.expandedIndex,-1)
        keyClick(Qt.Key_Down); compare(l.selectedIndex,1); keyClick(Qt.Key_Up); compare(l.selectedIndex,0)
        keyClick(Qt.Key_Right); keyClick(Qt.Key_Return); verify(s.lastLauncherIntent!==null); compare(s.lastLauncherIntent.action,"New window"); verify(!s.controller.isOpen)
    }
    function test_modes_single_and_cleanup() {
        let s=createTemporaryObject(factory,test); s.singlePill=true; let l=open(s)
        l.query="> settings"; compare(l.results[0].type,"command")
        l.query="> unknown"; compare(l.results[0].type,"run")
        l.query="g sample"; compare(l.results[0].type,"search")
        l.query="w"; verify(l.results.length>0); verify(l.results[0].type==="app")
        l.query="12 + 8"; compare(l.results[0].type,"calculator")
        l.query="no matches anywhere"; compare(l.results.length,0); verify(findChild(l,"launcherEmpty").visible); keyClick(Qt.Key_Down); keyClick(Qt.Key_Up); keyClick(Qt.Key_Return); verify(s.lastLauncherIntent===null)
        keyClick(Qt.Key_Escape); verify(!s.controller.isOpen); tryVerify(()=>s.centerPill.activeItem===null)
        l=open(s); compare(l.query,""); compare(l.selectedIndex,0)
        s.requestNamedPanel("calendar"); tryVerify(()=>s.controller.currentPanel==="calendar"); verify(s.centerPill.activeItem!==l)
    }
    function test_window_shortcuts() {
        let component=Qt.createComponent("../../experiments/visual/preview/main.qml"); compare(component.status,Component.Ready)
        let window=component.createObject(test); verify(window!==null); window.requestActivate(); wait(100)
        let s=findChild(window,"previewScene"); verify(s!==null); s.animationsEnabled=false; s.forceActiveFocus()
        keyClick(Qt.Key_F2); tryVerify(()=>s.centerPill.activeItem!==null); let l=s.centerPill.activeItem; tryVerify(()=>l.initialFocusItem.activeFocus)
        keyClick(Qt.Key_S); keyClick(Qt.Key_Space); keyClick(Qt.Key_I); compare(l.query,"s i"); compare(s.controller.currentPanel,"launcher"); verify(!s.singlePill)
        keyClick(Qt.Key_F2); verify(window.visible); verify(!s.controller.isOpen)
        keyClick(Qt.Key_F2); tryVerify(()=>s.centerPill.activeItem!==null); l=s.centerPill.activeItem; tryVerify(()=>l.initialFocusItem.activeFocus); compare(l.query,"")
        keyClick(Qt.Key_Escape); verify(window.visible); verify(!s.controller.isOpen)
        window.destroy()
    }
    function test_mouse_and_switching() {
        let s=createTemporaryObject(factory,test), l=open(s); wait(80)
        let row=findChild(l,"launcherResult-0"); verify(row!==null); mouseClick(row,80,20,Qt.RightButton); compare(l.expandedIndex,0)
        mouseClick(row,80,20,Qt.RightButton); compare(l.expandedIndex,-1)
        let chevron=findChild(row,"launcherChevron-0"); verify(chevron!==null); mouseClick(chevron,chevron.width/2,chevron.height/2); compare(l.expandedIndex,0)
        s.requestNamedPanel("notificationsCenter"); tryVerify(()=>s.controller.currentPanel==="notificationsCenter"); verify(s.centerPill.activeItem!==l)
        s.requestNamedPanel("launcher"); tryVerify(()=>s.controller.currentPanel==="launcher"); l=s.centerPill.activeItem; tryVerify(()=>l.initialFocusItem.activeFocus)
        s.singlePill=true; verify(!s.controller.isOpen)
    }
    function test_render_and_scroll() {
        let s=createTemporaryObject(factory,test), l=open(s); for(let i=0;i<8;i++) keyClick(Qt.Key_Down)
        compare(l.selectedIndex,8); wait(120); let list=findChild(l,"launcherList"); verify(list.contentY>0)
        let img=grabImage(s), positive=0; for(let y=30;y<440;y+=4) for(let x=300;x<980;x+=4) {let p=img.pixel(x,y); if(p.r>0.4||p.b>0.45) positive++}
        verify(positive>20,"launcher must render visible controls")
    }
}
