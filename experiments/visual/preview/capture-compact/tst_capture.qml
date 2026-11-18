import QtQuick
import QtTest
import ".." as P
TestCase {
    id:test; name:"CompactCapture"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { animationsEnabled:false; focus:true } }
    function save(name,w,panel,single,last) {
        let s=createTemporaryObject(factory,test,{width:w,height:720,singlePill:single}); mouseMove(s,1,700); s.requestNamedPanel(panel)
        tryVerify(()=>s.centerPill.activeItem!==null); let item=s.centerPill.activeItem; wait(120)
        if(last) { item.select(7); wait(80); compare(item.selectedIndex,7) }
        verify(s.centerPill.x>=16 && s.centerPill.x+s.centerPill.width<=w-16)
        let image=grabImage(s); compare(image.width,w); compare(image.height,720)
        image.save("experiments/visual/preview/references/stage33-"+name+".png"); s.destroy()
    }
    function test_calendar(){save("calendar-320",320,"calendar",false,false)}
    function test_wallpaper(){save("wallpaper-320",320,"wallpaper",false,false)}
    function test_selected(){save("wallpaper-last-320",320,"wallpaper",false,true)}
    function test_intermediate(){save("wallpaper-640",640,"wallpaper",false,false)}
    function test_single(){save("wallpaper-single-320",320,"wallpaper",true,false)}
}
