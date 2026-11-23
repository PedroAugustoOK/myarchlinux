import QtQuick

// Project-drawn transport symbols; no external SVG or font glyphs.
Canvas {
    id: root
    property string symbol: "play"
    property color color: "#d1d1d1"
    implicitWidth: symbol === "play" || symbol === "pause" ? 16 : 14
    implicitHeight: implicitWidth
    width: implicitWidth; height: implicitHeight
    onSymbolChanged: requestPaint()
    onColorChanged: requestPaint()
    onPaint: {
        let c=getContext("2d")
        c.reset()
        c.clearRect(0,0,width,height)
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
