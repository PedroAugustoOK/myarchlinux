import QtQuick
import QtQuick.Window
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
    Item {
        id: composition; width:320; height:200; visible:false
        property int variant:0
        Rectangle { id:compBack; anchors.fill:parent; color:"#292630" }
        Rectangle { anchors.fill:parent; visible:composition.variant===0; color:"#765091" }
        Item { anchors.fill:parent; visible:composition.variant===1
            Rectangle { x:30; y:25; width:220; height:140; color:"#030107" }
            Rectangle { x:50; y:45; width:180; height:100; color:"#a77ef5"; opacity:0.7 }
            Rectangle { x:90; y:65; width:100; height:60; color:"#f57eb6"; opacity:0.4 }
        }
        Rectangle { x:40; y:20; width:240; height:160; radius:16; antialiasing:true; visible:composition.variant===2
            gradient: Gradient { GradientStop {position:0; color:"#765091"} GradientStop {position:1; color:"#30243e"} }
        }
        Rectangle { x:8; y:12; width:304; height:176; radius:16; color:"#030107"; clip:true; visible:composition.variant===3
            Rectangle { x:12; y:6; width:164; height:164; radius:16; antialiasing:true
                gradient: Gradient { GradientStop {position:0; color:"#765091"} GradientStop {position:1; color:"#30243e"} }
                Text { anchors.centerIn:parent; text:"✦"; color:"#a77ef5"; font.pixelSize:65 }
            }
            Text { x:185; y:20; text:"No Music"; font.family:"Geist"; font.pixelSize:14; font.bold:true; color:"#d1d1d1" }
            Rectangle { x:185; y:65; width:100; height:3; color:"#403948" }
            Rectangle { x:215; y:95; width:32; height:32; radius:16; color:"#a77ef5" }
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
    function test_composition() {
        scene.visible=false; composition.visible=true
        for(let variant=0;variant<4;variant++) {
            composition.variant=variant
            verify(waitForPolish(composition.Window.window,2000))
            composition.Window.window.update()
            verify(waitForRendering(compBack,2000))
            let image=grabImage(composition); compare(image.width,320); compare(image.height,200)
            verify(image.pixel(160,100).a>0.9)
            image.save("composition-"+variant+".png")
        }
        composition.visible=false; scene.visible=true
    }
}
