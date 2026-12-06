pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

TextField {
    id: search

    required property string textFamily
    required property string iconFamily

    implicitHeight: 30
    leftPadding: 25
    Accessible.name: placeholderText
    placeholderTextColor: "#b2a8bf"
    color: "#e9e1f1"
    font.family: textFamily
    font.pixelSize: 13

    background: Item {
        Text {
            x: 3
            anchors.verticalCenter: parent.verticalCenter
            text: "\uef7a"
            color: "#cbb8f4"
            font.family: search.iconFamily
            font.pixelSize: 17
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: search.activeFocus ? 2 : 1
            color: search.activeFocus ? "#cbb8f4" : "#373140"
        }
    }
}
