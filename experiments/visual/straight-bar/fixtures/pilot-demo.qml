import QtQuick
import QtQuick.Controls

Window {
    id: demo

    visible: true
    width: 400
    height: 192
    title: "MyArch Demo"
    color: "#1d1b25"

    onActiveChanged: {
        if (active)
            input.forceActiveFocus()
    }

    Column {
        anchors.centerIn: parent
        width: Math.min(parent.width - 32, 320)
        spacing: 12

        Label {
            text: qsTr("MyArch Demo")
            color: "#e9e1f1"
            font.pixelSize: 20
        }

        TextField {
            id: input

            width: parent.width
            focus: true
            color: "#e9e1f1"
            placeholderText: qsTr("Digite para testar o foco")
            placeholderTextColor: "#b2a8bf"
            Accessible.name: placeholderText

            background: Rectangle {
                color: "#24202b"
                border.color: input.activeFocus ? "#cbb8f4" : "#51485f"
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: demo.close()
    }
}
