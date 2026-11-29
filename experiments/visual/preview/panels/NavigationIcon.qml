import QtQuick

// Project-drawn navigation marks shared only by preview panels.
Canvas {
    id: root
    property string symbol: "close"
    property color color: "#d1d1d1"
    implicitWidth:12; implicitHeight:12
    width:implicitWidth; height:implicitHeight
    onSymbolChanged: requestPaint()
    onColorChanged: requestPaint()
    onPaint: {
        let c=getContext("2d"), size=Math.min(width,height,12), x=(width-size)/2, y=(height-size)/2
        c.reset(); c.clearRect(0,0,width,height)
        c.translate(x,y); c.scale(size/12,size/12)
        c.strokeStyle=root.color; c.lineWidth=1.5; c.lineCap="round"; c.lineJoin="round"; c.beginPath()
        if (symbol === "close") { c.moveTo(2.5,2.5); c.lineTo(9.5,9.5); c.moveTo(9.5,2.5); c.lineTo(2.5,9.5) }
        else if (symbol === "down") { c.moveTo(2,4); c.lineTo(6,8); c.lineTo(10,4) }
        else if (symbol === "up") { c.moveTo(2,8); c.lineTo(6,4); c.lineTo(10,8) }
        else if (symbol === "right") { c.moveTo(4,2); c.lineTo(8,6); c.lineTo(4,10) }
        else if (symbol === "check") { c.moveTo(2,6); c.lineTo(5,9); c.lineTo(10,3) }
        c.stroke()
    }
}
