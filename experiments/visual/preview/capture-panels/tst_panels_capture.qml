import QtQuick
import QtTest
import ".." as P
TestCase {
    id: test; name: "PanelsCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id: factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    function save(name,panel,single,mode,page,variant) {
        let scene=createTemporaryObject(factory,test); scene.singlePill=single; scene.mediaMode=mode
        if (variant==="none") scene.syntheticState.playerConfigured=false
        if (variant==="fallback") scene.syntheticState.artwork=false
        if (variant==="wifi-off") scene.syntheticState.wifi=false
        if (variant==="performance") { scene.syntheticState.performance="performance"; scene.syntheticState.brightness=0.2; scene.syntheticState.volume=0.85 }
        if (variant==="long") scene.syntheticState.longTitle="A deliberately very long fictional track title to test elision"
        scene.requestNamedPanel(panel)
        let target=scene.controller.activeIslandTarget==="right" ? scene.rightPill : scene.centerPill
        tryVerify(function(){return target.activeItem!==null}); let content=target.activeItem
        if (panel==="controlCenter") content.activePageIndex=page
        mouseMove(scene,5,scene.height-5); wait(180)
        // The Loader has its own fade even when scene animations are disabled.
        tryVerify(()=>content.parent.opacity===1,2000)
        verify(target.width===content.implicitWidth+32 && target.height===content.implicitHeight+32)
        verify(target.x>=0 && target.x+target.width<=scene.width && 8+target.height<=scene.height,"panel must fit viewport")
        if (panel==="music") verify(findChild(content,"musicArtwork")!==null && findChild(content,"musicBar-27")!==null)
        else verify(findChild(content,"wifiTile")!==null && findChild(content,"performanceWidget")!==null)
        let img=grabImage(scene); compare(img.width,1280); compare(img.height,720)
        let visible=0
        for(let y=20;y<Math.min(700,8+target.height);y+=4) for(let x=Math.max(0,target.x+4);x<Math.min(1280,target.x+target.width-4);x+=4) {
            let p=img.pixel(x,y); if (p.r>0.35 || p.b>0.4) visible++
        }
        verify(visible>20,"panel must contain visible text and controls")
        console.log("PANEL_CAPTURE",name,"size",content.implicitWidth,content.implicitHeight,"font",scene.clock.resolvedFontFamily)
        img.save("experiments/visual/preview/references/"+name+".png")
    }
    function test_control() { save("control-main","controlCenter",false,0,0,"") }
    function test_wifi_off() { save("control-wifi-off","controlCenter",false,0,0,"wifi-off") }
    function test_wifi() { save("control-wifi","controlCenter",false,0,1,"") }
    function test_bluetooth() { save("control-bluetooth","controlCenter",false,0,2,"") }
    function test_control_performance() { save("control-performance","controlCenter",false,0,0,"performance") }
    function test_control_single() { save("control-single","controlCenter",true,0,0,"") }
    function test_music_none() { save("music-none","music",false,0,0,"none") }
    function test_music_empty() { save("music-empty","music",false,0,0,"") }
    function test_music_long() { save("music-long","music",false,2,0,"long") }
    function test_music_paused() { save("music-paused-panel","music",false,1,0,"") }
    function test_music_playing() { save("music-playing-panel","music",false,2,0,"") }
    function test_music_fallback() { save("music-fallback","music",false,2,0,"fallback") }
    function test_music_single() { save("music-single","music",true,2,0,"") }
}
