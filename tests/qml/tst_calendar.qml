import QtQuick
import QtTest
import qs.Core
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

    function findWhen(item, predicate) {
        if (predicate(item))
            return item
        for (const child of item.children) {
            const found = findWhen(child, predicate)
            if (found)
                return found
        }
        return null
    }

    function titleFor(widget) {
        const text = Qt.locale().monthName(widget.viewMonth) + " " + widget.viewYear
        return findWhen(widget, item => item.text === text)
    }

    function nextAndBack(widget) {
        const next = findWhen(widget, item => item.text === "›").parent
        const previous = findWhen(widget, item => item.text === "‹").parent
        mouseClick(next, next.width / 2, next.height / 2)
        compare(widget.viewMonth, 11)
        compare(widget.viewYear, 2026)
        compare(titleFor(widget).color, Theme.accent)
        mouseWheel(widget, widget.width / 2, widget.height / 2, 0, -120, Qt.NoButton, Qt.NoModifier)
        compare(widget.viewMonth, 0)
        compare(widget.viewYear, 2027)
        compare(titleFor(widget).color, Theme.accent)
        mouseClick(previous, previous.width / 2, previous.height / 2)
        compare(widget.viewMonth, 11)
        compare(widget.viewYear, 2026)
        mouseWheel(widget, widget.width / 2, widget.height / 2, 0, 120, Qt.NoButton, Qt.NoModifier)
        compare(widget.viewMonth, 10)
        compare(widget.viewYear, 2026)
        compare(titleFor(widget).color, Theme.fg)
    }

    function hoverCell(cell) {
        mouseMove(cell, cell.width / 2, cell.height / 2)
        return findWhen(cell, item => item !== cell && item.radius !== undefined)
    }

    function test_pointer_roles() {
        const source = createTemporaryObject(first, test)
        const lab = createTemporaryObject(second, test)
        verify(source && lab)
        const labWeekday = findChild(lab, "calendarWeekday-0")
        verify(labWeekday)
        const sourceWeekday = findWhen(source, item => item.text === labWeekday.text)
        verify(sourceWeekday)
        compare(labWeekday.color, Theme.muted)
        compare(labWeekday.color, sourceWeekday.color)
        compare(labWeekday.fontInfo.family, sourceWeekday.fontInfo.family)
        compare(labWeekday.font.pixelSize, sourceWeekday.font.pixelSize)

        for (const widget of [source, lab]) {
            nextAndBack(widget)
            const ordinary = findWhen(widget, item => item.inMonth === true && item.isToday === false)
            const adjacent = findWhen(widget, item => item.inMonth === false && item.isToday === false)
            const today = findWhen(widget, item => item.isToday === true)
            verify(ordinary && adjacent && today)
            compare(hoverCell(ordinary).color, Theme.bgSecondary)
            compare(hoverCell(adjacent).color.a, 0)
            compare(hoverCell(today).color, Theme.accent)
            const day = findWhen(today, item => item !== today && item.font !== undefined)
            compare(day.color, Theme.bg)
            verify(day.font.bold)
        }
    }
}
