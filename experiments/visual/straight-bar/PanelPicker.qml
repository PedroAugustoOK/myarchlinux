pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ComboBox {
    id: picker

    required property string fontFamily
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
        color: "transparent"
        border.width: picker.activeFocus ? 2 : 0
        border.color: picker.accent

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            visible: !picker.activeFocus
            color: "#373140"
        }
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

    delegate: ItemDelegate {
        id: option

        required property int index
        required property string modelData

        width: picker.popup.availableWidth
        implicitHeight: 30
        text: modelData
        font: picker.font
        highlighted: picker.highlightedIndex === index

        contentItem: Text {
            text: option.text
            font: option.font
            color: picker.foreground
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        background: Rectangle {
            color: option.highlighted || option.hovered ? "#393047" : "transparent"
        }
    }

    popup: Popup {
        y: picker.height + 2
        width: picker.width
        implicitHeight: Math.min(list.contentHeight + 2, 152)
        margins: 4
        padding: 1

        contentItem: ListView {
            id: list

            clip: true
            model: picker.delegateModel
            currentIndex: picker.highlightedIndex
            ScrollBar.vertical: ScrollBar {}
        }

        background: PanelFrame {}
    }
}
