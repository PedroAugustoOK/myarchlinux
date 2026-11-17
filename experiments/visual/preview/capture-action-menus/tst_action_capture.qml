import QtQuick
import QtTest
import ".." as P
TestCase {
    id:test; name:"ActionMenuCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false; focus:true } }
    Component { id:viewportFactory; Item { clip:true } }
    function save(name,panel,single,variant) {
        let s=createTemporaryObject(factory,test); s.singlePill=single; s.syntheticState.recordingRunning=variant==="recording"; mouseMove(s,5,700)
        s.requestNamedPanel(panel); tryVerify(()=>s.centerPill.activeItem!==null); let p=s.centerPill.activeItem
        if(variant==="suspend" || variant==="reboot") { p.pendingActionIndex=variant==="suspend" ? 1 : 3 }
        if(variant==="selected") p.initialFocusItem.currentIndex=1
        wait(120); let img=grabImage(s), positive=0
        for(let y=10;y<64;y++) for(let x=350;x<930;x+=2){let px=img.pixel(x,y); if(px.r>0.4 && px.b>0.45) positive++}
        verify(positive>30,"visible action highlight required"); img.save("experiments/visual/preview/references/actions-"+name+".png")
        if(name==="power" || name==="confirm" || name==="capture" || name==="recording") {
            let pos=s.centerPill.mapToItem(s,0,0), view=createTemporaryObject(viewportFactory,test,{width:Math.ceil(s.centerPill.width)+16,height:Math.ceil(s.centerPill.height)+16})
            s.parent=view; s.x=-(Math.floor(pos.x)-8); s.y=-(Math.floor(pos.y)-8); wait(40)
            let detail=grabImage(view); compare(detail.width,view.width); compare(detail.height,64); detail.save("experiments/visual/preview/references/detail-actions-"+name+".png")
        }
    }
    function test_power(){save("power","powerMenu",false,"")}
    function test_power_selected(){save("power-selected","powerMenu",false,"selected")}
    function test_confirm(){save("confirm","powerMenu",false,"reboot")}
    function test_suspend(){save("suspend","powerMenu",false,"suspend")}
    function test_power_single(){save("power-single","powerMenu",true,"")}
    function test_capture(){save("capture","screenshot",false,"")}
    function test_recording(){save("recording","screenshot",false,"recording")}
    function test_capture_single(){save("capture-single","screenshot",true,"")}
}
