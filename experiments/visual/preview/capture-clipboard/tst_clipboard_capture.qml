import QtQuick
import QtTest
import ".." as P
TestCase {
    id:test; name:"ClipboardCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    Component { id:viewportFactory; Item { clip:true } }
    function save(name,query,single,variant) {
        let s=createTemporaryObject(factory,test); s.singlePill=single
        if(variant==="empty") s.clipboardHistory.history=[]
        if(variant==="text") s.clipboardHistory.history=s.clipboardHistory.history.filter(n=>!n.isImage)
        s.requestNamedPanel("clipboard"); tryVerify(()=>s.centerPill.activeItem!==null); let c=s.centerPill.activeItem; c.query=query
        if(variant==="image") c.selectedIndex=1
        wait(120); let img=grabImage(s), count=0; for(let y=30;y<600;y+=4) for(let x=300;x<980;x+=4){let p=img.pixel(x,y); if(p.r>0.4 || p.b>0.45) count++}
        verify(count>15,"clipboard must visibly render"); img.save("experiments/visual/preview/references/clipboard-"+name+".png")
        if(name==="mixed" || name==="image" || name==="empty") {
            let pos=s.centerPill.mapToItem(s,0,0), v=createTemporaryObject(viewportFactory,test,{width:Math.ceil(s.centerPill.width)+16,height:Math.ceil(s.centerPill.height)+16})
            s.parent=v; s.x=-(Math.floor(pos.x)-8); s.y=-(Math.floor(pos.y)-8); wait(40)
            let detail=grabImage(v); compare(detail.width,v.width); compare(detail.height,v.height); detail.save("experiments/visual/preview/references/detail-clipboard-"+name+".png")
        }
    }
    function test_mixed(){save("mixed","",false,"")}
    function test_text(){save("text","",false,"text")}
    function test_image(){save("image","",false,"image")}
    function test_search(){save("search","sample",false,"")}
    function test_no_results(){save("no-results","not present",false,"")}
    function test_empty(){save("empty","",false,"empty")}
    function test_single(){save("single","",true,"")}
}
