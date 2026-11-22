import QtQuick
import QtTest
import ".." as P
TestCase {
    id: test
    name: "CalendarCapture"
    width: 1280; height: 720; visible: true; when: windowShown
    Component { id: factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    function capture(name, single, offset, localeName, hover) {
        let scene=createTemporaryObject(factory,test); scene.singlePill=single; scene.calendarLocaleName=localeName
        scene.requestNamedPanel("calendar"); tryVerify(function(){return scene.centerPill.activeItem!==null})
        let cal=scene.centerPill.activeItem; cal.shiftMonth(offset); wait(120)
        compare(cal.implicitWidth,320); compare(scene.centerPill.width,352)
        verify(scene.centerPill.x>=0 && scene.centerPill.x+scene.centerPill.width<=scene.width && 8+scene.centerPill.height<scene.height)
        let title=findChild(cal,"calendarTitle"), grid=findChild(cal,"calendarGrid")
        verify(title!==null && title.text.length>5 && grid!==null && grid.visible)
        mouseMove(scene,10,scene.height-10); wait(30)
        if (hover) { let day=findChild(cal,"calendarDay-2026-10-17"); verify(day!==null); mouseMove(day,day.width/2,day.height/2); wait(50) }
        tryVerify(()=>cal.parent.opacity===1,2000)
        let img=grabImage(scene); compare(img.width,1280); compare(img.height,720)
        if (offset===0) {
            let day=findChild(cal,"calendarDay-2026-10-16"); verify(day!==null && day.isToday)
            let pt=day.mapToItem(scene,day.width/2,4), px=img.pixel(Math.round(pt.x),Math.round(pt.y))
            verify(px.b>px.g+0.1 && px.b>0.4,"today highlight must render")
        }
        let p=title.mapToItem(scene,title.width/2,title.height/2), px=img.pixel(Math.round(p.x),Math.round(p.y))
        verify(img.pixel(0,0).r>0.05 && cal.visible && scene.centerPill.activeItem===cal)
        console.log("CALENDAR_CAPTURE",name,"title",title.text,"height",cal.implicitHeight,"font",scene.clock.resolvedFontFamily,"sample",px.r)
        img.save("experiments/visual/preview/references/"+name+".png")
    }
    function test_three() { capture("calendar-three",false,0,"en_US",false) }
    function test_single() { capture("calendar-single",true,0,"en_US",false) }
    function test_october() { capture("calendar-october",false,-1,"en_US",false) }
    function test_december() { capture("calendar-december",false,1,"en_US",false) }
    function test_january() { capture("calendar-january",false,2,"en_US",false) }
    function test_portuguese() { capture("calendar-pt-br",false,0,"pt_BR",false) }
    function test_hover() { capture("calendar-hover",false,0,"en_US",true) }
}
