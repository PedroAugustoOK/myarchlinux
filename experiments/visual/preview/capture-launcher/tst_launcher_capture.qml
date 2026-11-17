import QtQuick
import QtTest
import ".." as P
TestCase {
    id:test; name:"LauncherCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    Component { id:viewportFactory; Item { clip:true } }
    function save(name,query,single,expanded) {
        let s=createTemporaryObject(factory,test); s.singlePill=single; s.requestNamedPanel("launcher"); tryVerify(()=>s.centerPill.activeItem!==null)
        let l=s.centerPill.activeItem; l.query=query; if(expanded) { l.expandedIndex=0; l.actionIndex=0 }
        wait(120); let img=grabImage(s), count=0; for(let y=30;y<600;y+=4) for(let x=300;x<980;x+=4) { let p=img.pixel(x,y); if(p.r>0.4||p.b>0.45) count++ }
        verify(count>15,"visible rendered launcher"); img.save("experiments/visual/preview/references/launcher-"+name+".png")
        if(name==="default" || name==="actions" || name==="empty") {
            let pos=s.centerPill.mapToItem(s,0,0), v=createTemporaryObject(viewportFactory,test,{width:Math.ceil(s.centerPill.width)+16,height:Math.ceil(s.centerPill.height)+16})
            s.parent=v; s.x=-(Math.floor(pos.x)-8); s.y=-(Math.floor(pos.y)-8); wait(40)
            let detail=grabImage(v); compare(detail.width,v.width); compare(detail.height,v.height); detail.save("experiments/visual/preview/references/detail-launcher-"+name+".png")
        }
    }
    function test_default(){ save("default","",false,false) }
    function test_search(){ save("search","studio",false,false) }
    function test_empty(){ save("empty","no example matches",false,false) }
    function test_actions(){ save("actions","",false,true) }
    function test_command(){ save("command","> settings",false,false) }
    function test_web(){ save("web","g qml tutorial",false,false) }
    function test_calculator(){ save("calculator","12 + 8",false,false) }
    function test_single(){ save("single","",true,false) }
}
