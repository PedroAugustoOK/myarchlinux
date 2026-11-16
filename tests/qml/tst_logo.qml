import QtQuick
import QtTest
import qs.Core as Core
import qs.Core.Services as Services
import VisualOriginal as Original
import VisualAdapted as Adapted

TestCase {
    id: test
    name: "LogoDifferential"
    width: 220; height: 80; visible: true; when: windowShown
    Component { id: first; Original.AnimatedMinflair { x:20; y:20; iconSize: 40; enableIntroAnim:false; enableIntervalAnim:false } }
    Component { id: second; Adapted.AnimatedMinflair { x:120; y:20; iconSize: 40; animationsEnabled:false; enableIntroAnim:false; enableIntervalAnim:false } }
    function test_static_vector() {
        let a=createTemporaryObject(first,test), b=createTemporaryObject(second,test)
        compare(a.plusStarPath,b.plusStarPath); compare(a.width,b.width); compare(a.height,b.height)
        wait(100)
        let x=grabImage(a),y=grabImage(b), different=0, colored=0
        compare(x.width,40); compare(y.width,40)
        for(let j=0;j<x.height;j++) for(let i=0;i<x.width;i++) {
            let p=x.pixel(i,j), q=y.pixel(i,j)
            if(p.r!==q.r || p.g!==q.g || p.b!==q.b || p.a!==q.a) different++
            if(p.b>p.g+0.1 && p.b>0.5) colored++
        }
        verify(colored>0,'vector must visibly render'); compare(different,0)
    }
    function test_disable_during_intro() {
        let a=createTemporaryObject(first,test)
        let b=createTemporaryObject(second,test,{enableIntroAnim:true,animationsEnabled:true})
        wait(40); b.animationsEnabled=false; wait(100)
        let x=grabImage(a),y=grabImage(b), diff=0
        for(let j=0;j<x.height;j++) for(let i=0;i<x.width;i++) {
            let p=x.pixel(i,j),q=y.pixel(i,j)
            if(p.r!==q.r || p.g!==q.g || p.b!==q.b || p.a!==q.a) diff++
        }
        compare(diff,0,'disabled intro returns to static vector')
    }
    function test_periodic_disable_and_resume() {
        let b=createTemporaryObject(second,test,{enableIntervalAnim:true,animationsEnabled:true,expressiveDuration:10,ultraSlowDuration:100})
        let main=findChild(b,"mainStarShape"), cross=findChild(b,"xStarShape")
        verify(main !== null && cross !== null)
        tryVerify(function(){return Math.abs(main.rotation)>0.1},1200)
        b.animationsEnabled=false; wait(50)
        compare(main.rotation,0); compare(cross.rotation,45); compare(main.scale,1); compare(cross.scale,1)
        wait(200); compare(main.rotation,0)
        b.animationsEnabled=true
        tryVerify(function(){return Math.abs(main.rotation)>0.1},1200)
        b.destroy(); wait(50)
    }
    function test_intro_endpoints() {
        Services.HyprlandService.enableAnimations=true; Core.Constants.durationFactor=0.1; Core.Constants.animFast=15
        let a=createTemporaryObject(first,test,{enableIntroAnim:true})
        let b=createTemporaryObject(second,test,{enableIntroAnim:true,animationsEnabled:true,durationFactor:0.1,fastDuration:15})
        wait(400)
        let x=grabImage(a),y=grabImage(b), different=0, colored=0
        for(let j=0;j<x.height;j++) for(let i=0;i<x.width;i++) {
            let p=x.pixel(i,j),q=y.pixel(i,j)
            if(p.r!==q.r || p.g!==q.g || p.b!==q.b || p.a!==q.a) different++
            if(p.b>p.g+0.1 && p.b>0.5) colored++
        }
        verify(colored>0); compare(different,0)
        a.destroy(); b.destroy(); wait(20)
        Services.HyprlandService.enableAnimations=false; Core.Constants.durationFactor=1; Core.Constants.animFast=150
    }
}
