import QtQuick
import QtTest
import qs.Core.Services as Services
import VisualOriginal as Original
import VisualAdapted as Adapted
import "paired_motion.js" as Motion

TestCase {
    id: test
    name: "IslandPillDifferential"
    visible: true; width: 900; height: 240
    when: windowShown
    Item { id: c1; x: 250 }
    Item { id: c2; x: 650 }
    Component { id: spyFactory; SignalSpy {} }
    Component { id: panel; Rectangle { implicitWidth: 160; implicitHeight: 90; color: "#56aa77"; property var widget } }
    QtObject {
        id: dimensions
        function getTargetWidth(name, item, ignored) { return 192 }
        function getTargetHeight(name, item) { return 122 }
        function getTargetRadius(name) { return 32 }
        function getContentWidth(name, item) { return 160 }
        function getContentHeight(name, item) { return 90 }
        function getComponent(name) { return panel }
    }
    Component { id: hostFactory; QtObject {
        property string activeIslandTarget: "left"
        property bool isOpen: false
        property bool isRemoving: false
        property real idleGlyph: 20
        property real idleSpacing: 5
        property real idleHeight: 36
        property real idleRadius: 18
        property real edgeMargin: 16
        property real pillGap: 10
        property int completions: 0
        function checkFinishClosing() { completions++ }
    } }
    Component { id: originalFactory; Original.IslandLeftPill { islandComponents: dimensions; centerPill: c1; enableShadow: false } }
    Component { id: adaptedFactory; Adapted.IslandLeftPill { islandComponents: dimensions; centerPill: c2; enableShadow: false; animationsEnabled: false } }
    function cleanup() { Services.HyprlandService.enableAnimations=false; Services.SettingsService.islandShowWorkspaces=false }
    function createPair() {
        let h1=createTemporaryObject(hostFactory, test), h2=createTemporaryObject(hostFactory, test)
        let a=createTemporaryObject(originalFactory, test, {islandBar:h1})
        let b=createTemporaryObject(adaptedFactory, test, {islandBar:h2})
        verify(a !== null && b !== null)
        return {a:a,b:b,h1:h1,h2:h2}
    }
    function dispose(pair) { pair.a.destroy(); pair.b.destroy(); wait(30) }
    function compareGeometry(pair) {
        compare(pair.a.width,pair.b.width); compare(pair.a.height,pair.b.height)
        compare(pair.a.radius,pair.b.radius); compare(pair.a.y,pair.b.y)
        compare(pair.a.x-c1.x,pair.b.x-c2.x)
        compare(pair.a.isTarget,pair.b.isTarget)
    }
    function compareRaster(a,b) {
        wait(80)
        let x=grabImage(a), y=grabImage(b), changed=0, red=0, green=0
        compare(x.width,y.width); compare(x.height,y.height)
        for(let j=0;j<x.height;j++) for(let i=0;i<x.width;i++) {
            let p=x.pixel(i,j), q=y.pixel(i,j)
            if(p.r!==q.r || p.g!==q.g || p.b!==q.b || p.a!==q.a) changed++
            if(p.r > p.g+0.3 && p.r>0.5) red++
            if(p.g > p.r+0.1 && p.g>0.4) green++
        }
        compare(changed,0,"same synthetic content and geometry")
        return {red:red,green:green}
    }
    function test_interpolation() {
        let p=createPair(); compareGeometry(p)
        compare(p.a.width,36); compare(p.a.height,36); compare(p.a.radius,18)
        let idle=compareRaster(p.a,p.b); verify(idle.red>0,"synthetic logo must render")
        p.h1.isOpen=true; p.h2.isOpen=true
        for (let value of [0,0.15,0.5,0.85,1]) {
            p.a.openProgress=value; p.b.openProgress=value; wait(20); compareGeometry(p)
            fuzzyCompare(p.a.width,36+156*value,0.00001)
            fuzzyCompare(p.a.height,36+86*value,0.00001)
            fuzzyCompare(p.a.radius,18+14*value,0.00001)
            if (value === 0.5) compareRaster(p.a,p.b)
        }
        tryVerify(function(){return p.a.activeItem!==null && p.b.activeItem!==null})
        let expanded=compareRaster(p.a,p.b); verify(expanded.green>0,"synthetic panel must render")
        p.h1.isRemoving=true; p.h2.isRemoving=true
        p.a.openProgress=0.5; p.b.openProgress=0.5; compareGeometry(p)
        p.a.openProgress=0; p.b.openProgress=0; compareGeometry(p)
        p.h1.isOpen=false; p.h2.isOpen=false; p.h1.isRemoving=false; p.h2.isRemoving=false
        tryVerify(function(){return p.a.activeItem===null && p.b.activeItem===null})
        dispose(p)
    }
    function test_workspace_width() {
        let p=createPair()
        Services.SettingsService.islandShowWorkspaces=true; p.b.showWorkspaceIndicators=true
        tryCompare(p.a,"width",71); tryCompare(p.b,"width",71)
        compareGeometry(p); dispose(p)
    }
    function test_click_request() {
        let p=createPair()
        let one=createTemporaryObject(spyFactory,test,{target:Services.AppState,signalName:"toggleWidget"})
        let two=createTemporaryObject(spyFactory,test,{target:p.b,signalName:"dashboardRequested"})
        verify(one.valid && two.valid)
        mouseClick(p.a,18,18,Qt.LeftButton); mouseClick(p.b,18,18,Qt.LeftButton)
        compare(one.count,1); compare(one.signalArguments[0][0],"dashboard")
        compare(two.count,1)
        dispose(p)
    }
    function test_animation_endpoints() {
        let p=createPair(); Services.HyprlandService.enableAnimations=true; p.b.animationsEnabled=true
        p.h1.isOpen=true; p.h2.isOpen=true; p.a.openProgress=1; p.b.openProgress=1
        Motion.compareSamples(test, p, true)
        tryCompare(p.a, "openProgress", 1); tryCompare(p.b, "openProgress", 1)
        p.h1.isRemoving=true; p.h2.isRemoving=true; p.a.openProgress=0; p.b.openProgress=0
        wait(60); verify(p.a.openProgress>0 && p.a.openProgress<1); verify(p.b.openProgress>0 && p.b.openProgress<1)
        p.h1.isRemoving=false; p.h2.isRemoving=false; p.a.openProgress=1; p.b.openProgress=1
        wait(650); fuzzyCompare(p.a.openProgress,1,0.001); fuzzyCompare(p.b.openProgress,1,0.001)
        compareGeometry(p)
        p.h1.isRemoving=true; p.h2.isRemoving=true
        p.a.openProgress=0; p.b.openProgress=0
        Motion.compareSamples(test, p, false)
        tryCompare(p.a, "openProgress", 0); tryCompare(p.b, "openProgress", 0)
        tryCompare(p.h1, "completions", 1); tryCompare(p.h2, "completions", 1)
        dispose(p)
    }

    function test_motion_detects_duration_difference() {
        const p = createPair()
        Services.HyprlandService.enableAnimations = true
        p.b.animationsEnabled = true
        p.b.expressiveDuration = 100
        p.h1.isOpen = true
        p.h2.isOpen = true
        p.a.openProgress = 1
        p.b.openProgress = 1
        tryVerify(() => Math.abs(p.a.openProgress - p.b.openProgress) > 0.2, 1000)
        dispose(p)
    }
}
