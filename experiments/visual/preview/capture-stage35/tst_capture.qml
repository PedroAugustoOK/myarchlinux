import QtQuick
import QtQuick.Window
import QtTest
import ".." as P
TestCase {
    id:test; name:"Stage35Capture"; width:320; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:320; height:720; animationsEnabled:false; focus:true } }
    function open(name) {let s=createTemporaryObject(factory,test); mouseMove(s,1,700); s.requestNamedPanel(name); tryVerify(()=>s.centerPill.activeItem!==null); wait(100); return s}
    function save(s,name) {let img=grabImage(s); compare(img.width,320); compare(img.height,720); img.save("experiments/visual/preview/references/stage35-"+name+".png")}
    function test_tray_deep() {
        let s=open("systemTray_0"), p=s.centerPill.activeItem; mouseClick(findChild(p,"trayItem-output"),40,16); wait(80); mouseClick(findChild(p,"trayItem-advanced"),40,16); wait(80); compare(p.menuStack.length,3); save(s,"tray-deep-320")
    }
    function test_history_expanded() {
        let s=open("notificationsCenter"), p=s.centerPill.activeItem, g=findChild(p,"historyGroup-example mail"); mouseClick(g,30,30); verify(p.expandedGroups["example mail"]); wait(100); save(s,"history-expanded-320")
    }
    function test_gpu_popup() {
        let s=open("systemUsage"), selector=findChild(s,"gpuSelector"); mouseClick(selector,selector.width/2,selector.height/2); tryVerify(()=>selector.popup.visible); wait(100)
        let img=grabImage(test.Window.window.contentItem); compare(img.width,320); compare(img.height,720); img.save("experiments/visual/preview/references/stage35-gpu-popup-320.png"); selector.popup.close()
    }
}
