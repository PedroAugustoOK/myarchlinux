import QtQuick

// Project-drawn notification symbols; no external asset paths or font glyphs.
Canvas {
    id: root
    property string symbol: "bell"
    property color tint: "#aaa3b3"
    implicitWidth: 12; implicitHeight: implicitWidth
    width: implicitWidth; height: implicitHeight
    onSymbolChanged: requestPaint()
    onTintChanged: requestPaint()
    onPaint: {
        let c=getContext("2d")
        c.reset(); c.clearRect(0,0,width,height)
        c.scale(width/48,height/48)
        c.strokeStyle=root.tint; c.lineWidth=3.5; c.lineCap="round"; c.lineJoin="round"
        if (symbol === "bell" || symbol === "bell-off") {
            c.beginPath()
            c.moveTo(9,36); c.lineTo(12,31); c.lineTo(12,20)
            c.quadraticCurveTo(12,9,24,9); c.quadraticCurveTo(36,9,36,20)
            c.lineTo(36,31); c.lineTo(39,36); c.closePath(); c.stroke()
            c.beginPath(); c.moveTo(20,40); c.quadraticCurveTo(24,44,28,40); c.stroke()
            if (symbol === "bell-off") { c.beginPath(); c.moveTo(6,5); c.lineTo(42,43); c.stroke() }
        } else if (symbol === "trash") {
            c.beginPath(); c.moveTo(10,13); c.lineTo(38,13); c.moveTo(18,9); c.lineTo(30,9)
            c.moveTo(14,15); c.lineTo(16,39); c.lineTo(32,39); c.lineTo(34,15)
            c.moveTo(21,20); c.lineTo(21,34); c.moveTo(27,20); c.lineTo(27,34); c.stroke()
        }
    }
}
