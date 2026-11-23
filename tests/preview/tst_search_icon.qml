import QtQuick
import QtTest
import "../../experiments/visual/preview" as Preview
import "../../experiments/visual/preview/panels" as Panels

TestCase {
    id: test
    name: "SearchIconFidelity"
    width: 1280; height: 720; visible: true; when: windowShown

    Rectangle {
        id: surface
        width: 40; height: 40; color: "#030107"
        Panels.SearchIcon { id: icon; x: 12; y: 12; color: "#ee55cc" }
    }
    Component { id: sceneFactory; Preview.PreviewScene { width: 1280; height: 720; animationsEnabled: false } }

    function coloredPixels(image, channel) {
        let count = 0
        for (let y=0;y<image.height;y++) for (let x=0;x<image.width;x++) {
            let pixel = image.pixel(x,y)
            if (channel === "magenta" ? (pixel.r>0.55 && pixel.b>0.45 && pixel.g<0.55)
                                       : (pixel.g>0.55 && pixel.r<0.55 && pixel.b<0.55)) count++
        }
        return count
    }
    function test_geometry_color_and_negative_control() {
        compare(icon.width,16); compare(icon.height,16)
        let lens=findChild(icon,"searchIconLens"), handle=findChild(icon,"searchIconHandle")
        verify(lens && handle && lens.visible && handle.visible)
        verify(lens.x>=0 && lens.y>=0 && lens.x+lens.width<=icon.width && lens.y+lens.height<=icon.height)
        for(let point of [[0,0],[handle.width,0],[0,handle.height],[handle.width,handle.height]]) {
            let mapped=handle.mapToItem(icon,point[0],point[1])
            verify(mapped.x>=0 && mapped.y>=0 && mapped.x<=icon.width && mapped.y<=icon.height,"handle must fit icon bounds")
        }
        let image=grabImage(surface); verify(coloredPixels(image,"magenta")>5,"visible icon must render")
        icon.color="#22ee44"; wait(30); image=grabImage(surface)
        verify(coloredPixels(image,"green")>5,"color must propagate to both shapes")
        compare(lens.border.color, icon.color); compare(handle.color, icon.color)
        icon.visible=false; wait(30); image=grabImage(surface)
        compare(coloredPixels(image,"green"),0,"hidden negative control must not render")
        icon.visible=true; icon.color="#ee55cc"
    }
    function test_panel_consumers() {
        for (let single of [false,true]) for (let width of [320,1280]) {
            let scene=createTemporaryObject(sceneFactory,test,{singlePill:single,width:width})
            for(let panel of ["launcher","clipboard","wallpaper"]) {
                scene.requestNamedPanel(panel)
                tryVerify(()=>scene.centerPill.activeItem!==null)
                let target=scene.centerPill.activeItem, glyph=findChild(target,"searchIcon")
                verify(glyph && glyph.visible && glyph.width===16 && glyph.height===16,panel+" search icon")
                let pos=glyph.mapToItem(scene,0,0)
                verify(pos.x>=0 && pos.y>=0 && pos.x+glyph.width<=scene.width && pos.y+glyph.height<=scene.height)
                tryVerify(()=>target.initialFocusItem.activeFocus)
                keyClick(Qt.Key_A); verify(target.initialFocusItem.text.length>0)
                keyClick(Qt.Key_Escape); tryVerify(()=>scene.centerPill.activeItem===null)
            }
            scene.destroy()
        }
    }
}
