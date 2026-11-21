import QtQuick
import QtTest
import ".." as P
TestCase {
    id:test; name:"Stage34Capture"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { animationsEnabled:false } }
    function save(name,w,panel,single,playing,scrolled) {
        let s=createTemporaryObject(factory,test,{width:w,height:720,singlePill:single}); mouseMove(s,1,700)
        if(playing) {s.mediaMode=2; s.rightMode="music"}
        s.requestNamedPanel(panel); let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); wait(150)
        if(scrolled) {let d=pill.activeItem; d.contentY=d.contentHeight-d.height; wait(40); verify(d.contentY>0)}
        if(panel==="controlCenter") {let v=pill.activeItem; v.contentX=v.contentWidth-v.width; wait(40); verify(v.contentX>0)}
        let img=grabImage(s); compare(img.width,w); compare(img.height,720); img.save("experiments/visual/preview/references/stage34-"+name+".png"); s.destroy()
    }
    function test_dashboard(){save("dashboard-320",320,"dashboard",false,false,false)}
    function test_dashboard_scroll(){save("dashboard-scroll-320",320,"dashboard",false,false,true)}
    function test_dashboard_640(){save("dashboard-640",640,"dashboard",false,false,false)}
    function test_music(){save("music-320",320,"music",false,false,false)}
    function test_music_playing(){save("music-playing-320",320,"music",false,true,false)}
    function test_usage(){save("usage-320",320,"systemUsage",false,false,false)}
    function test_usage_640(){save("usage-640",640,"systemUsage",false,false,false)}
    function test_music_single(){save("music-single-320",320,"music",true,false,false)}
    function test_usage_single(){save("usage-single-320",320,"systemUsage",true,false,false)}
    function test_control_scrolled() {save("control-scroll-320",320,"controlCenter",false,false,false)}
    function test_osd() {
        let s=createTemporaryObject(factory,test,{width:320,height:720}); s.transientState.showOsd("Volume","70%",0.7,false,true,"♫",1000); wait(100)
        let img=grabImage(s); img.save("experiments/visual/preview/references/stage34-osd-320.png"); s.destroy()
    }
    function test_notification_short() {
        let s=createTemporaryObject(factory,test,{width:320,height:720}); s.transientState.showNotification("Demo App","Short","A short synthetic message.",false,5000); wait(120)
        grabImage(s).save("experiments/visual/preview/references/stage34-notification-short-320.png"); s.destroy()
    }
    function test_notification() {
        let s=createTemporaryObject(factory,test,{width:320,height:720}); s.transientState.showNotification("Demo App","Example","A synthetic notification with a body that wraps safely within the compact width.",true); wait(120)
        let img=grabImage(s); img.save("experiments/visual/preview/references/stage34-notification-320.png"); s.destroy()
    }
}
