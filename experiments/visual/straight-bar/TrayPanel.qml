pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    readonly property int preferredWidth: 264
    property var items: null
    property bool backendLoadFailed: false
    signal menuRequested(var item, Item anchorItem)
    readonly property int itemCount: items?.length ?? 0
    readonly property int preferredHeight: itemCount ? 65 + Math.min(itemCount, 5) * 42 : 91

    objectName: "trayPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 6

        Label {
            text: qsTr("Bandeja do sistema")
            color: DesktopTheme.colors.foreground
            font.family: panel.fontFamily
            font.weight: Font.Medium
            font.pixelSize: 17
        }
        Label {
            objectName: "trayEmpty"
            Layout.fillWidth: true
            visible: panel.itemCount === 0
            text: {
                if (panel.backendLoadFailed)
                    return qsTr("Bandeja do sistema indisponível")
                return panel.items === null ? qsTr("Nenhum item nesta prévia") : qsTr("Nenhum aplicativo na bandeja")
            }
            color: DesktopTheme.colors.muted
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
                    readonly property bool hasMenu: modelData.hasMenu ?? false
                    enabled: !modelData.onlyMenu || hasMenu
                    text: title
                    Accessible.name: title
                    Accessible.description: hasMenu ? qsTr("Menu do aplicativo") : ""
                    width: list.width
                    height: 36
                    onClicked: {
                        if (modelData.onlyMenu)
                            panel.menuRequested(modelData, row)
                        else {
                            modelData.activate()
                            panel.close()
                        }
                    }
                    Keys.onPressed: event => {
                        if (row.hasMenu && (event.key === Qt.Key_Menu
                                || (event.key === Qt.Key_F10 && (event.modifiers & Qt.ShiftModifier)))) {
                            panel.menuRequested(row.modelData, row)
                            event.accepted = true
                        }
                    }
                    TapHandler {
                        enabled: row.hasMenu
                        acceptedButtons: Qt.RightButton
                        onTapped: panel.menuRequested(row.modelData, row)
                    }

                    background: Rectangle {
                        color: row.down || row.hovered ? DesktopTheme.colors.tile : "transparent"
                        border.width: row.activeFocus ? 2 : 0
                        border.color: DesktopTheme.colors.accent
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
                            color: row.enabled ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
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
