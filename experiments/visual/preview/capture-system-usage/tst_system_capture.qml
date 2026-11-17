import QtQuick
import QtQuick.Window
import QtTest
import ".." as P
TestCase {
    id:test; name:"SystemUsageCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    Component { id:viewportFactory; Item { clip:true } }
    function save(name,variant,single,level) {
        let s=createTemporaryObject(factory,test); s.singlePill=single; mouseMove(s,5,700)
        if(variant==="low") {s.usageState.cpu={name:"Demo CPU",usage:10,temp:"36°C",speed:"1.2 GHz",cores:"8"}; s.usageState.memory={usage:15,usedGib:4.8,total:"32 GiB"} }
        if(variant==="high") {s.usageState.cpu={name:"Demo CPU",usage:95,temp:"78°C",speed:"4.2 GHz",cores:"8"}; s.usageState.memory={usage:90,usedGib:28.8,total:"32 GiB"} }
        if(variant==="no-gpu") s.usageState.hasGpu=false
        if(level>=0) s.usageState.cpu={name:"Demo CPU",usage:level,temp:"58°C",speed:"4.2 GHz",cores:"8"}
        s.requestNamedPanel("systemUsage"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="systemUsage"); let p=s.centerPill.activeItem
        wait(120); compare(s.centerPill.width,682); verify(s.centerPill.height===p.implicitHeight+32)
        let img=grabImage(s), positive=0; for(let y=25;y<400;y+=3) for(let x=300;x<980;x+=3){let px=img.pixel(x,y); if(px.r>0.35 && px.b>0.4) positive++} verify(positive>100)
        if(level<0) img.save("experiments/visual/preview/references/usage-"+name+".png")
        if(level>=0) {
            let ring=findChild(p,"cpuRing"); compare(ring.activeSegments,Math.round(level*24/100)); let pos=ring.mapToItem(s,0,0), v=createTemporaryObject(viewportFactory,test,{width:106,height:106})
            s.parent=v; s.x=-(Math.floor(pos.x)-8); s.y=-(Math.floor(pos.y)-8); wait(40); let detail=grabImage(v); compare(detail.width,106); compare(detail.height,106); detail.save("experiments/visual/preview/references/detail-usage-"+level+".png")
        }
    }
    function popupCapture(kind) {
        let s=createTemporaryObject(factory,test); mouseMove(s,5,700); s.requestNamedPanel("systemUsage"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="systemUsage"); let p=s.centerPill.activeItem
        let selector=findChild(p,kind+"Selector"); verify(selector!==null && selector.visible); selector.popup.open(); tryVerify(()=>selector.popup.visible); wait(100)
        let img=grabImage(test.Window.window.contentItem); compare(img.width,1280); compare(img.height,720); img.save("experiments/visual/preview/references/usage-"+kind+"-selector.png"); selector.popup.close()
    }
    function test_disk_selector(){popupCapture("storage")}
    function test_gpu_selector(){popupCapture("gpu")}
    function test_balanced(){save("balanced","",false,-1)}
    function test_low(){save("low","low",false,-1)}
    function test_high(){save("high","high",false,-1)}
    function test_no_gpu(){save("no-gpu","no-gpu",false,-1)}
    function test_single(){save("single","",true,-1)}
    function test_ring_0(){save("","",false,0)}
    function test_ring_25(){save("","",false,25)}
    function test_ring_50(){save("","",false,50)}
    function test_ring_60(){save("","",false,60)}
    function test_ring_75(){save("","",false,75)}
    function test_ring_100(){save("","",false,100)}
    function test_record_full_icon(){let s=createTemporaryObject(factory,test); mouseMove(s,5,700); s.requestNamedPanel("screenshot"); tryVerify(()=>s.centerPill.activeItem!==null); s.centerPill.activeItem.initialFocusItem.currentIndex=7; wait(120); let img=grabImage(s); img.save("experiments/visual/preview/references/usage-record-full-icon.png")}
}
