pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    readonly property int preferredWidth: 264
    readonly property int preferredHeight: 91

    objectName: "trayPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape

    background: Rectangle {
        color: "#1d1b25"
        border.color: "#51485f"
        radius: 16
    }

    contentItem: ColumnLayout {
        spacing: 6

        Label {
            text: qsTr("Bandeja do sistema")
            color: "#e9e1f1"
            font.family: panel.fontFamily
            font.weight: Font.Medium
            font.pixelSize: 18
        }
        Label {
            objectName: "trayEmpty"
            Layout.fillWidth: true
            text: qsTr("Nenhum item nesta prévia")
            color: "#b2a8bf"
            font.family: panel.fontFamily
            font.pixelSize: 13
            wrapMode: Text.Wrap
        }
    }
}
