import QtQuick
import QtQuick.Window
import QtTest
import "../../experiments/visual/preview" as Preview
import "../../experiments/visual/preview/imports/qs/Modules/Bar/Components" as Fixtures

TestCase {
    id: test
    name: "IdleIconFidelity42"
    width: 1280; height: 720; visible: true; when: windowShown
    Rectangle {
        id: surface; width: 42; height: 36; color: "#030107"
        Fixtures.SyntheticMedia { id: sample; width: 42; height: 36; animationsEnabled: false }
    }
    Component { id: factory; Preview.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    function bright(image,x,y) {
        let d=sample.Window.window.devicePixelRatio, c=image.pixel(Math.floor(x*d),Math.floor(y*d))
        return c.r>0.5 && c.g>0.5 && c.b>0.5
    }
    function test_pixels_and_negative_controls() {
        let icon=findChild(sample,"syntheticIdleIcon")
        verify(icon); compare(icon.width,16); compare(icon.height,16)
        compare(icon.mapToItem(sample,0,0).x,2); compare(icon.mapToItem(sample,0,0).y,10)
        tryVerify(()=>icon.available)
        sample.showMedia=false; wait(50)
        let image=grabImage(surface)
        verify(bright(image,4,13) && bright(image,7,12),"tune track and handle must render")
        verify(!bright(image,19,10),"outside the icon must remain dark")
        sample.showMedia=true; wait(50); image=grabImage(surface)
        verify(bright(image,7,17) && bright(image,15,16),"music note stems must render")
        verify(!bright(image,4,13),"media and tune drawings must differ")
        icon.visible=false; image=grabImage(surface)
        verify(!bright(image,7,17),"invisible icon must not render")
        icon.visible=true; sample.showMedia=false
    }
    function test_right_modes_and_clicks() {
        for (let width of [320,1280]) for (let mode of ["auto","music","control_center"]) for (let media of [0,1,2]) for (let tray of [false,true]) {
            let scene=createTemporaryObject(factory,test,{width:width,rightMode:mode,mediaMode:media,trayVisible:tray})
            let right=scene.rightPill, expected=mode==="music" || (mode==="auto" && media!==0)
            compare(right.showMedia,expected); compare(right.isMusicActive,expected && media===2)
            tryCompare(right,"trayAvailable",tray)
            compare(right.targetIdleW,(expected && media===2 ? 58 : 36)+(tray ? 34 : 0))
            compare(right.width,right.targetIdleW); compare(right.height,36)
            let child=findChild(right,"syntheticMedia"), icon=findChild(child,"syntheticIdleIcon"), mouse=findChild(child,"syntheticMediaMouse")
            verify(child && icon && mouse && icon.visible && mouse.enabled)
            compare(icon.media,expected); compare(icon.width,16)
            let bars=findChild(child,"visualizer"); compare(bars.visible,expected && media===2)
            mouseClick(mouse,10,18,Qt.LeftButton)
            compare(scene.controller.effectivePanel,expected ? "music" : "controlCenter")
            scene.closePanel(); tryVerify(()=>right.activeItem===null)
            verify(icon.visible && mouse.enabled)
            if (expected && media===2) {
                mouseClick(mouse,35,18,Qt.LeftButton)
                compare(scene.controller.effectivePanel,"music")
                scene.closePanel(); tryVerify(()=>right.activeItem===null)
            }
            if (tray) {
                let dot=findChild(right,"syntheticTrayIcon-0"); verify(dot && dot.visible)
                mouseClick(dot,dot.width/2,dot.height/2,Qt.LeftButton)
                compare(scene.controller.effectivePanel,"systemTray_0")
                scene.closePanel(); tryVerify(()=>right.activeItem===null)
            }
            scene.destroy()
        }
    }
    function test_media_changes_on_existing_scene() {
        let scene=createTemporaryObject(factory,test,{width:1280,rightMode:"auto",mediaMode:0})
        let right=scene.rightPill, child=findChild(right,"syntheticMedia"), icon=findChild(child,"syntheticIdleIcon"), bars=findChild(child,"visualizer")
        verify(!icon.media && !bars.visible); compare(right.width,36)
        scene.mediaMode=1; verify(icon.media && !bars.visible); compare(right.width,36)
        scene.mediaMode=2; verify(icon.media && bars.visible); compare(right.width,58)
        scene.mediaMode=0; verify(!icon.media && !bars.visible); compare(right.width,36)
        scene.destroy()
    }
    function test_single_and_animation() {
        let scene=createTemporaryObject(factory,test,{width:1280,animationsEnabled:true,rightMode:"music",mediaMode:2})
        let right=scene.rightPill, child=findChild(right,"syntheticMedia"), mouse=findChild(child,"syntheticMediaMouse")
        mouseClick(mouse,10,18); tryCompare(right,"openProgress",1,2000)
        scene.closePanel(); tryCompare(right,"openProgress",0,2000); tryVerify(()=>right.activeItem===null)
        verify(findChild(child,"syntheticIdleIcon").visible)
        scene.singlePill=true; tryVerify(()=>!right.visible); wait(350)
        let bars=findChild(scene.centerPill,"singleVisualizer"); verify(bars && bars.visible)
        mouseClick(bars,7,8); compare(scene.controller.effectivePanel,"music")
        scene.closePanel(); scene.singlePill=false; tryVerify(()=>right.visible)
        scene.destroy()
    }
}
