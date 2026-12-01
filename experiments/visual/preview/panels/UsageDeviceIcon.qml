import QtQuick

// Project-drawn 14-unit symbols for the synthetic System Usage cards.
Canvas {
    id: icon
    required property string kind
    width: 14
    height: 14
    onKindChanged: requestPaint()

    onPaint: {
        const c = getContext("2d")
        c.reset()
        c.clearRect(0, 0, width, height)
        c.strokeStyle = "#a77ef5"
        c.lineWidth = 1.2
        c.lineCap = "round"
        c.lineJoin = "round"
        c.beginPath()

        if (kind === "storage") {
            c.rect(2, 3, 10, 8)
            c.moveTo(4, 8)
            c.lineTo(10, 8)
            c.moveTo(9.5, 9.5)
            c.lineTo(10, 9.5)
        } else if (kind === "memory") {
            c.rect(1.5, 4, 11, 5.5)
            for (const x of [4, 7, 10]) {
                c.moveTo(x, 6)
                c.lineTo(x, 7.5)
                c.moveTo(x, 9.5)
                c.lineTo(x, 11)
            }
        } else if (kind === "cpu") {
            c.rect(3.5, 3.5, 7, 7)
            for (const pin of [5.5, 8.5]) {
                c.moveTo(pin, 1.5)
                c.lineTo(pin, 3.5)
                c.moveTo(pin, 10.5)
                c.lineTo(pin, 12.5)
                c.moveTo(1.5, pin)
                c.lineTo(3.5, pin)
                c.moveTo(10.5, pin)
                c.lineTo(12.5, pin)
            }
        } else if (kind === "gpu") {
            c.rect(2, 4, 10.5, 6)
            c.moveTo(1, 3)
            c.lineTo(1, 11)
            c.moveTo(9.5, 7)
            c.arc(7.5, 7, 2, 0, 2 * Math.PI)
        }
        c.stroke()
    }
}
