// Modified for the MyArchLinux visual experiment, 2026-11-15.
// Source and license: ../README.md and ../LICENSE.
import QtQuick
import QtQuick.Effects

Item {
    id: root

    // Experimental adapter: supply resolved visual and policy inputs.
    property color color: "black"
    property color shadowColor: "black"
    property bool compositorShadow: false
    property bool shadowAllowed: true
    property int shadowRange: 8
    property real shadowSpread: 0
    property int colorAnimationDuration: 250
    property bool enableShadow: true
    property real radius: height / 2
    default property alias content: contentSlot.data

    RectangularShadow {
        anchors.fill: shape
        radius: shape.radius
        visible: root.enableShadow && root.shadowAllowed && root.compositorShadow && opacity > 0.001
        blur: root.shadowRange
        spread: root.shadowSpread
        color: root.shadowColor
    }

    Rectangle {
        id: shape

        anchors.fill: parent
        radius: root.radius
        color: root.color
        antialiasing: true

        Behavior on color {
            ColorAnimation {
                duration: root.colorAnimationDuration
            }

        }

    }

    Item {
        id: contentSlot

        anchors.fill: parent
    }

}
