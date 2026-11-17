import QtQuick
import QtTest
import VisualOriginal as Original
import VisualAdapted as Adapted
TestCase {
    id: test
    name: "CalendarDifferential"
    width: 700; height: 500; visible: true; when: windowShown
    Component { id: first; Original.CalendarWidget { x:0; y:0; viewMonth:10; viewYear:2026 } }
    Component { id: second; Adapted.CalendarWidget { x:350; y:0; today:new Date(2026,10,16,12,34,56); viewMonth:10; viewYear:2026; background:"black"; calendarLocale:Qt.locale() } }
    function test_original_and_adapted() {
        let a=createTemporaryObject(first,test), b=createTemporaryObject(second,test)
        verify(a!==null && b!==null); compare(a.implicitWidth,320); compare(b.implicitWidth,320)
        compare(a.implicitHeight,b.implicitHeight); verify(a.implicitHeight>100)
        compare(a.viewMonth,b.viewMonth); compare(a.viewYear,b.viewYear)
        a.shiftMonth(2); b.shiftMonth(2); compare(a.viewMonth,b.viewMonth); compare(a.viewYear,b.viewYear)
        a.shiftMonth(-2); b.shiftMonth(-2); wait(150)
        let x=grabImage(a),y=grabImage(b), diff=0, content=0
        compare(x.width,y.width); compare(x.height,y.height)
        for(let j=0;j<x.height;j++) for(let i=0;i<x.width;i++) {
            let p=x.pixel(i,j),q=y.pixel(i,j)
            if(p.r!==q.r || p.g!==q.g || p.b!==q.b || p.a!==q.a) diff++
            if(p.a>0.1) content++
        }
        verify(content>50,"calendar must render visible content"); compare(diff,0)
    }
}
