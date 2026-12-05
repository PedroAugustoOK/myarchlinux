pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    id: level

    required property string fontFamily
    readonly property color foreground: "#e9e1f1"
    readonly property color accent: "#cbb8f4"

    property alias value: slider.value
    property real displayedValue: slider.value
    readonly property alias sliderFocused: slider.activeFocus
    signal moved()

    Layout.fillWidth: true
    spacing: 6

    Slider {
        id: slider

        Layout.fillWidth: true
        Accessible.name: level.Accessible.name
        to: 100
        stepSize: 1
        implicitHeight: 25
        onMoved: level.moved()

        background: Rectangle {
            x: slider.leftPadding
            y: (slider.height - height) / 2
            width: slider.availableWidth
            height: 5
            radius: height / 2
            color: "#51485f"

            Rectangle {
                width: parent.width * slider.visualPosition
                height: parent.height
                radius: height / 2
                color: level.accent
            }
        }

        handle: Rectangle {
            x: slider.leftPadding + (slider.availableWidth - width) * slider.visualPosition
            y: (slider.height - height) / 2
            width: 12
            height: 14
            radius: 4
            color: level.accent
            border.color: level.foreground
            border.width: slider.activeFocus ? 1 : 0
        }
    }

    Text {
        Layout.preferredWidth: 41
        text: Math.round(level.displayedValue) + "%"
        horizontalAlignment: Text.AlignRight
        color: level.foreground
        font.family: level.fontFamily
        font.pixelSize: 12
    }
}
