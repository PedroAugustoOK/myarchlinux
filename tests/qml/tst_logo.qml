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

    function cleanup() {
        Services.HyprlandService.enableAnimations = false
        Core.Constants.durationFactor = 1
        Core.Constants.animFast = 150
        Core.Constants.animExpressive = 500
        Core.Constants.animUltraSlow = 400
    }

    function parts(reference, preview) {
        const original = reference.children[0].children
        const main = findChild(preview, "mainStarShape")
        const cross = findChild(preview, "xStarShape")
        compare(original.length, 2)
        verify(main !== null && cross !== null)
        return { original: original, preview: [main, cross] }
    }

    function compareSegments(pair) {
        for (let i = 0; i < pair.original.length; ++i) {
            fuzzyCompare(pair.original[i].rotation, pair.preview[i].rotation, 5)
            fuzzyCompare(pair.original[i].scale, pair.preview[i].scale, 0.02)
        }
    }

    function atRest(pair) {
        return [pair.original, pair.preview].every(stars =>
            stars[0].rotation === 0 && stars[1].rotation === 45
            && stars[0].scale === 1 && stars[1].scale === 1)
    }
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
    function test_intro_trajectory() {
        Core.Constants.durationFactor = 0.5
        Core.Constants.animFast = 75
        const a = createTemporaryObject(first, test)
        const b = createTemporaryObject(second, test, { durationFactor: 0.5 })
        const pair = parts(a, b)
        a.enableIntroAnim = true
        b.enableIntroAnim = true
        Services.HyprlandService.enableAnimations = true
        b.animationsEnabled = true

        let risingSamples = 0
        let staggered = false
        let mainOvershot = false
        let crossOvershot = false
        for (let sample = 0; sample < 36; ++sample) {
            wait(20)
            compareSegments(pair)
            const [main, cross] = pair.original
            if (main.scale > 0.05 && main.scale < 0.95)
                ++risingSamples
            staggered = staggered || main.scale > 0.05 && cross.scale === 0
            mainOvershot = mainOvershot || main.scale > 1.005
            crossOvershot = crossOvershot || cross.scale > 1.005
        }
        verify(risingSamples >= 3)
        verify(staggered && mainOvershot && crossOvershot)
        tryVerify(() => atRest(pair))

        let x=grabImage(a),y=grabImage(b), different=0, colored=0
        for(let j=0;j<x.height;j++) for(let i=0;i<x.width;i++) {
            let p=x.pixel(i,j),q=y.pixel(i,j)
            if(p.r!==q.r || p.g!==q.g || p.b!==q.b || p.a!==q.a) different++
            if(p.b>p.g+0.1 && p.b>0.5) colored++
        }
        verify(colored>0); compare(different,0)
    }

    function test_periodic_trajectory() {
        Core.Constants.animExpressive = 15
        Core.Constants.animUltraSlow = 120
        const a = createTemporaryObject(first, test)
        const b = createTemporaryObject(second, test, { expressiveDuration: 15, ultraSlowDuration: 120 })
        const pair = parts(a, b)
        a.enableIntervalAnim = true
        b.enableIntervalAnim = true
        Services.HyprlandService.enableAnimations = true
        b.animationsEnabled = true

        let interior = 0
        let beforeStart = false
        let pastEnd = false
        for (let sample = 0; sample < 29; ++sample) {
            wait(20)
            compareSegments(pair)
            const [main, cross] = pair.original
            fuzzyCompare(main.rotation + cross.rotation, 45, 0.001)
            if (main.rotation > 5 && main.rotation < 85)
                ++interior
            beforeStart = beforeStart || main.rotation < -1
            pastEnd = pastEnd || main.rotation > 91
        }
        verify(interior >= 3)
        verify(beforeStart && pastEnd)
        verify(atRest(pair), "both shapes must reset before the next cycle")
    }
}
