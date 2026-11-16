import QtQuick
import QtTest
import qs.Core.Services as Services
import VisualOriginal as Original
import VisualAdapted as Adapted

TestCase {
    id: root
    name: "IslandClockDifferential"
    visible: true; width: 800; height: 100; when: windowShown
    Component { id: first; Original.IslandClock { x:20; y:20 } }
    Component { id: second; Adapted.IslandClock { x:400; y:20 } }
    Component { id: spyFactory; SignalSpy {} }
    function cleanup() { Services.SettingsService.clock24h=true; Services.SettingsService.clockSeconds=false; Services.SettingsService.clockShowDate=false }
    function visibleTexts(item, out) {
        if (item.visible && typeof item.text === "string") out.push(item.text)
        for (let child of item.children) visibleTexts(child, out)
    }
    function test_clock_variations() {
        let a=createTemporaryObject(first,root), b=createTemporaryObject(second,root)
        Services.SystemInfoService.currentTime=new Date(2026,10,16,13,4,56)
        b.currentTime=new Date(2026,10,16,13,4,56)
        for (let variant of [[true,false,false],[true,true,false],[true,true,true],[false,false,false],[false,true,true]]) {
            Services.SettingsService.clock24h=variant[0]; b.clock24h=variant[0]
            Services.SettingsService.clockSeconds=variant[1]; b.clockSeconds=variant[1]
            Services.SettingsService.clockShowDate=variant[2]; b.clockShowDate=variant[2]
            wait(100)
            let texts=[]; visibleTexts(a,texts)
            verify(texts.indexOf(variant[0] ? "13:04" : "1:04")>=0)
            compare(texts.indexOf(":56")>=0,variant[1]); compare(texts.indexOf("PM")>=0,!variant[0])
            compare(texts.indexOf(Qt.formatDateTime(b.currentTime,"ddd, d MMM"))>=0,variant[2])
            compare(a.implicitWidth,b.implicitWidth); compare(a.implicitHeight,b.implicitHeight)
            let x=grabImage(a),y=grabImage(b), diff=0,dark=0
            compare(x.width,y.width); compare(x.height,y.height)
            for(let j=0;j<x.height;j++) for(let i=0;i<x.width;i++) {
                let p=x.pixel(i,j),q=y.pixel(i,j)
                if(p.r!==q.r || p.g!==q.g || p.b!==q.b || p.a!==q.a) diff++
                if(p.r<0.9) dark++
            }
            verify(dark>0,'text must be rendered'); compare(diff,0,'same font, state and colors')
        }
        let original=createTemporaryObject(spyFactory,root,{target:Services.AppState,signalName:'toggleWidget'})
        let adapted=createTemporaryObject(spyFactory,root,{target:b,signalName:'calendarRequested'})
        mouseClick(a,a.width/2,a.height/2); mouseClick(b,b.width/2,b.height/2)
        compare(original.count,1); compare(original.signalArguments[0][0],'calendar'); compare(adapted.count,1)
    }
}
