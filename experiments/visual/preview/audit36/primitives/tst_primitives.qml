import QtQuick
import QtTest
TestCase {
    id: test
    name: "PrimitiveCapture37"
    width:320; height:200; visible:true; when:windowShown
    Item {
        id: scene; width:320; height:200
        property int mode:0
        Rectangle { id:back; anchors.fill:parent; color:"#292630" }
        Rectangle { x:40; y:30; width:240; height:140; radius:16; color:"#030107"; clip:true
            Rectangle { x:12; y:12; width:90; height:90; radius:12; color:"#a77ef5"; opacity:0.7 }
            Text { x:110; y:20; text:"Synthetic text"; color:"#d1d1d1"; font.family:"Geist"; font.pixelSize:12 }
            Image { id:img; x:110; y:50; width:100; height:70; source:"../../wallpapers/synthetic-1.png"; fillMode:Image.PreserveAspectCrop; asynchronous:true; visible:scene.mode===1 }
        }
    }
    function test_static() {
        for(let mode of [0,1]) {
            scene.mode=mode
            if(mode===1) tryCompare(img,"status",Image.Ready,2000)
            let polished=waitForPolish(scene,2000), rendered=waitForRendering(back,200)
            console.log("PRIMITIVE_SYNC",mode,"polished",polished,"rendered",rendered)
            verify(polished)
            grabImage(scene).save("primitive-"+mode+".png")
        }
    }
}
