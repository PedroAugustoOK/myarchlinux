import QtQuick
import QtQuick.Effects
import QtTest
import qs.Core as Core
import qs.Core.Services as Services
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
    Component { id: originalFrame; Item { width: 160; height: 80; Original.IslandBackground { x:20; y:20; width:120; height:36; enableShadow: true } } }
    Component { id: adaptedFrame; Item { width: 160; height: 80; Adapted.IslandBackground { x:20; y:20; width:120; height:36; enableShadow: true; compositorShadow: true } } }
    Component { id: bareRectangle; Item { width:160; height:80; Rectangle { x:20; y:20; width:120; height:36; color:"red"; radius:12 } } }
    Component { id: bareShadow; Item { width:160; height:80; RectangularShadow { x:20; y:20; width:120; height:36; color:"red"; blur:0; radius:12 } } }
    Component { id: content; Rectangle { width: 10; height: 10; color: "red" } }

    function cleanup() {
        Core.Theme.bg = "black"
        Core.Theme.shadow = "black"
        Core.Constants.animNormal = 250
        Services.HyprlandService.hyprShadow = false
        Services.HyprlandService.hyprShadowRange = 8
        Services.HyprlandService.hyprShadowRenderPower = 0
        Services.DisplayProfileService.gameModeActive = false
        Services.SystemInfoService.powerProfile = "balanced"
    }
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
        compare(a.width, w); compare(b.width, w); compare(a.height, h); compare(b.height, h)
        compare(ia.width, w); compare(ib.width, w); compare(ia.height, h); compare(ib.height, h)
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
    function test_convex_shadow_layer_policy() {
        let a=createTemporaryObject(origShape, this), b=createTemporaryObject(newShape, this)
        b.x=210; a.enableShadow=true; b.enableShadow=true
        Services.HyprlandService.hyprShadow=true; b.compositorShadow=true
        compare(a.children[0].layer.enabled,b.children[0].layer.enabled)
        verify(a.children[0].layer.enabled)
        a.opacity=0; b.opacity=0
        compare(a.children[0].layer.enabled,b.children[0].layer.enabled)
        verify(!a.children[0].layer.enabled)
        Services.HyprlandService.hyprShadow=false
    }
    function test_island_interrupted_color_endpoint() {
        let oldDuration=Core.Constants.animNormal, oldColor=String(Core.Theme.bg)
        Core.Constants.animNormal=200
        let a=createTemporaryObject(origIsland, this), b=createTemporaryObject(newIsland, this)
        b.x=160; b.colorAnimationDuration=200
        Core.Theme.bg="red"; b.color="red"; wait(50)
        Core.Theme.bg="blue"; b.color="blue"; wait(350)
        comparePixels(a,b,120,36)
        let pixel=grabImage(a).pixel(60,18)
        verify(pixel.b > pixel.r + 0.5, "interrupted transition should end blue")
        a.width=95; b.width=95; a.radius=7; b.radius=7
        compare(a.width,b.width); compare(a.radius,b.radius)
        comparePixels(a,b,95,36)
        Core.Theme.bg=oldColor; Core.Constants.animNormal=oldDuration
        wait(350)
    }
    function test_transparent_composition() {
        let a=createTemporaryObject(origIsland, this), b=createTemporaryObject(newIsland, this)
        b.x=160
        let previous=Core.Constants.animNormal, oldColor=String(Core.Theme.bg)
        Core.Constants.animNormal=0; Core.Theme.bg=Qt.rgba(0.8,0.1,0.1,0.5)
        b.color=Qt.rgba(0.8,0.1,0.1,0.5)
        wait(100)
        comparePixels(a,b,120,36)
        let center=grabImage(a).pixel(60,18), corner=grabImage(a).pixel(0,0)
        verify(center.r > center.g + 0.15, "semi-transparent fill must be visible")
        verify(corner.g > center.g + 0.15, "rounded corner must differ from composite fill")
        Core.Theme.bg=oldColor; Core.Constants.animNormal=previous
    }
    function test_island_shadow_raster() {
        Services.HyprlandService.hyprShadow=true
        let a=createTemporaryObject(originalFrame, this), b=createTemporaryObject(adaptedFrame, this)
        b.x=200; wait(200)
        let island=a.children[0], shadow=island.children[0]
        let candidate=b.children[0], adaptedShadow=candidate.children[0]
        verify(island.enableShadow && island.visible && shadow.active && shadow.visible)
        verify(shadow.opacity > 0 && shadow.color.a > 0)
        compare(island.x,20); compare(island.y,20)
        compare(island.width,120); compare(island.height,36)
        compare(shadow.width,120); compare(shadow.height,36)
        compare(shadow.radius,adaptedShadow.radius); compare(shadow.blur,adaptedShadow.blur)
        compare(shadow.spread,adaptedShadow.spread); compare(shadow.color,adaptedShadow.color)
        verify(adaptedShadow.visible)
        let enabled=grabImage(a)
        island.enableShadow=false; wait(150)
        verify(!shadow.active && !shadow.visible)
        let disabled=grabImage(a), changed=0
        for (let y=0; y<80; y++) for (let x=0; x<160; x++) {
            let e=enabled.pixel(x,y), d=disabled.pixel(x,y)
            if (e.r!==d.r || e.g!==d.g || e.b!==d.b || e.a!==d.a) changed++
        }
        let control=createTemporaryObject(bareShadow, this)
        control.x=0; control.y=0; a.visible=false; b.visible=false
        wait(150)
        verify(control.visible && control.children[0].visible)
        compare(control.children[0].width,120); compare(control.children[0].height,36)
        let controlEnabled=grabImage(control).pixel(80,38)
        control.children[0].visible=false; wait(150)
        let controlDisabled=grabImage(control).pixel(80,38)
        console.log("BARE_RECTANGULAR_SHADOW", controlEnabled, controlDisabled)
        control.visible=false
        let ordinary=createTemporaryObject(bareRectangle, this); wait(150)
        let ordinaryPixel=grabImage(ordinary).pixel(80,38)
        verify(ordinaryPixel.r > ordinaryPixel.g + 0.5, "ordinary rectangle positive control")
        ordinary.visible=false
        a.visible=true; b.visible=true
        if (changed === 0) {
            Services.HyprlandService.hyprShadow=false
            skip("offscreen fixture did not show a shadow; raster fidelity is unvalidated")
            return
        }
        island.enableShadow=true
        comparePixels(a,b,160,80)
        Services.HyprlandService.hyprShadow=false
    }
    function test_island_shadow_contract() {
        let a=createTemporaryObject(origIsland, this), b=createTemporaryObject(newIsland, this)
        b.x=160
        Services.HyprlandService.hyprShadow=true
        Services.HyprlandService.hyprShadowRange=12
        Services.HyprlandService.hyprShadowRenderPower=3
        b.compositorShadow=true; b.shadowRange=12; b.shadowSpread=3
        a.enableShadow=true; b.enableShadow=true
        let x=a.children[0], y=b.children[0]
        compare(x.blur,y.blur); compare(x.spread,y.spread); compare(x.radius,y.radius)
        compare(x.color,y.color); compare(x.visible,y.visible); verify(x.visible)
        Services.DisplayProfileService.gameModeActive=true; b.shadowAllowed=false
        compare(x.visible,y.visible); verify(!x.visible)
        Services.DisplayProfileService.gameModeActive=false
        Services.HyprlandService.hyprShadow=false
        Services.HyprlandService.hyprShadowRange=8
        Services.HyprlandService.hyprShadowRenderPower=0
    }
    function test_island_raster() {
        let previous=Core.Constants.animNormal; Core.Constants.animNormal=0
        let a=createTemporaryObject(origIsland, this), b=createTemporaryObject(newIsland, this)
        b.x=160
        compare(a.radius,b.radius)
        comparePixels(a,b,120,36)
        a.width=90; b.width=90; a.height=48; b.height=48; a.radius=8; b.radius=8
        comparePixels(a,b,90,48)
        let oldColor=String(Core.Theme.bg); Core.Theme.bg="#b04466"; b.color="#b04466"
        comparePixels(a,b,90,48)
        let pink = grabImage(a).pixel(60,24)
        verify(pink.r > pink.g && pink.r > 0.1, "expected Island fill must be rendered")
        Core.Theme.bg=oldColor; b.color=oldColor
        let ca=content.createObject(a), cb=content.createObject(b)
        compare(a.content.length,b.content.length)
        compare(ca.parent.width,cb.parent.width)
        comparePixels(a,b,90,48)
        Core.Constants.animNormal=previous
    }
}
