import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
import "../../experiments/visual/adapted" as Visual

TestCase {
    id: test
    name: "NotificationGeometry"
    width: 1280; height: 720; visible: true; when: windowShown
    Component { id: sceneFactory; P.PreviewScene { width: 1280; height: 720; animationsEnabled: false } }
    Component { id: bodyFactory; Visual.NotificationBody { width: 356; height: 8; clip: true; notifData: ({app:"Example App",title:"Title",body:"Two lines of test text for a constrained visual fixture."}) } }
    // All bounds are mapped into the same ancestor. Half a logical pixel allows
    // subpixel rounding; paintedHeight checks the actual Qt text, not string length.
    function textFits(body) {
        for (let name of ["notificationApp", "notificationTitle", "notificationMessage"]) {
            let text=findChild(body,name)
            if (!text || !text.visible) continue
            let p=text.mapToItem(body,0,0)
            if (p.x < -0.5 || p.y < -0.5 || p.x+text.width > body.width+0.5 ||
                p.y+text.paintedHeight > body.height+0.5 || text.paintedHeight > text.height+0.5) return false
        }
        return true
    }
    function checkBounds(scene) {
        let t=scene.transientState, layer=findChild(t,"notificationLayer"), track=findChild(t,"notificationTimerTrack")
        let body=findChild(t,t.slotBActive ? "notificationSlotB" : "notificationSlotA")
        verify(layer!==null && track!==null && body!==null && textFits(body),"rendered text must fit its body")
        let icon=findChild(body,"notificationIcon"), ip=icon.mapToItem(body,0,0)
        verify(ip.x>=-0.5 && ip.y>=-0.5 && ip.x+icon.width<=body.width+0.5 && ip.y+icon.height<=body.height+0.5,"icon must fit")
        compare(icon.width, 16)
        compare(icon.height, 16)
        compare(ip.y, 2)
        let trackY=track.mapToItem(layer,0,0).y
        for(let name of ["notificationApp","notificationTitle","notificationMessage"]) {
            let text=findChild(body,name); if (!text.visible) continue
            let p=text.mapToItem(layer,0,0)
            verify(p.y>=-0.5 && p.y+text.paintedHeight<=trackY+0.5,"text must stay above timer track")
        }
        compare(scene.centerPill.width,380); compare(scene.centerPill.radius,20)
        compare(scene.centerPill.height,t.notificationHeight)
        return body
    }
    function test_bounds_and_text_limits() {
        let scene=createTemporaryObject(sceneFactory,test); mouseMove(scene,5,700); let t=scene.transientState
        let cases=[
            ["Short","A short synthetic notification.",false],
            ["Long","This synthetic message wraps across two lines so the capsule can demonstrate content-dependent height.",false],
            ["Critical alert","This fictional alert remains until dismissed.",true],
            ["Title only","",false],
            ["A very long notification title that must be elided rather than occupy more than one visible line in the compact surface","Body text.",false],
            ["Overflow","A deliberately lengthy synthetic message that exceeds two lines and must be truncated safely. This extra content continues well beyond the available visual area and must not overlap the progress track.",false]
        ]
        let shortHeight=0, longHeight=0
        for (let i=0;i<cases.length;i++) {
            t.clear(); t.showNotification("Example App",cases[i][0],cases[i][1],cases[i][2]); wait(80)
            let body=checkBounds(scene), title=findChild(body,"notificationTitle"), msg=findChild(body,"notificationMessage")
            verify(title.lineCount<=1); if (msg.visible) verify(msg.lineCount<=2)
            if (i===0) shortHeight=scene.centerPill.height
            if (i===1) { longHeight=scene.centerPill.height; compare(msg.lineCount,2) }
            if (i===3) verify(!msg.visible)
            if (i===4) verify(title.truncated,"long title must elide")
            if (i===5) verify(msg.truncated,"overflowing body must elide")
        }
        verify(longHeight>shortHeight,"two lines must require more vertical space")
        let body=checkBounds(scene); body.fontFamily="Noto Sans"; wait(100)
        compare(findChild(body,"notificationTitle").fontInfo.family,"Noto Sans"); checkBounds(scene)
        t.clear(); scene.singlePill=true; t.showNotification("Example App","Single","Synthetic body",true); wait(80); checkBounds(scene)
        t.clear()
    }
    function test_detector_rejects_undersized_fixture() {
        let body=createTemporaryObject(bodyFactory,test); verify(body!==null); wait(80)
        verify(!textFits(body),"detector must reject intentionally clipped content")
        body.height=body.implicitHeight+4; wait(80)
        verify(textFits(body),"same content must fit after restoring its measured height")
    }

    function test_urgency_markers_render_distinct_shapes() {
        const scene = createTemporaryObject(sceneFactory, test)
        const overlay = scene.transientState
        const shapes = []
        for (const critical of [false, true]) {
            overlay.showNotification("Example App", "Notice", "Fixed synthetic message.", critical)
            const body = checkBounds(scene)
            const icon = findChild(body, "notificationIcon")
            compare(icon.critical, critical)
            const position = icon.mapToItem(scene, 0, 0)
            let shape
            tryVerify(() => {
                const frame = grabImage(scene)
                shape = ""
                let ink = 0
                for (let y = 0; y < 16; ++y) {
                    for (let x = 0; x < 16; ++x) {
                        const pixel = frame.pixel(Math.round(position.x) + x, Math.round(position.y) + y)
                        const accent = pixel.b > 0.6
                        shape += accent ? "1" : "0"
                        ink += Number(accent)
                    }
                }
                return ink > 12
            })
            shapes.push(shape)
        }
        verify(shapes[0] !== shapes[1])
    }
    function test_notification_dashboard_priority_and_return() {
        let scene=createTemporaryObject(sceneFactory,test); scene.singlePill=true; mouseMove(scene,5,700)
        let t=scene.transientState; t.showNotification("Example App","Message","A synthetic notification.",true); wait(60)
        scene.openPanel(); tryVerify(function(){return scene.centerPill.activeItem!==null})
        compare(scene.controller.effectivePanel,"dashboard"); compare(t.notificationOpacity,0)
        scene.closePanel(); tryVerify(function(){return scene.centerPill.activeItem===null}); verify(t.notificationOpacity>0.9)
        t.dismissNotification(); wait(30); compare(scene.centerPill.idleOpacity,1)
    }

    function test_synthetic_artwork_replacement_data() {
        return [{ tag: "wide", width: 1280 }, { tag: "compact", width: 320 }]
    }

    function test_synthetic_artwork_replacement(data) {
        const scene = createTemporaryObject(sceneFactory, test, { width: data.width })
        const overlay = scene.transientState
        scene.showSyntheticNotification()
        let active = findChild(overlay, "notificationSlotA")
        verify(findChild(active, "notificationIcon").visible)

        scene.showSecondNotification()
        active = findChild(overlay, "notificationSlotB")
        const art = findChild(active, "notificationArtwork")
        const fallback = findChild(active, "notificationArtworkFallback")
        const image = findChild(active, "notificationArtworkImage")
        const message = findChild(active, "notificationMessage")
        tryCompare(art, "width", 42)
        compare(art.height, 42)
        verify(art.visible && fallback.visible && !findChild(active, "notificationIcon").visible)
        compare(image.source.toString(), "")
        compare(image.status, Image.Null)
        const artworkSample = art.mapToItem(scene, 10, 21)
        tryVerify(() => grabImage(scene).pixel(Math.round(artworkSample.x),
                                              Math.round(artworkSample.y)).b > 0.3)
        tryCompare(message, "lineCount", 2)
        verify(textFits(active))
        const artRight = art.mapToItem(active, art.width, 0).x
        verify(message.mapToItem(active, 0, 0).x >= artRight + 11.5)
        const layer = findChild(overlay, "notificationLayer")
        const track = findChild(layer, "notificationTimerTrack")
        verify(message.mapToItem(layer, 0, 0).y + message.paintedHeight <= track.y + 0.5)
        compare(scene.centerPill.width, Math.min(380, data.width - 32))

        scene.showCriticalNotification()
        active = findChild(overlay, "notificationSlotA")
        verify(!findChild(active, "notificationArtwork").active)
        const urgency = findChild(active, "notificationIcon")
        verify(urgency.visible && urgency.critical)
        compare(urgency.width, 16)
    }

    function test_replacement_during_entry() {
        let scene=createTemporaryObject(sceneFactory,test); scene.animationsEnabled=true; mouseMove(scene,5,700)
        let t=scene.transientState; t.showNotification("Example App","Short","One line.",true); wait(60)
        t.showNotification("Example App","Long","A synthetic message that wraps onto two lines to exercise content sizing while the capsule is opening.",true)
        tryCompare(scene.centerPill,"notifProgress",1,1000); wait(400); checkBounds(scene)
        t.dismissNotification(); wait(40); t.showNotification("Example App","Latest","Fresh state.",true); wait(400)
        verify(t.notificationActive && !t.removing); checkBounds(scene); t.clear()
    }
    function test_replacement_uses_active_slot_height() {
        let scene=createTemporaryObject(sceneFactory,test); mouseMove(scene,5,700); let t=scene.transientState
        t.showNotification("Example App","Short","One line.",true); wait(60); let h1=scene.centerPill.height; checkBounds(scene)
        t.showNotification("Example App","Long","A synthetic message that wraps onto two lines to validate the measured content and replacement geometry.",true); wait(80); let h2=scene.centerPill.height; checkBounds(scene)
        verify(h2>h1); t.showNotification("Example App","Critical","Critical alert.",true); wait(60); checkBounds(scene)
        t.showNotification("Example App","Short","One line.",true); wait(60); compare(scene.centerPill.height,h1); checkBounds(scene)
        t.dismissNotification(); wait(40); compare(scene.centerPill.height,36)
    }
}
