import QtQuick
import QtQuick.Window
import QtTest
import "../../experiments/visual/preview" as Preview
import "../../experiments/visual/preview/panels" as Panels

TestCase {
    id: test
    name: "MusicTransportFidelity"
    width:1280; height:720; visible:true; when:windowShown
    Rectangle {
        id:surface; width:40; height:40; color:"white"
        Panels.MusicTransportIcon { id:sample; x:0; y:0; color:"#030107" }
    }
    Component { id:factory; Preview.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    function dark(image,x,y,limit) {
        let scale=sample.Window.window.devicePixelRatio, c=image.pixel(Math.floor(x*scale),Math.floor(y*scale))
        limit=limit || 0.4
        return c.r<limit && c.g<limit && c.b<limit
    }
    function test_shapes_and_negative_controls() {
        tryVerify(()=>sample.available); wait(40)
        compare(sample.width,16); compare(sample.height,16)
        let image=grabImage(surface); verify(dark(image,6,8)); verify(!dark(image,1,1))
        sample.symbol="pause"; wait(40); image=grabImage(surface)
        verify(dark(image,5,8) && dark(image,10,8)); verify(!dark(image,8,8),"pause bars must be separated")
        sample.symbol="previous"; wait(40); compare(sample.width,14); image=grabImage(surface)
        verify(dark(image,2,7) && dark(image,10,7)); verify(!dark(image,12,7))
        sample.symbol="next"; wait(40); image=grabImage(surface)
        verify(dark(image,11,7) && dark(image,4,7)); verify(!dark(image,1,7))
        sample.symbol="shuffle"; wait(40); compare(sample.width,12); image=grabImage(surface)
        verify(dark(image,2,3,0.65) && dark(image,9,9,0.65),"shuffle strokes must be visible")
        verify(!dark(image,14,6),"shuffle must not extend beyond its bounds")
        sample.symbol="loop"; wait(40); compare(sample.width,12); image=grabImage(surface)
        verify(dark(image,4,2,0.65) && dark(image,7,10,0.65),"loop strokes must be visible")
        verify(!dark(image,5,6),"loop must remain distinguishable from crossed shuffle")
        sample.color="#ff0000"; wait(40); image=grabImage(surface)
        let ratio=sample.Window.window.devicePixelRatio, red=image.pixel(Math.floor(4*ratio),Math.floor(2*ratio))
        verify(red.r>0.8 && red.g<0.5 && red.b<0.5,"loop must repaint after a color change")
        sample.color="#030107"
        sample.symbol="missing"; wait(40); image=grabImage(surface)
        verify(!dark(image,6,7),"unknown-symbol negative control must be empty")
        sample.symbol="play"; sample.color="#ff0000"; wait(40); image=grabImage(surface)
        let scale=sample.Window.window.devicePixelRatio, color=image.pixel(Math.floor(6*scale),Math.floor(8*scale))
        verify(color.r>0.8 && color.g<0.2 && color.b<0.2,"color must propagate")
        sample.color="#030107"
    }
    function test_routes_and_synthetic_actions() {
        for(let route of ["center","right","single"]) for(let width of [320,1280]) {
            let scene=createTemporaryObject(factory,test,{width:width,singlePill:route==="single"})
            scene.rightMode=route==="right" ? "music" : "control_center"; scene.mediaMode=1
            scene.requestNamedPanel("music")
            let pill=scene.targetPill(scene.controller.activeIslandTarget)
            tryVerify(()=>pill.activeItem!==null); let panel=pill.activeItem
            let play=findChild(panel,"music-play"), previous=findChild(panel,"music-previous"), next=findChild(panel,"music-next")
            let glyph=findChild(panel,"musicIcon-play"), back=findChild(panel,"musicIcon-previous"), forward=findChild(panel,"musicIcon-next")
            verify(play && previous && next && glyph && back && forward)
            compare(play.width,32); compare(previous.width,28); compare(next.width,28)
            compare(glyph.width,16); compare(back.width,14); compare(forward.width,14); compare(glyph.symbol,"play")
            for(let item of [glyph,back,forward]) {
                let pos=item.mapToItem(item.parent,0,0)
                verify(pos.x>=0 && pos.y>=0 && pos.x+item.width<=item.parent.width && pos.y+item.height<=item.parent.height)
            }
            mouseMove(play,play.width/2,play.height/2); wait(30); compare(play.parent.scale,1.05)
            mouseClick(play,play.width/2,play.height/2); compare(scene.mediaMode,2); compare(glyph.symbol,"pause")
            mouseClick(next,next.width/2,next.height/2); compare(scene.syntheticState.track,1)
            mouseClick(previous,previous.width/2,previous.height/2); compare(scene.syntheticState.track,0)
            let shuffle=findChild(panel,"music-shuffle"), loop=findChild(panel,"music-loop")
            let shuffleIcon=findChild(panel,"musicIcon-shuffle"), loopIcon=findChild(panel,"musicIcon-loop")
            compare(shuffleIcon.width,12); compare(loopIcon.width,12)
            compare(shuffleIcon.color,Qt.color("#d1d1d1")); compare(loopIcon.color,Qt.color("#d1d1d1"))
            mouseClick(shuffle,shuffle.width/2,shuffle.height/2)
            verify(scene.syntheticState.shuffle && !scene.syntheticState.loop)
            mouseClick(loop,loop.width/2,loop.height/2)
            verify(scene.syntheticState.shuffle && scene.syntheticState.loop)
            compare(shuffleIcon.color,Qt.color("#a77ef5")); compare(loopIcon.color,Qt.color("#a77ef5"))
            mouseClick(shuffle,shuffle.width/2,shuffle.height/2); mouseClick(loop,loop.width/2,loop.height/2)
            verify(!scene.syntheticState.shuffle && !scene.syntheticState.loop)
            compare(shuffleIcon.color,Qt.color("#d1d1d1")); compare(loopIcon.color,Qt.color("#d1d1d1"))
            scene.mediaMode=0; verify(!play.enabled && !next.enabled && !previous.enabled && !shuffle.enabled && !loop.enabled)
            mouseClick(shuffle,shuffle.width/2,shuffle.height/2); mouseClick(loop,loop.width/2,loop.height/2)
            verify(!scene.syntheticState.shuffle && !scene.syntheticState.loop)
            mouseClick(play,play.width/2,play.height/2); compare(scene.mediaMode,0)
            scene.closePanel(); tryVerify(()=>pill.activeItem===null)
            scene.requestNamedPanel("music"); tryVerify(()=>pill.activeItem!==null)
            verify(!findChild(pill.activeItem,"music-play").enabled)
            scene.closePanel(); tryVerify(()=>pill.activeItem===null); scene.destroy()
        }
    }
}
