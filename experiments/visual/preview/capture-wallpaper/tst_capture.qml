import QtQuick
import QtTest
import ".." as P
TestCase {
    id:test; name:"WallpaperCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    Component { id:viewportFactory; Item { clip:true } }
    function save(name,mode) {
        let s=createTemporaryObject(factory,test); mouseMove(s,5,700); if(mode==="single") s.singlePill=true
        s.requestNamedPanel("wallpaper"); tryVerify(()=>s.centerPill.activeItem!==null); let p=s.centerPill.activeItem
        if(mode==="search") p.query="chromatic"
        if(mode==="empty") p.query="no matching synthetic name"
        if(mode==="library") s.wallpaperState.items=[]
        wait(250)
        if(mode==="scroll") {p.select(7); wait(100)}
        if(mode==="hover") {let card=findChild(p,"wallpaperCard-1"); mouseMove(card,120,80); tryVerify(()=>card.hovered); wait(30)}
        tryVerify(()=>p.parent.opacity===1,2000)
        // Static capture: retain input focus but suppress the blinking insertion cursor.
        tryVerify(()=>p.initialFocusItem.activeFocus,2000)
        p.initialFocusItem.cursorVisible=false; compare(p.initialFocusItem.cursorVisible,false)
        if(mode==="scroll") {compare(p.selectedIndex,7); compare(p.contentX,1024)}
        for(let i=0;i<p.results.length;i++) {
            let card=findChild(p,"wallpaperCard-"+i)
            if(card) {let img=findChild(card,"wallpaperSoftwareImage"); if(img && img.visible) tryCompare(img,"status",Image.Ready,2000)}
        }
        let image=grabImage(s); compare(image.width,1280); compare(image.height,720)
        image.save("experiments/visual/preview/references/wallpaper-"+name+".png")
        if(name==="initial" || name==="empty") {
            let pos=s.centerPill.mapToItem(s,0,0), v=createTemporaryObject(viewportFactory,test,{width:1056,height:264})
            s.parent=v; s.x=-(Math.floor(pos.x)-8); s.y=-(Math.floor(pos.y)-8); wait(40)
            grabImage(v).save("experiments/visual/preview/references/detail-wallpaper-"+name+".png")
        }
    }
    function test_initial(){save("initial","")}
    function test_search(){save("search","search")}
    function test_empty(){save("empty","empty")}
    function test_library(){save("library","library")}
    function test_scroll(){save("scroll","scroll")}
    function test_hover(){save("hover","hover")}
    function test_single(){save("single","single")}
}
