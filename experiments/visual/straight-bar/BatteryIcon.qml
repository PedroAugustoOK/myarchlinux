import QtQuick

Item {
    id: icon
    required property int percent
    required property color ink
    required property bool charging
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.88
        height: parent.height * 0.6
        radius: 2
        color: "transparent"
        border.color: icon.ink
        Rectangle {
            x: 2
            y: 2
            height: parent.height - 4
            width: (parent.width - 4) * Math.max(0, Math.min(100, icon.percent)) / 100
            color: icon.ink
            opacity: icon.charging ? 0.28 : 1
        }
        Text {
            anchors.centerIn: parent
            visible: icon.charging
            text: "ϟ"
            font.bold: true
            font.pixelSize: Math.round(icon.height * 0.62)
            color: icon.ink
        }
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        width: parent.width * 0.08
        height: parent.height * 0.25
        color: icon.ink
    }
}
