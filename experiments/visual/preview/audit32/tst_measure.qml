import QtQuick
import QtTest
import ".." as P

TestCase {
    id: test
    name: "Stage32GeometryAudit"
    width: 1920; height: 1080; visible: true; when: windowShown
    Component { id: factory; P.PreviewScene { animationsEnabled:false; focus:true } }
    Text { id: fontProbe; text:"Geist metric probe"; font.family:"Geist"; font.pixelSize:12; visible:false }
    function test_geometry() {
        console.log("AUDIT_FONT requested="+fontProbe.font.family+" resolved="+fontProbe.fontInfo.family)
        for (let w of [320,640,1024,1280,1920]) {
            let h=w===1024 ? 768 : w===1920 ? 1080 : 720
            for(let panel of ["calendar","wallpaper"]) {
                let s=createTemporaryObject(factory,test,{width:w,height:h}); s.requestNamedPanel(panel)
                tryVerify(()=>s.centerPill.activeItem!==null); wait(30)
                let pill=s.centerPill, pos=pill.mapToItem(s,0,0), left=Math.max(0,-pos.x), right=Math.max(0,pos.x+pill.width-w)
                console.log("AUDIT_GEOMETRY viewport="+w+"x"+h+" panel="+panel+" x="+pos.x+" width="+pill.width+" height="+pill.height+" outsideLeft="+left+" outsideRight="+right)
                if(w===320 && panel==="wallpaper") {
                    let shot=grabImage(s); compare(shot.width,320); compare(shot.height,720)
                    shot.save("experiments/visual/preview/references/stage32-wallpaper-compact.png")
                }
                s.destroy()
            }
        }
    }
}
