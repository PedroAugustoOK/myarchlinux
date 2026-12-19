pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons
import "TrayNames.js" as TrayNames

Popup {
    id: panel

    required property string fontFamily
    property string iconFamily
    readonly property int preferredWidth: 272
    property var items: null
    property var applications: []
    property var exampleItems: []
    property bool backendLoadFailed: false
    signal menuRequested(var item, Item anchorItem)
    property string selectedId: ""
    property var selectedItem: null
    readonly property var displayedItems: example.checked ? exampleItems : items ?? []
    readonly property int itemCount: displayedItems.length
    readonly property bool hasMenus: displayedItems.some(item => item.hasMenu)
    readonly property int preferredHeight: itemCount ? 58 + Math.min(itemCount, 5) * 42 + (hasMenus ? 22 : 0) : 91

    objectName: "trayPanel"
    width: Math.min(preferredWidth, (parent?.width ?? preferredWidth + 16) - 16)
    height: Math.min(preferredHeight, (parent?.height ?? preferredHeight + y + 8) - y - 8)
    padding: ShellStyle.compactInset
    focus: true
    closePolicy: Popup.CloseOnEscape
    onOpened: {
        restoreSelection()
        focusSelection()
    }
    onDisplayedItemsChanged: {
        if (opened)
            Qt.callLater(refreshList)
    }

    function refreshList() {
        const hadSelection = selectedId !== ""
        restoreSelection()
        if (opened && (!selectedItem || (!hadSelection && !example.activeFocus)))
            focusSelection()
    }

    function focusSelection(): void {
        if (selectedItem)
            list.forceActiveFocus()
        else if (example.visible)
            example.forceActiveFocus()
        else
            contentItem.forceActiveFocus()
    }

    function available(item): bool {
        return Boolean(item && (!item.onlyMenu || item.hasMenu))
    }

    function choose(index: int) {
        list.currentIndex = index
        selectedItem = displayedItems[index] ?? null
        selectedId = selectedItem?.id ?? ""
        if (index >= 0)
            list.positionViewAtIndex(index, ListView.Contain)
    }

    function move(from: int, direction: int) {
        for (let step = 1; step <= itemCount; ++step) {
            const index = (from + direction * step + itemCount) % itemCount
            if (available(displayedItems[index])) {
                choose(index)
                return
            }
        }
        choose(-1)
    }

    function restoreSelection() {
        const index = indexFor(selectedItem ?? { id: selectedId })
        if (available(displayedItems[index]))
            choose(index)
        else
            move(-1, 1)
    }

    function indexFor(item: var): int {
        const exact = displayedItems.indexOf(item)
        if (exact >= 0 || !item?.id)
            return exact
        const matches = displayedItems.filter(entry => entry.id === item.id)
        return matches.length === 1 ? displayedItems.indexOf(matches[0]) : -1
    }

    function activate(item: var, menuOnly: bool) {
        const index = indexFor(item)
        const entry = displayedItems[index]
        if (!available(entry))
            return
        choose(index)
        if (menuOnly || entry.onlyMenu) {
            list.forceLayout()
            const anchor = list.itemAtIndex(index)
            if (entry.hasMenu && anchor?.objectName === "trayEntry-" + entry.id)
                menuRequested(entry, anchor)
        } else {
            entry.activate()
            close()
        }
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: ShellStyle.inlineGap

        RowLayout {
            Layout.fillWidth: true
            PanelTitle {
                Layout.fillWidth: true
                title: qsTr("Bandeja")
                fontFamily: panel.fontFamily
            }

            RadioRow {
                id: example
                objectName: "trayExample"
                visible: panel.exampleItems.length > 0
                text: qsTr("Exemplo")
                fontFamily: panel.fontFamily
                textPixelSize: ShellStyle.captionSize
                checkable: true
                selected: checked
                implicitHeight: ShellStyle.compactMenuRowHeight
                onClicked: {
                    panel.restoreSelection()
                    if (checked)
                        panel.focusSelection()
                }
                Keys.onReturnPressed: click()
                Keys.onEnterPressed: click()
            }
        }
        Label {
            objectName: "trayEmpty"
            Layout.fillWidth: true
            visible: panel.itemCount === 0
            text: {
                if (panel.backendLoadFailed || (panel.items === null && !panel.exampleItems.length))
                    return qsTr("Bandeja do sistema indisponível")
                return panel.items === null ? qsTr("Nenhum item nesta prévia") : qsTr("Nenhum aplicativo na bandeja")
            }
            color: DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: ShellStyle.captionSize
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
                model: panel.displayedItems
                spacing: ShellStyle.rowGap
                boundsBehavior: Flickable.StopAtBounds
                keyNavigationEnabled: false
                activeFocusOnTab: true
                Accessible.role: Accessible.List
                Accessible.name: qsTr("Aplicativos na bandeja")
                Keys.onUpPressed: panel.move(Math.max(0, panel.indexFor(panel.selectedItem)), -1)
                Keys.onDownPressed: panel.move(panel.indexFor(panel.selectedItem), 1)
                Keys.onReturnPressed: event => { if (!event.isAutoRepeat) panel.activate(panel.selectedItem, false) }
                Keys.onEnterPressed: event => { if (!event.isAutoRepeat) panel.activate(panel.selectedItem, false) }
                Keys.onSpacePressed: event => { if (!event.isAutoRepeat) panel.activate(panel.selectedItem, false) }
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Menu || (event.key === Qt.Key_F10 && (event.modifiers & Qt.ShiftModifier))) {
                        if (!event.isAutoRepeat)
                            panel.activate(panel.selectedItem, true)
                        event.accepted = true
                    } else if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
                        panel.move(event.key === Qt.Key_Home ? -1 : 0, event.key === Qt.Key_Home ? 1 : -1)
                        event.accepted = true
                    }
                }

                delegate: Button {
                    id: row

                    required property var modelData
                    required property int index
                    readonly property string title: TrayNames.displayName(modelData, panel.applications)
                    objectName: "trayEntry-" + modelData.id
                    readonly property bool hasMenu: modelData.hasMenu ?? false
                    readonly property bool selected: index === list.currentIndex && enabled
                    enabled: panel.available(modelData)
                    text: title
                    Accessible.name: title
                    Accessible.description: hasMenu ? qsTr("Menu do aplicativo")
                        : !enabled ? qsTr("Indisponível") : ""
                    width: list.width
                    height: Math.max(40, titleLabel.implicitHeight + 12)
                    focusPolicy: Qt.NoFocus
                    onClicked: {
                        list.forceActiveFocus()
                        panel.activate(modelData, false)
                    }
                    TapHandler {
                        enabled: row.hasMenu
                        acceptedButtons: Qt.RightButton
                        onTapped: {
                            list.forceActiveFocus()
                            panel.activate(row.modelData, true)
                        }
                    }

                    background: Rectangle {
                        color: row.selected ? DesktopTheme.colors.selected
                            : row.down || row.hovered ? DesktopTheme.colors.tile : "transparent"
                        border.width: list.activeFocus && row.selected ? ShellStyle.focusStroke : 0
                        border.color: DesktopTheme.colors.accent
                    }
                    contentItem: RowLayout {
                        spacing: ShellStyle.inlineGap

                        Item {
                            Layout.preferredWidth: 18
                            Layout.preferredHeight: 18

                            Image {
                                id: appIcon
                                anchors.fill: parent
                                visible: status === Image.Ready
                                source: row.modelData.icon || ""
                                sourceSize.width: 18
                                sourceSize.height: 18
                                fillMode: Image.PreserveAspectFit
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: !appIcon.visible && panel.iconFamily !== ""
                                text: Icons.apps
                                font.family: panel.iconFamily
                                font.pixelSize: ShellStyle.iconSize
                                color: DesktopTheme.colors.muted
                            }
                        }
                        Label {
                            id: titleLabel
                            Layout.fillWidth: true
                            text: row.title
                            textFormat: Text.PlainText
                            color: row.enabled ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
                            font.family: panel.fontFamily
                            font.pixelSize: ShellStyle.captionSize
                            font.weight: row.selected ? Font.DemiBold : Font.Normal
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                        Label {
                            visible: row.hasMenu || !row.enabled
                            text: row.enabled ? "…" : "–"
                            color: DesktopTheme.colors.muted
                            font.family: panel.fontFamily
                        }
                    }
                }
            }
        }

        Label {
            Layout.fillWidth: true
            visible: panel.hasMenus
            text: qsTr("Shift+F10 · menu do aplicativo")
            color: DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: ShellStyle.captionSize
        }
    }
}
