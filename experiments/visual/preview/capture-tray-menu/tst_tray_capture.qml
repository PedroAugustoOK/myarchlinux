import QtQuick
import QtTest
import ".." as P
TestCase {
    id:test; name:"TrayMenuCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    Component { id:viewportFactory; Item { clip:true } }
    function save(name,variant,single) {
        let s=createTemporaryObject(factory,test); s.singlePill=single; mouseMove(s,5,700)
        if(variant==="long") {let items=[]; for(let i=0;i<22;i++) items.push({id:"item"+i,text:"A long synthetic option "+i+" for truncation",enabled:true}); s.trayApplications=[{id:"long",title:"Long menu demo",children:items}]}
        let id=variant==="second" ? "systemTray_1" : variant==="empty" ? "systemTray_2" : "systemTray_0"; s.requestNamedPanel(id); tryVerify(()=>s.centerPill.activeItem && s.centerPill.activeItem.objectName==="trayMenu"); let p=s.centerPill.activeItem
        if(variant==="sub" || variant==="deep") p.activate(p.displayedItems.findIndex(n=>n.id==="output"))
        if(variant==="deep") p.activate(p.displayedItems.findIndex(n=>n.id==="advanced"))
        wait(100); if(variant==="hover") {let item=findChild(p,"trayItem-output"); mouseMove(item,40,16); verify(item.isHovered)}
        if(variant==="long") {let scroll=findChild(p,"trayScroll"); verify(scroll.contentHeight>scroll.height); scroll.contentItem.contentY=scroll.contentHeight-scroll.height; wait(40)}
        tryVerify(()=>p.parent.opacity===1,2000); compare(p.contentSlideX,0); compare(p.contentOpacity,1)
        verify(p.width>=220 && p.width<=340 && p.height>=120 && p.height<=380); compare(s.centerPill.width,p.implicitWidth+32); compare(s.centerPill.height,p.implicitHeight+32)
        let img=grabImage(s), positive=0; for(let y=20;y<450;y+=3) for(let x=440;x<840;x+=3){let px=img.pixel(x,y); if(px.r>0.35 || px.b>0.45) positive++} verify(positive>15)
        img.save("experiments/visual/preview/references/tray-menu-"+name+".png")
        if(name==="root" || name==="deep" || name==="long") {
            let pos=s.centerPill.mapToItem(s,0,0), v=createTemporaryObject(viewportFactory,test,{width:Math.ceil(s.centerPill.width)+16,height:Math.ceil(s.centerPill.height)+16})
            s.parent=v; s.x=-(Math.floor(pos.x)-8); s.y=-(Math.floor(pos.y)-8); wait(40); let detail=grabImage(v); compare(detail.width,v.width); compare(detail.height,v.height); detail.save("experiments/visual/preview/references/detail-tray-menu-"+name+".png")
        }
    }
    function test_root(){save("root","",false)}
    function test_sub(){save("submenu","sub",false)}
    function test_deep(){save("deep","deep",false)}
    function test_hover(){save("hover","hover",false)}
    function test_long(){save("long","long",false)}
    function test_empty(){save("empty","empty",false)}
    function test_second(){save("second","second",false)}
    function test_single(){save("single","",true)}
}
