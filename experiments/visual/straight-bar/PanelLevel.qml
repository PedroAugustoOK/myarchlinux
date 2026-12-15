pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

RowLayout {
    id: level

    required property string fontFamily
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color accent: DesktopTheme.colors.accent

    property alias value: slider.value
    property alias minimumValue: slider.from
    property real displayedValue: slider.value
    property bool square: false
    property bool muted: false
    property bool showLevelWhenMuted: false
    readonly property alias sliderFocused: slider.activeFocus
    signal moved()

    Layout.fillWidth: true
    spacing: 6

    function focusSlider() {
        slider.forceActiveFocus()
    }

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
            height: level.square ? 6 : 5
            radius: level.square ? Math.min(ShellStyle.controlRadius, height / 2) : height / 2
            color: DesktopTheme.colors.border

            Rectangle {
                width: parent.width * slider.visualPosition
                height: parent.height
                radius: parent.radius
                color: level.muted ? DesktopTheme.colors.muted : level.accent
            }
        }

        handle: Rectangle {
            x: slider.leftPadding + (slider.availableWidth - width) * slider.visualPosition
            y: (slider.height - height) / 2
            width: 12
            height: 12
            radius: level.square ? ShellStyle.controlRadius : width / 2
            color: DesktopTheme.colors.frame
            border.color: level.muted ? DesktopTheme.colors.muted : level.accent
            border.width: 2

            Rectangle {
                anchors.fill: parent
                anchors.margins: -3
                radius: ShellStyle.controlRadius ? parent.radius + 3 : 0
                visible: level.square && slider.activeFocus
                color: "transparent"
                border.color: level.accent
                border.width: 2
            }
        }
    }

    Text {
        Layout.preferredWidth: 41
        text: level.square && !level.enabled ? "—"
            : level.muted && !level.showLevelWhenMuted ? qsTr("mudo") : Math.round(level.displayedValue) + "%"
        horizontalAlignment: Text.AlignRight
        color: level.foreground
        font.family: level.fontFamily
        font.pixelSize: 12
    }
}
