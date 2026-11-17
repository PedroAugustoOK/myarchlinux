import QtQuick
import QtTest
import ".." as P
TestCase {
    id:test; name:"NotificationCenterCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    Component { id:viewportFactory; Item { clip:true } }
    function save(name,variant) {
        let s=createTemporaryObject(factory,test); if(variant==="single") s.singlePill=true
        if(variant==="empty") s.notificationHistory.history=[]
        s.requestNamedPanel("notificationsCenter"); tryVerify(()=>s.centerPill.activeItem!==null); let c=s.centerPill.activeItem
        if(variant==="expanded") c.toggleGroup("example mail")
        if(variant==="mute") s.notificationHistory.dnd=true
        wait(120); compare(s.centerPill.width,432); compare(s.centerPill.height,482)
        let img=grabImage(s), colored=0
        for(let y=32;y<490;y+=4) for(let x=430;x<850;x+=4) {let p=img.pixel(x,y); if(p.r>0.4 || p.b>0.45) colored++}
        verify(colored>15,"capture must contain rendered controls and text"); img.save("experiments/visual/preview/references/history-center-"+name+".png")
        if(name==="groups" || name==="expanded" || name==="empty") {
            let pos=s.centerPill.mapToItem(s,0,0), view=createTemporaryObject(viewportFactory,test,{width:448,height:498})
            s.parent=view; s.x=-(Math.floor(pos.x)-8); s.y=-(Math.floor(pos.y)-8); wait(40)
            let detail=grabImage(view); compare(detail.width,448); compare(detail.height,498)
            detail.save("experiments/visual/preview/references/detail-history-center-"+name+".png")
        }
    }
    function test_empty(){ save("empty","empty") }
    function test_groups(){ save("groups","") }
    function test_expanded(){ save("expanded","expanded") }
    function test_mute(){ save("mute","mute") }
    function test_single(){ save("single","single") }
}
