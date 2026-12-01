import QtQuick
import QtTest
import qs.Core.Services as Services
import VisualOriginal as Original
import VisualAdapted as Adapted
import "paired_motion.js" as Motion

TestCase {
    id: test
    name: "IslandRightDifferential"
    visible: true; width: 1000; height: 220; when: windowShown
    Item { id: c1; x:250; width:60 }
    Item { id: c2; x:650; width:60 }
    Component { id: panel; Rectangle { implicitWidth:160; implicitHeight:90; color:"#56aa77"; property var widget } }
    QtObject {
        id: metrics
        function getTargetWidth(name,item,unused) { return 192 }
        function getTargetHeight(name,item) { return 122 }
        function getTargetRadius(name) { return 32 }
        function getContentWidth(name,item) { return 160 }
        function getContentHeight(name,item) { return 90 }
        function getComponent(name) { return panel }
    }
    Component { id: host; QtObject {
        property string activeIslandTarget:"right"; property bool isOpen:false; property bool isRemoving:false
        property bool showMediaOnRight:false; property string effectivePanel:"controlCenter"
        property real idleSpacing:5; property real idleHeight:36; property real idleRadius:18
        property real edgeMargin:16; property real pillGap:10; property int completions:0
        function checkFinishClosing() { completions++ }
    } }
    Component { id: original; Original.IslandRightPill { islandComponents:metrics; islandContainer:test; centerPill:c1; enableShadow:false } }
    Component { id: adapted; Adapted.IslandRightPill { islandComponents:metrics; islandContainer:test; centerPill:c2; enableShadow:false; animationsEnabled:false } }
    function cleanup() {
        Services.SettingsService.islandRightMode="control"; Services.SettingsService.islandShowTray=false
        Services.SettingsService.syntheticTrayAvailable=false; Services.MprisService.isPlaying=false
        Services.HyprlandService.enableAnimations=false
    }
    function pair() {
        let h1=createTemporaryObject(host,test), h2=createTemporaryObject(host,test)
        let a=createTemporaryObject(original,test,{islandBar:h1}), b=createTemporaryObject(adapted,test,{islandBar:h2})
        verify(a!==null && b!==null); return {a:a,b:b,h1:h1,h2:h2}
    }
    function dispose(p) { p.a.destroy(); p.b.destroy(); wait(30) }
    function same(p) {
        compare(p.a.targetIdleW,p.b.targetIdleW); compare(p.a.idleW,p.b.idleW)
        compare(p.a.width,p.b.width); compare(p.a.height,p.b.height); compare(p.a.radius,p.b.radius)
        compare(p.a.x-c1.x,p.b.x-c2.x); compare(p.a.y,p.b.y)
    }
    function pixels(p) {
        wait(200); let a=grabImage(p.a),b=grabImage(p.b), diff=0, visible=0
        compare(a.width,b.width); compare(a.height,b.height)
        for(let y=0;y<a.height;y++) for(let x=0;x<a.width;x++) {
            let ca=a.pixel(x,y),cb=b.pixel(x,y)
            if(ca.r!==cb.r || ca.g!==cb.g || ca.b!==cb.b || ca.a!==cb.a) diff++
            if(ca.r>0.4 && ca.r<0.95) visible++
        }
        verify(visible>0,"synthetic contents must be visible"); compare(diff,0)
    }
    function test_states_and_geometry() {
        let p=pair()
        for(let v of [[false,false,false,36],[true,false,false,36],[true,true,false,58],[true,true,true,92]]) {
            p.h1.showMediaOnRight=v[0]; p.h2.showMediaOnRight=v[0]
            Services.SettingsService.islandRightMode=v[0]?"music":"control"
            Services.MprisService.isPlaying=v[1]; p.b.mediaPlaying=v[1]
            Services.SettingsService.islandShowTray=v[2]; Services.SettingsService.syntheticTrayAvailable=v[2]
            p.b.trayEnabled=v[2]; p.b.syntheticTrayAvailable=v[2]
            wait(80); same(p); compare(p.a.idleW,v[3]); pixels(p)
        }
        Services.SettingsService.syntheticTrayAvailable=false; p.b.syntheticTrayAvailable=false
        wait(80); same(p); compare(p.a.idleW,58)
        p.h1.isOpen=true; p.h2.isOpen=true; wait(30)
        compare(p.a.transform[0].x,4); compare(p.b.transform[0].x,4)
        compare(p.a.transform[0].y,4); compare(p.b.transform[0].y,4)
        for(let v of [0,0.15,0.5,0.85,1]) {
            p.a.openProgress=v; p.b.openProgress=v; wait(30); same(p)
            fuzzyCompare(p.a.width,58+(192-58)*v,0.00001)
            fuzzyCompare(p.a.height,36+86*v,0.00001); fuzzyCompare(p.a.radius,18+14*v,0.00001)
        }
        tryVerify(function(){return p.a.activeItem!==null && p.b.activeItem!==null})
        pixels(p)
        p.a.openProgress=0; p.b.openProgress=0; p.h1.isOpen=false; p.h2.isOpen=false
        tryVerify(function(){return p.a.activeItem===null && p.b.activeItem===null})
        dispose(p)
    }
    function test_animation_completion() {
        let p=pair(); Services.HyprlandService.enableAnimations=true; p.b.animationsEnabled=true
        p.h1.isOpen=true; p.h2.isOpen=true; p.a.openProgress=1; p.b.openProgress=1
        Motion.compareSamples(test, p, true)
        tryCompare(p.a, "openProgress", 1); tryCompare(p.b, "openProgress", 1)
        compare(p.h1.completions,0); compare(p.h2.completions,0)
        p.h1.isRemoving=true; p.h2.isRemoving=true; p.a.openProgress=0; p.b.openProgress=0
        wait(60); verify(p.a.openProgress>0 && p.a.openProgress<1); verify(p.b.openProgress>0 && p.b.openProgress<1)
        p.h1.isRemoving=false; p.h2.isRemoving=false; p.a.openProgress=1; p.b.openProgress=1
        wait(650); compare(p.h1.completions,0); compare(p.h2.completions,0)
        p.h1.isRemoving=true; p.h2.isRemoving=true; p.a.openProgress=0; p.b.openProgress=0
        Motion.compareSamples(test, p, false)
        tryCompare(p.a, "openProgress", 0); tryCompare(p.b, "openProgress", 0)
        tryCompare(p.h1, "completions", 1); tryCompare(p.h2, "completions", 1); dispose(p)
    }
}
