import QtQuick
import QtTest
import ".." as P
TestCase {
    id: test
    name: "DashboardCapture"
    width: 1280; height: 720; visible: true; when: windowShown
    Component { id: factory; P.PreviewScene { width: 1280; height: 720; animationsEnabled: false } }
    function save(name, single, state, alternate, noProfile) {
        let scene=createTemporaryObject(factory,test); scene.singlePill=single; scene.openPanel()
        let pill=single ? scene.centerPill : scene.leftPill
        tryVerify(function(){return pill.activeItem!==null})
        let d=pill.activeItem; d.updateState=state; d.quoteIndex=alternate ? 1 : 0; d.profileAvailable=!noProfile
        wait(200)
        verify(pill.width===d.implicitWidth+32 && pill.height===d.implicitHeight+32)
        verify(pill.x>=0 && pill.x+pill.width<=scene.width && 8+pill.height<=scene.height, "complete dashboard must fit")
        verify(findChild(d,"profileCard")!==null && findChild(d,"contributionsCard")!==null && findChild(d,"updatesCard")!==null && findChild(d,"quoteCard")!==null)
        let image=grabImage(scene); compare(image.width,1280); compare(image.height,720)
        let card=findChild(d,"contributionsCard"), pos=card.mapToItem(scene,20,20), pixel=image.pixel(Math.round(pos.x),Math.round(pos.y))
        verify(pixel.r>0.3, "rendered card text must be visible")
        image.save("experiments/visual/preview/references/"+name+".png")
    }
    function test_three() { save("dashboard-three",false,"available",false,false) }
    function test_single() { save("dashboard-single",true,"available",false,false) }
    function test_current_quote() { save("dashboard-current-quote",false,"current",true,false) }
    function test_no_profile() { save("dashboard-no-profile",false,"available",false,true) }
}
