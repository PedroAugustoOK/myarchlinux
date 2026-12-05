pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    readonly property int preferredWidth: 264
    property var items: null
    readonly property int itemCount: items?.length ?? 0
    readonly property int preferredHeight: itemCount ? 65 + Math.min(itemCount, 5) * 42 : 91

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
            visible: panel.itemCount === 0
            text: panel.items === null ? qsTr("Nenhum item nesta prévia") : qsTr("Nenhum aplicativo na bandeja")
            color: "#b2a8bf"
            font.family: panel.fontFamily
            font.pixelSize: 13
            wrapMode: Text.Wrap
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: panel.itemCount > 0
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            ListView {
                id: list

                objectName: "trayItems"
                model: panel.items
                spacing: 6
                boundsBehavior: Flickable.StopAtBounds

                delegate: Button {
                    id: row

                    required property var modelData
                    readonly property string title: modelData.title || modelData.id
                    objectName: "trayEntry-" + modelData.id
                    enabled: !modelData.onlyMenu
                    text: title
                    Accessible.name: title
                    Accessible.description: modelData.onlyMenu ? qsTr("O aplicativo oferece apenas um menu") : ""
                    width: list.width
                    height: 36
                    onClicked: {
                        modelData.activate()
                        panel.close()
                    }

                    background: Rectangle {
                        radius: 8
                        color: row.down || row.hovered ? "#423650" : "#292633"
                        border.width: row.activeFocus ? 1 : 0
                        border.color: "#cbb8f4"
                    }
                    contentItem: RowLayout {
                        spacing: 8

                        Image {
                            Layout.preferredWidth: 18
                            Layout.preferredHeight: 18
                            visible: status === Image.Ready
                            source: row.modelData.icon
                            sourceSize.width: 18
                            sourceSize.height: 18
                            fillMode: Image.PreserveAspectFit
                        }
                        Label {
                            Layout.fillWidth: true
                            text: row.title
                            color: row.enabled ? "#e9e1f1" : "#b2a8bf"
                            font.family: panel.fontFamily
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}
