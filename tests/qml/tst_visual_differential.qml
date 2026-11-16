import QtQuick
import QtTest
import qs.Core as Core
import VisualOriginal as Original
import VisualAdapted as Adapted

TestCase {
    name: "VisualDifferential"
    visible: true
    width: 420; height: 140
    when: windowShown
    Component { id: origShape; Original.ConvexShape { width: 200; height: 40; enableShadow: false; leftW: 50; centerX: 80; centerW: 60; rightW: 50; baseHeight: 40 } }
    Component { id: newShape; Adapted.ConvexShape { width: 200; height: 40; enableShadow: false; leftW: 50; centerX: 80; centerW: 60; rightW: 50; baseHeight: 40 } }
    Component { id: origIsland; Original.IslandBackground { width: 120; height: 36; enableShadow: false } }
    Component { id: newIsland; Adapted.IslandBackground { width: 120; height: 36; enableShadow: false; colorAnimationDuration: 0 } }
    Component { id: content; Rectangle { width: 10; height: 10; color: "red" } }

    function test_convex_paths() {
        let a = createTemporaryObject(origShape, this), b = createTemporaryObject(newShape, this)
        let cases = [
          [200,40,50,80,60,50,8,18,16,16,40,40,16],
          [320,40,90,125,30,70,8,18,16,16,40,40,16],
          [600,40,90,120,350,70,8,18,16,16,40,40,16],
          [400,180,80,115,160,60,8,18,16,16,160,40,32],
          [240,60,30,70,100,45,6,12,11,9,50,50,4],
          [40,20,5,10,10,5,8,18,16,16,20,0,0],
          [0,40,50,80,60,50,8,18,16,16,40,40,16],
          [200,-1,50,80,60,50,8,18,16,16,40,40,16]
        ]
        for (let args of cases) compare(a.getPath(...args), b.getPath(...args), JSON.stringify(args))
        compare(a.getPath(...cases[6]), "")
        compare(a.getPath(...cases[7]), "")
    }
    function comparePixels(a, b, w, h) {
        wait(80)
        let ia = grabImage(a), ib = grabImage(b), visible = 0, differences = 0
        compare(ia.width, ib.width); compare(ia.height, ib.height)
        for (let y=0; y<h; y++) for (let x=0; x<w; x++) {
            let ca=ia.pixel(x,y), cb=ib.pixel(x,y)
            if (ca.a > 0) visible++
            if (ca.r !== cb.r || ca.g !== cb.g || ca.b !== cb.b || ca.a !== cb.a) differences++
        }
        verify(visible > 0, "renderer produced no visible pixels")
        compare(differences, 0, "raster differences under identical backend and inputs")
    }
    function test_convex_raster() {
        let a=createTemporaryObject(origShape, this), b=createTemporaryObject(newShape, this)
        b.x=210
        comparePixels(a,b,200,40)
        a.color="#2e7799"; b.color="#2e7799"
        wait(350)
        comparePixels(a,b,200,40)
        let blue = grabImage(a).pixel(25,20)
        verify(blue.b > blue.r && blue.b > 0.1, "expected blue Convex fill must be rendered")
    }
    function test_island_raster() {
        let previous=Core.Constants.animNormal; Core.Constants.animNormal=0
        let a=createTemporaryObject(origIsland, this), b=createTemporaryObject(newIsland, this)
        b.x=160
        compare(a.radius,b.radius)
        comparePixels(a,b,120,36)
        a.width=90; b.width=90; a.height=48; b.height=48; a.radius=8; b.radius=8
        comparePixels(a,b,90,48)
        let oldColor=Core.Theme.bg; Core.Theme.bg="#b04466"; b.color="#b04466"
        comparePixels(a,b,90,48)
        let pink = grabImage(a).pixel(60,24)
        verify(pink.r > pink.g && pink.r > 0.1, "expected Island fill must be rendered")
        Core.Theme.bg=oldColor
        let ca=content.createObject(a), cb=content.createObject(b)
        compare(a.content.length,b.content.length)
        compare(ca.parent.width,cb.parent.width)
        comparePixels(a,b,90,48)
        Core.Constants.animNormal=previous
    }
}
