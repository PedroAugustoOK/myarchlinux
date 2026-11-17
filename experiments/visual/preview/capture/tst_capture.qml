import QtQuick
import QtTest
import ".." as P

TestCase {
    name: "CapturePreview"
    visible: true; width: 640; height: 200; when: windowShown
    Component { id: factory; P.PreviewScene { width: 640; height: 200 } }
    function capture(name,progress,width,workspaces,seconds,date,format24,media,tray,targetRight,centerProgress,activeWorkspace) {
        let scene=createTemporaryObject(factory,this)
        scene.width=width; scene.sample(progress); scene.showWorkspaces=workspaces
        scene.mediaMode=media || 0; scene.trayVisible=!!tray; scene.activeWorkspace=activeWorkspace || 1
        if (targetRight) { scene.animationsEnabled=false; scene.toggleRight() }
        if (centerProgress !== undefined) { scene.animationsEnabled=false; scene.toggleCenter(); scene.centerPill.openProgress=centerProgress }
        scene.clockSeconds=!!seconds; scene.clockShowDate=!!date; scene.clock24h=(format24 !== false)
        wait(180)
        let img=grabImage(scene)
        compare(img.width,width); compare(img.height,200)
        let background=img.pixel(0,0)
        let pill=img.pixel(Math.max(0,Math.round(scene.centerPill.x+6)),26)
        verify(background.r > pill.r + 0.05,"pill must be visible against backdrop")
        let leftX=Math.round(scene.leftPill.x+6+(progress>0 ? -4 : 0))
        let leftY=Math.round(8+Math.min(scene.leftPill.height/2,30)+(progress>0 ? 4 : 0))
        verify(img.pixel(leftX,leftY).r<background.r-0.05, "left pill must be rendered")
        if (progress===0 && !targetRight && centerProgress===undefined) {
            let logoPixel=img.pixel(Math.round(scene.leftPill.x+18),26)
            verify(logoPixel.b>logoPixel.g+0.1 && logoPixel.b>0.4, "vector logo must be visible")
        }
        if (progress===1 || targetRight || centerProgress===1) {
            let found=false
            for(let yy=15; yy<140; yy++) for(let xx=Math.max(0,centerProgress===1 ? scene.centerPill.x : targetRight ? scene.rightPill.x+4 : scene.leftPill.x-4); xx<Math.min(width,(centerProgress===1 ? scene.centerPill.x+scene.centerPill.width : targetRight ? scene.rightPill.x+scene.rightPill.width+4 : scene.leftPill.x+scene.leftPill.width-4)); xx++) {
                if (img.pixel(xx,yy).r>0.55) found=true
            }
            verify(found,"synthetic expanded content must be visible")
        }
        console.log("CAPTURE_FONT", scene.clock.resolvedFontFamily)
        img.save("experiments/visual/preview/references/"+name+".png")
    }
    function captureSingle(name, media, seconds, date, format24, expanded, width) {
        let scene=createTemporaryObject(factory,this); scene.width=width || 640
        scene.animationsEnabled=false; scene.singlePill=true; scene.mediaMode=media
        scene.clockSeconds=!!seconds; scene.clockShowDate=!!date; scene.clock24h=(format24 !== false)
        if (expanded) scene.requestNamedPanel("calendar")
        wait(180)
        verify(!scene.leftPill.visible && !scene.rightPill.visible)
        let img=grabImage(scene); compare(img.width,scene.width); compare(img.height,200)
        verify(img.pixel(0,0).r > img.pixel(Math.max(0,Math.round(scene.centerPill.x+6)),26).r+0.05, "center must render")
        let star=findChild(scene.centerPill,"singleStar")
        if (!expanded) {
            verify(star && star.visible); let point=star.mapToItem(scene,10,10)
            let pixel=img.pixel(Math.round(point.x),Math.round(point.y))
            verify(pixel.b>pixel.g+0.1 && pixel.b>0.4,"single vector logo must render")
        } else verify(scene.centerPill.activeItem !== null, "expanded content must exist")
        console.log("CAPTURE_FONT",scene.clock.resolvedFontFamily)
        img.save("experiments/visual/preview/references/"+name+".png")
    }
    function test_single_idle() { captureSingle("single-idle",0) }
    function test_single_paused() { captureSingle("single-paused",1) }
    function test_single_playing() { captureSingle("single-playing",2) }
    function test_single_seconds() { captureSingle("single-seconds",0,true) }
    function test_single_date() { captureSingle("single-date",0,false,true) }
    function test_single_twelve() { captureSingle("single-twelve",0,false,false,false) }
    function test_single_expanded() { captureSingle("single-expanded",0,false,false,true,true) }
    function test_single_compact() { captureSingle("single-compact",2,false,true,true,false,320) }
    function test_center_expanded() { capture("center-expanded",0,640,false,false,false,true,0,false,false,1) }
    function test_center_half() { capture("center-half",0,640,false,false,false,true,0,false,false,0.5) }
    function test_center_compact() { capture("center-compact",0,320,false,false,false,true,0,false,false,1) }
    function test_idle() { capture("idle",0,640,false) }
    function test_expanded() { capture("expanded",1,640,false) }
    function test_half() { capture("half",0.5,640,false) }
    function test_compact() { capture("compact",0,320,false) }
    function test_seconds() { capture("seconds",0,640,false,true,false,true) }
    function test_date() { capture("date",0,640,false,false,true,true) }
    function test_twelve() { capture("twelve-hour",0,640,false,false,false,false) }
    function test_paused() { capture("media-paused",0,640,false,false,false,true,1,false,false) }
    function test_playing() { capture("media-playing",0,640,false,false,false,true,2,false,false) }
    function test_tray() { capture("tray",0,640,false,false,false,true,2,true,false) }
    function test_right_expanded() { capture("right-expanded",0,640,false,false,false,true,2,false,true) }
    function test_workspace_alternate() { capture("workspace-alternate",0,640,true,false,false,true,0,false,false,undefined,2) }
    function test_workspaces() { capture("workspaces",0,640,true) }
}
