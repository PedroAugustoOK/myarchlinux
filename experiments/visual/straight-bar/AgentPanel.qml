pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    readonly property int preferredHeight: 182
    readonly property color foreground: "#e9e1f1"
    readonly property color secondary: "#b2a8bf"
    readonly property color accent: "#cbb8f4"

    objectName: "agentPanel"
    width: Math.min(384, parent.width - 16)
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
        spacing: 8

        RowLayout {
            spacing: 10

            Text {
                text: "\ue65f"
                color: panel.accent
                font.family: panel.iconFamily
                font.pixelSize: 25
            }
            Label {
                text: qsTr("IA")
                color: panel.foreground
                font.family: panel.fontFamily
                font.weight: Font.Medium
                font.pixelSize: 20
            }
        }

        StatusCard {
            objectName: "agentStatus"
            title: qsTr("Agente")
            status: qsTr("Sem agente conectado")
        }
        StatusCard {
            objectName: "subscriptionStatus"
            title: qsTr("Assinatura")
            status: qsTr("Sem conta vinculada")
        }
    }

    component StatusCard: Rectangle {
        id: card

        required property string title
        required property string status

        Layout.fillWidth: true
        implicitHeight: 48
        radius: 8
        color: "#292633"

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            anchors.topMargin: 6
            anchors.bottomMargin: 6
            spacing: 1

            Label {
                Layout.fillWidth: true
                text: card.title
                color: panel.foreground
                font.family: panel.fontFamily
                font.weight: Font.Medium
                font.pixelSize: 13
                elide: Text.ElideRight
            }
            Label {
                Layout.fillWidth: true
                text: card.status
                color: panel.secondary
                font.family: panel.fontFamily
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }
    }
}
