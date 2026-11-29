import QtQuick
import QtTest
import ".." as Preview
TestCase {
    id:test; name:"MusicTransportCapture40"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; Preview.PreviewScene { width:1280; height:720; animationsEnabled:false; rightMode:"music" } }
    function hasInk(item,scene,image,dark) {
        let p=item.mapToItem(scene,0,0)
        for(let y=0;y<item.height;y++) for(let x=0;x<item.width;x++) {
            let c=image.pixel(Math.floor(p.x+x),Math.floor(p.y+y))
            if(dark ? (c.r<0.12 && c.g<0.12 && c.b<0.12) : (c.r>0.5 && c.g>0.5 && c.b>0.5)) return true
        }
        return false
    }
    function save(name,mode,hover,shuffle,loop) {
        let scene=createTemporaryObject(factory,test); scene.mediaMode=mode; mouseMove(scene,5,700)
        scene.syntheticState.shuffle=!!shuffle; scene.syntheticState.loop=!!loop
        scene.requestNamedPanel("music"); tryVerify(()=>scene.rightPill.activeItem!==null)
        let panel=scene.rightPill.activeItem, play=findChild(panel,"music-play"), icon=findChild(panel,"musicIcon-play")
        let previous=findChild(panel,"musicIcon-previous"), next=findChild(panel,"musicIcon-next")
        tryVerify(()=>panel.parent.opacity===1,2000); tryVerify(()=>icon.available && previous.available && next.available)
        compare(icon.symbol,mode===2 ? "pause" : "play"); compare(play.enabled,mode!==0)
        let shuffleIcon=findChild(panel,"musicIcon-shuffle"), loopIcon=findChild(panel,"musicIcon-loop")
        compare(shuffleIcon.color,Qt.color(shuffle ? "#a77ef5" : "#d1d1d1"))
        compare(loopIcon.color,Qt.color(loop ? "#a77ef5" : "#d1d1d1"))
        tryVerify(()=>shuffleIcon.available && loopIcon.available)
        if(hover) {mouseMove(play,play.width/2,play.height/2); tryVerify(()=>play.containsMouse); compare(play.parent.scale,1.05)}
        tryVerify(()=>{let image=grabImage(scene); return hasInk(previous,scene,image,false) && hasInk(next,scene,image,false) && hasInk(icon,scene,image,true)},2000)
        let image=grabImage(scene); compare(image.width,1280); compare(image.height,720)
        image.save("experiments/visual/preview/references/"+(name.startsWith("stage41-") ? name : "stage40-"+name)+".png")
    }
    function test_play() { save("play",1,false) }
    function test_pause() { save("pause",2,false) }
    function test_hover() { save("hover",1,true) }
    function test_stage41_off() { save("stage41-off",1,false,false,false) }
    function test_stage41_shuffle() { save("stage41-shuffle",1,false,true,false) }
    function test_stage41_loop() { save("stage41-loop",1,false,false,true) }
    function test_stage41_both() { save("stage41-both",1,false,true,true) }
    function test_stage41_no_media() { save("stage41-no-media",0,false,false,false) }
    function test_disabled() { save("disabled",0,false) }
}
