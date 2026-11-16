import QtQuick
import QtTest
import ".." as P

TestCase {
    name: "CapturePreview"
    visible: true; width: 640; height: 200; when: windowShown
    Component { id: factory; P.PreviewScene { width: 640; height: 200 } }
    function capture(name,progress,width,workspaces) {
        let scene=createTemporaryObject(factory,this)
        scene.width=width; scene.sample(progress); scene.showWorkspaces=workspaces
        wait(180)
        let img=grabImage(scene)
        compare(img.width,width); compare(img.height,200)
        let background=img.pixel(0,0)
        let pill=img.pixel(Math.round(scene.centerPill.x+scene.centerPill.width/2),26)
        verify(background.r > pill.r + 0.05,"pill must be visible against backdrop")
        img.save("experiments/visual/preview/references/"+name+".png")
    }
    function test_idle() { capture("idle",0,640,false) }
    function test_expanded() { capture("expanded",1,640,false) }
    function test_half() { capture("half",0.5,640,false) }
    function test_compact() { capture("compact",0,320,false) }
    function test_workspaces() { capture("workspaces",0,640,true) }
}
