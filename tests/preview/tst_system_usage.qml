import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
TestCase {
    id:test; name:"SyntheticSystemUsage"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false; focus:true } }
    function open(s) { mouseMove(s,5,700); s.requestNamedPanel("systemUsage"); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="systemUsage"); return s.centerPill.activeItem }
    function test_geometry_and_order() {
        let s=createTemporaryObject(factory,test), p=open(s); wait(80); compare(p.implicitWidth,650); verify(p.implicitHeight>180); compare(s.centerPill.width,682); compare(s.centerPill.height,p.implicitHeight+32); compare(s.centerPill.radius,32)
        let st=findChild(p,"storageCard"), mem=findChild(p,"memoryCard"), cpu=findChild(p,"cpuCard"), gpu=findChild(p,"gpuCard")
        verify(st && mem && cpu && gpu && gpu.visible); compare(st.radius,16); compare(st.border.width,1); verify(st.x<mem.x); verify(cpu.x<gpu.x); verify(cpu.mapToItem(p,0,0).y>st.mapToItem(p,0,0).y)
        let ring=findChild(p,"cpuRing"); compare(ring.width,90); compare(ring.segmentCount,24); compare(ring.startAngle,-225); compare(ring.sweepAngle,270)
    }
    function test_ring_levels_and_interrupt() {
        let s=createTemporaryObject(factory,test), p=open(s), ring=findChild(p,"cpuRing")
        for(let v of [0,25,50,60,75,90,100,-10,150]) {s.usageState.cpu={name:"Demo CPU",usage:v,temp:"0°C",speed:"0 GHz",cores:"8"}; wait(10); compare(ring.activeSegments,Math.round(Math.max(0,Math.min(100,v))*24/100)); let seg=findChild(p,"cpuSegment-0"); compare(seg.lit,v>0?1:0)}
        s.usageState.cpu={name:"Demo",usage:100,temp:"",speed:"",cores:""}; let last=findChild(p,"cpuSegment-23"); verify(last.segmentColor.r > findChild(p,"cpuSegment-0").segmentColor.r)
        s.animationsEnabled=true; s.usageState.cpu={name:"Demo",usage:20,temp:"",speed:"",cores:""}; wait(40); s.usageState.cpu={name:"Demo",usage:80,temp:"",speed:"",cores:""}; wait(40); s.animationsEnabled=false
        s.usageState.cpu={name:"Demo",usage:30,temp:"",speed:"",cores:""}; wait(30); compare(ring.activeSegments,7); compare(findChild(p,"cpuSegment-6").lit,1); compare(findChild(p,"cpuSegment-7").lit,0)
    }
    function test_devices_and_modes() {
        let s=createTemporaryObject(factory,test), p=open(s); wait(80); let storage=findChild(p,"storageCard"), gpu=findChild(p,"gpuCard")
        verify(findChild(storage,"storageSelector").visible); verify(findChild(gpu,"gpuSelector").visible)
        p.diskIndex=1; compare(p.disk.name,"Demo Archive"); p.gpuIndex=1; compare(p.gpu.name,"Workshop GPU"); compare(p.gpu.vram,"None")
        s.usageState.disks=[]; compare(p.diskIndex,0); verify(p.disk===null); s.usageState.disks=[{name:"Demo",usage:10,usedGib:1,totalGib:10,mount:"/"}]; verify(!findChild(storage,"storageSelector").visible)
        let cpu=findChild(p,"cpuCard"), withGpuWidth=cpu.width; s.usageState.hasGpu=false; verify(!gpu.visible); wait(30); verify(cpu.width>withGpuWidth); s.usageState.gpus=[]; compare(p.gpuIndex,0); s.usageState.gpus=[{name:"Demo",usage:50,temp:"0°C",vram:"None"}]; s.usageState.hasGpu=true; verify(gpu.visible)
        s.requestNamedPanel("systemUsage"); tryVerify(()=>s.centerPill.activeItem===null); s.singlePill=true; p=open(s); compare(s.centerPill.width,682)
    }
    function test_selector_keyboard_and_animation() {
        let s=createTemporaryObject(factory,test), p=open(s); wait(100); let selector=findChild(p,"storageSelector")
        const chevron = findChild(selector, "storageSelectorChevron")
        compare(chevron.width, 13)
        compare(chevron.rotation, 0)
        selector.forceActiveFocus(); keyClick(Qt.Key_Space); tryVerify(()=>selector.popup.visible)
        compare(chevron.rotation, 180)
        keyClick(Qt.Key_Down); keyClick(Qt.Key_Return); tryVerify(()=>p.diskIndex===1); compare(p.disk.name,"Demo Archive")
        compare(chevron.rotation, 0)
        let gpuSelector=findChild(p,"gpuSelector"); gpuSelector.forceActiveFocus(); keyClick(Qt.Key_Space); tryVerify(()=>gpuSelector.popup.visible); keyClick(Qt.Key_Down); keyClick(Qt.Key_Return); tryVerify(()=>p.gpuIndex===1); compare(p.gpu.name,"Workshop GPU"); verify(!findChild(p,"gpuMetric-vram").visible)
        let ring=findChild(p,"cpuRing"); s.animationsEnabled=true; s.usageState.cpu={name:"Demo",usage:0,temp:"",speed:"",cores:""}; wait(480); compare(findChild(p,"cpuSegment-0").lit,0)
        s.usageState.cpu={name:"Demo",usage:100,temp:"",speed:"",cores:""}; wait(500); compare(ring.activeSegments,24); compare(findChild(p,"cpuSegment-23").lit,1)
        s.usageState.cpu={name:"Demo",usage:25,temp:"",speed:"",cores:""}; wait(500); compare(ring.activeSegments,6); compare(findChild(p,"cpuSegment-23").lit,0)
    }
    function test_window_f6() {
        let comp=Qt.createComponent("../../experiments/visual/preview/main.qml"); compare(comp.status,Component.Ready); let w=comp.createObject(test); w.requestActivate(); wait(80); let s=findChild(w,"previewScene"); s.animationsEnabled=false; s.forceActiveFocus(); keyClick(Qt.Key_F6); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="systemUsage"); compare(s.centerPill.width,682); w.destroy()
    }
    function test_selector_popup_rows_and_model_shrink() {
        const scene = createTemporaryObject(factory, test)
        const panel = open(scene)
        const selector = findChild(panel, "storageSelector")
        selector.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryVerify(() => selector.popup.visible)
        const list = selector.popup.contentItem
        tryVerify(() => list.itemAtIndex(1) !== null)
        const row = list.itemAtIndex(1)
        compare(row.width, list.width)
        compare(row.height, 32)
        compare(selector.background.border.color, "#a77ef5")
        compare(selector.popup.padding, 8)
        compare(selector.popup.background.radius, 12)

        scene.usageState.disks = [scene.usageState.disks[0]]
        verify(!selector.visible)
        tryVerify(() => !selector.popup.visible)
        compare(panel.diskIndex, 0)
    }
    function test_render() {
        let s=createTemporaryObject(factory,test), p=open(s); wait(120); let img=grabImage(s), count=0
        for(let y=30;y<330;y+=3) for(let x=300;x<980;x+=3) {let px=img.pixel(x,y); if(px.r>0.35 && px.b>0.4) count++} verify(count>100,"cards and rings must visibly render")
        const signatures = new Set()
        for (const kind of ["storage", "memory", "cpu", "gpu"]) {
            const icon = findChild(p, kind + "DeviceIcon")
            compare(icon.width, 14)
            compare(icon.height, 14)
            const position = icon.mapToItem(s, 0, 0)
            let signature = ""
            let painted = 0
            for (let y = 0; y < 14; ++y) {
                for (let x = 0; x < 14; ++x) {
                    const ink = img.pixel(Math.round(position.x) + x, Math.round(position.y) + y).b > 0.6
                    signature += ink ? "1" : "0"
                    painted += Number(ink)
                }
            }
            verify(painted > 12, kind + " icon must render")
            signatures.add(signature)
        }
        compare(signatures.size, 4)
    }
}
