pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ComboBox {
    id: picker

    required property string fontFamily
    property bool square: false
    readonly property color foreground: "#e9e1f1"
    readonly property color accent: "#cbb8f4"

    Layout.fillWidth: true
    implicitHeight: 32
    leftPadding: 9
    rightPadding: 25
    font.family: picker.fontFamily
    font.pixelSize: 13
    palette.button: "#292633"
    palette.buttonText: picker.foreground
    palette.base: "#292633"
    palette.text: picker.foreground
    palette.highlight: "#51485f"
    palette.highlightedText: picker.foreground

    background: Rectangle {
        color: "#292633"
        radius: picker.square ? 0 : 8
        border.width: picker.activeFocus ? (picker.square ? 2 : 1) : 0
        border.color: picker.accent
    }

    contentItem: Text {
        text: picker.displayText
        color: picker.foreground
        font: picker.font
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: Text {
        x: picker.width - width - 9
        y: (picker.height - height) / 2
        text: "▾"
        color: picker.accent
        font: picker.font
    }
}
