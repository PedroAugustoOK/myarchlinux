import QtQuick

// Project-drawn transport symbols; no external SVG or font glyphs.
Canvas {
    id: root
    property string symbol: "play"
    property color color: "#d1d1d1"
    implicitWidth: symbol === "play" || symbol === "pause" ? 16 : (symbol === "shuffle" || symbol === "loop" ? 12 : 14)
    implicitHeight: implicitWidth
    width: implicitWidth; height: implicitHeight
    onSymbolChanged: requestPaint()
    onColorChanged: requestPaint()
    onPaint: {
        let c=getContext("2d")
        c.reset()
        c.clearRect(0,0,width,height)
        if (symbol === "shuffle" || symbol === "loop") {
            c.strokeStyle=root.color; c.lineWidth=1.2; c.lineCap="round"; c.lineJoin="round"
            c.beginPath()
            if (symbol === "shuffle") {
                c.moveTo(1.5,3); c.lineTo(3.5,3); c.lineTo(8,9); c.lineTo(10,9)
                c.moveTo(8.5,7.5); c.lineTo(10,9); c.lineTo(8.5,10.5)
                c.moveTo(1.5,9); c.lineTo(3.5,9); c.lineTo(8,3); c.lineTo(10,3)
                c.moveTo(8.5,1.5); c.lineTo(10,3); c.lineTo(8.5,4.5)
            } else {
                c.moveTo(2,6); c.lineTo(2,3); c.quadraticCurveTo(2,2,3,2); c.lineTo(9,2)
                c.moveTo(7.5,0.7); c.lineTo(9,2); c.lineTo(7.5,3.3)
                c.moveTo(10,6); c.lineTo(10,9); c.quadraticCurveTo(10,10,9,10); c.lineTo(3,10)
                c.moveTo(4.5,8.7); c.lineTo(3,10); c.lineTo(4.5,11.3)
            }
            c.stroke()
            return
        }
        c.fillStyle=root.color
        c.beginPath()
        if(symbol === "play") {
            c.moveTo(5,3); c.lineTo(13,8); c.lineTo(5,13); c.closePath()
        } else if(symbol === "pause") {
            c.rect(4,3,3,10); c.rect(9,3,3,10)
        } else if(symbol === "previous") {
            c.rect(2,3,2,8); c.moveTo(5,7); c.lineTo(11,3); c.lineTo(11,11); c.closePath()
        } else if(symbol === "next") {
            c.rect(10,3,2,8); c.moveTo(9,7); c.lineTo(3,3); c.lineTo(3,11); c.closePath()
        }
        c.fill()
    }
}
