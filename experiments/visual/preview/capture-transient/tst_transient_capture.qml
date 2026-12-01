import QtQuick
import QtTest
import ".." as P
TestCase {
    id: test; name: "TransientCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id: factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    Component { id: viewportFactory; Item { clip:true } }
    function checkMutedLabel(scene, overlay, image, objectName) {
        const label = findChild(overlay, objectName)
        verify(label !== null && label.visible)
        const position = label.mapToItem(scene, 0, 0)
        const x = Math.round(position.x)
        const y = Math.round(position.y)
        const background = image.pixel(x - 2, y + Math.floor(label.height / 2))
        let ink = 0
        for (let row = 0; row < Math.ceil(label.paintedHeight); ++row)
            for (let column = 0; column < Math.ceil(label.paintedWidth); ++column)
                if (image.pixel(x + column, y + row).r > background.r + 0.12)
                    ++ink
        verify(ink > 12, "muted OSD label must render above the capsule background")
    }
    function capture(name,kind,single,hover) {
        let scene=createTemporaryObject(factory,test); scene.singlePill=single; mouseMove(scene,5,700)
        let t=scene.transientState
        if (kind==="short") t.showNotification("Example App","New message","A short synthetic notification.",false,5000)
        else if (kind==="long") t.showNotification("Example App","Longer notification","This synthetic message wraps across two lines so the capsule can demonstrate content-dependent height.",false,5000)
        else if (kind==="critical") t.showNotification("Example App","Critical alert","This fictional alert remains until dismissed.",true)
        else if (kind==="replacement") { t.showNotification("Example App","First message","Old synthetic content",false,5000); t.showNotification("Example App","Second message","The new content replaces the old.",false,5000) }
        else if (kind==="volume") t.showOsd("Volume","70%",0.7,false,true,"♫",5000)
        else if (kind==="muted") t.showOsd("Volume","Muted",0,true,true,"♫",5000)
        else if (kind==="microphone") t.showOsd("Microphone","40%",0.4,false,true,"♩",5000)
        else if (kind==="brightness") t.showOsd("Brightness","100%",1,false,true,"☼",5000)
        else if (kind==="caps") t.showOsd("Caps Lock","Enabled",1,false,false,"⇧",5000)
        else t.showOsd("Touchpad","Disabled",0,true,false,"◉",5000)
        wait(120)
        if (hover) { let m=findChild(t,"notificationMouse"); mouseMove(m,m.width/2,m.height/2); wait(30); verify(t.hover) }
        if (t.notificationActive) { compare(scene.centerPill.width,380); verify(t.notificationOpacity>0.9 && t.notificationHeight>=36) }
        else { verify(t.osdActive && t.osdOpacity>0.9); if (t.showProgress) compare(scene.centerPill.width,260) }
        let image=grabImage(scene); compare(image.width,1280); compare(image.height,720)
        let colored=0, x0=Math.max(0,Math.floor(scene.centerPill.x)), x1=Math.min(1280,Math.ceil(scene.centerPill.x+scene.centerPill.width))
        for(let y=12;y<Math.min(150,12+scene.centerPill.height);y+=2) for(let x=x0;x<x1;x+=2) { let p=image.pixel(x,y); if(p.b>p.g+0.07 || p.r>0.45) colored++ }
        if (kind === "muted" || kind === "touchpad")
            checkMutedLabel(scene, t, image, kind === "muted" ? "osdValue" : "osdBadgeText")
        else
            verify(colored>8,"synthetic transient must visibly render")
        console.log("TRANSIENT_CAPTURE",name,"width",scene.centerPill.width,"height",scene.centerPill.height,"font",scene.clock.resolvedFontFamily)
        image.save("experiments/visual/preview/references/"+name+".png")
        if (["notification-short","notification-long","notification-critical","notification-replacement","osd-volume","osd-caps"].indexOf(name)>=0) {
            // Crop by rendering an unscaled viewport of the actual scene.  The
            // margin includes the capsule's Translate and the lower timer bar.
            let pos=scene.centerPill.mapToItem(scene,0,0)
            let cropX=Math.floor(pos.x)-8, cropY=Math.floor(pos.y)-8
            let viewport=createTemporaryObject(viewportFactory,test,{width:Math.ceil(scene.centerPill.width)+16,height:Math.ceil(scene.centerPill.height)+16})
            scene.parent=viewport; scene.x=-cropX; scene.y=-cropY; wait(40)
            let detail=grabImage(viewport), visiblePixels=0, backdropPixels=0
            compare(detail.width,viewport.width); compare(detail.height,viewport.height)
            for(let y=0;y<detail.height;y++) for(let x=0;x<detail.width;x++) {
                let pixel=detail.pixel(x,y)
                if(pixel.a>0.9 && pixel.r<0.1) backdropPixels++
                if(pixel.a>0.1 && (pixel.r>0.35 || pixel.b>pixel.g+0.07)) visiblePixels++
            }
            verify(backdropPixels>100 && visiblePixels>10,"detail must contain surface and visible content")
            if (name.indexOf("notification-")===0) {
                let bar=findChild(t,"notificationTimerFill"), point=bar.mapToItem(viewport,Math.min(bar.width/2,20),bar.height/2)
                let ink=detail.pixel(Math.floor(point.x),Math.floor(point.y))
                verify(ink && ink.b>ink.g+0.1 && ink.b>0.4,"timer bar must remain inside detail frame")
            }
            console.log("DETAIL_CAPTURE",name,"width",detail.width,"height",detail.height)
            detail.save("experiments/visual/preview/references/detail-"+name+".png")
        }
        t.clear()
    }
    function test_notification_transition() {
        let scene=createTemporaryObject(factory,test); scene.animationsEnabled=true; mouseMove(scene,5,700)
        let t=scene.transientState; t.showNotification("Example App","First","Synthetic first item",true)
        tryCompare(scene.centerPill,"notifProgress",1,1000)
        t.showNotification("Example App","Second","Synthetic second item",true); wait(60)
        let a=findChild(t,"notificationSlotA"), b=findChild(t,"notificationSlotB")
        verify(a.opacity>0 && a.opacity<1 && b.opacity>0 && b.opacity<1)
        let image=grabImage(scene); compare(image.width,1280); compare(image.height,720)
        let visible=0
        for(let y=12;y<Math.min(120,12+scene.centerPill.height);y+=2) for(let x=Math.max(0,Math.floor(scene.centerPill.x));x<Math.min(1280,scene.centerPill.x+scene.centerPill.width);x+=2) { let p=image.pixel(x,y); if(p.b>p.g+0.07 || p.r>0.45) visible++ }
        verify(visible>8,"intermediate frame must contain visible content")
        image.save("experiments/visual/preview/references/notification-transition.png"); t.clear()
    }
    function test_notification_short() { capture("notification-short","short",false,false) }
    function test_notification_long() { capture("notification-long","long",false,false) }
    function test_notification_critical() { capture("notification-critical","critical",false,false) }
    function test_notification_replacement() { capture("notification-replacement","replacement",false,false) }
    function test_notification_hover() { capture("notification-hover","short",false,true) }
    function test_notification_single() { capture("notification-single","short",true,false) }
    function test_osd_volume() { capture("osd-volume","volume",false,false) }
    function test_osd_muted() { capture("osd-muted","muted",false,false) }
    function test_osd_microphone() { capture("osd-microphone","microphone",false,false) }
    function test_osd_brightness() { capture("osd-brightness","brightness",false,false) }
    function test_osd_caps() { capture("osd-caps","caps",false,false) }
    function test_osd_touchpad() { capture("osd-touchpad","touchpad",false,false) }
    function test_osd_single() { capture("osd-single","volume",true,false) }
}
