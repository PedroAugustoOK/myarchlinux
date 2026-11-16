import QtQuick
import QtTest
import "../../experiments/visual/preview" as P

TestCase {
    name: "IntegratedIslandPreview"
    visible: true; width: 640; height: 220; when: windowShown
    Component { id: factory; P.PreviewScene { width: 640; height: 200 } }
    function test_layout_and_interactions() {
        let scene=createTemporaryObject(factory,this)
        verify(scene !== null && scene.visible)
        compare(scene.leftPill.width,36); compare(scene.leftPill.height,36)
        compare(scene.leftPill.radius,18)
        compare(scene.leftPill.x,Math.max(16,Math.round(scene.centerPill.x-10-scene.leftPill.width)))
        compare(scene.rightPill.x,Math.min(640-scene.rightPill.width-16,Math.round(scene.centerPill.x+scene.centerPill.width+10)))
        compare(scene.leftPill.parent.y,8)
        scene.animationsEnabled=false; mouseClick(scene.leftPill,18,18,Qt.LeftButton); wait(80)
        verify(scene.controller.isOpen)
        compare(scene.leftPill.width,192); compare(scene.leftPill.height,122)
        verify(scene.leftPill.activeItem !== null)
        mouseClick(scene.leftPill,18,18,Qt.LeftButton); verify(scene.controller.isOpen)
        scene.closePanel(); compare(scene.leftPill.width,36)
        verify(!scene.controller.isRemoving)
        scene.showWorkspaces=true; wait(100); verify(scene.leftPill.width>36)
        let baseWidth=scene.centerPill.width
        scene.clockSeconds=true; wait(80); verify(scene.centerPill.width>baseWidth)
        compare(scene.centerPill.width,scene.clock.implicitWidth+20)
        scene.clockShowDate=true; wait(80); verify(scene.centerPill.width>baseWidth)
        scene.clock24h=false; wait(80)
        compare(scene.leftPill.x,Math.max(16,Math.round(scene.centerPill.x-10-scene.leftPill.width)))
        scene.clockSeconds=false; scene.clockShowDate=false; scene.clock24h=true
        scene.width=320; wait(50)
        scene.sample(1); wait(80)
        verify(scene.leftPill.x + scene.leftPill.width > scene.centerPill.x, "compact expanded bounds overlap")
        scene.sample(0); wait(80)
        fuzzyCompare(scene.centerPill.x,(320-scene.centerPill.width)/2,0.5)
        verify(scene.leftPill.x>=16)
        scene.width=1280; wait(50)
        fuzzyCompare(scene.centerPill.x,(1280-scene.centerPill.width)/2,0.5)
        scene.width=320; wait(50)
        let img=grabImage(scene); compare(img.width,320); compare(img.height,200)
        verify(img.pixel(Math.round(scene.centerPill.x+scene.centerPill.width/2),26).r < 0.2)
    }
    function test_animated_interruption() {
        let scene=createTemporaryObject(factory,this)
        scene.openPanel(); tryCompare(scene.leftPill,"openProgress",1,1500)
        scene.closePanel(); wait(50)
        verify(scene.leftPill.openProgress>0 && scene.leftPill.openProgress<1)
        scene.openPanel(); tryCompare(scene.leftPill,"openProgress",1,1500)
        verify(scene.controller.isOpen)
        scene.closePanel(); tryCompare(scene.leftPill,"openProgress",0,1500)
        tryVerify(function(){return !scene.controller.isRemoving})
    }
}
