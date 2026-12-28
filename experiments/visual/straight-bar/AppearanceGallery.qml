pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    required property bool wallpaperMode
    required property var entries
    property string artworkDirectory: String(Qt.resolvedUrl("../preview/wallpapers/"))
    property string appliedKey: ""
    property string emptyText: qsTr("Nenhum resultado")
    property string statusText: ""
    property bool canApply: choice !== null && choice.key !== appliedKey
    property var wallpaperPreviews: null
    property string selectedKey: ""
    signal activated()
    signal appearanceModeRequested(string mode)

    readonly property bool compact: width < 340 || height < 170
    readonly property int columns: width < 340 ? 2 : 3
    readonly property int visibleRows: Math.min(2, Math.max(1, Math.ceil(choices.length / columns)))
    readonly property int basePadding: width < 340 ? ShellStyle.compactInset : ShellStyle.panelInset
    readonly property int headerHeight: width < 340 ? ShellStyle.menuRowHeight + 5 : ShellStyle.searchHeight
    readonly property int baseSpacing: ShellStyle.inlineGap
    readonly property int themeCellHeight: Math.max(62, Math.floor(Math.floor((width - 2 * basePadding) / columns) * 0.65) + 23)
    readonly property int preferredHeight: 2 * basePadding + headerHeight + baseSpacing
        + visibleRows * themeCellHeight + (!wallpaperMode && statusText !== "" ? 20 : 0)
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color frameColor: DesktopTheme.colors.frame
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent

    readonly property var choices: {
        const query = wallpaperMode ? "" : searchable(search.text.trim())
        return entries.filter(choice => !query || searchable(choice.name).includes(query))
    }
    readonly property int selectionIndex: choices.findIndex(item => item.key === selectedKey)
    readonly property var choice: choices[selectionIndex] ?? null
    readonly property var visibleChoices: {
        const cell = Math.max(1, gallery.cellHeight)
        const start = Math.max(0, Math.floor((gallery.contentY - gallery.originY) / cell))
        const rows = Math.ceil(gallery.height / cell) + 1
        return choices.slice(start * columns, (start + rows) * columns)
    }

    width: Math.max(0, Math.min(680, (parent?.width ?? 696) - 16))
    height: Math.max(0, Math.min(preferredHeight, (parent?.height ?? preferredHeight + 16) - 16))
    padding: basePadding
    closePolicy: Popup.CloseOnEscape
    focus: true

    onAboutToShow: resetSearch()
    onOpened: {
        if (wallpaperMode)
            gallery.forceActiveFocus()
        else
            search.forceActiveFocus()
        Qt.callLater(gallery.revealSelection)
    }
    onChoicesChanged: {
        if (!choices.some(item => item.key === selectedKey))
            selectAppliedOrFirst()
    }

    function searchable(value: string): string {
        return value.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()
    }

    function selectAppliedOrFirst() {
        const appliedIndex = choices.findIndex(item => item.key === appliedKey)
        selectedKey = choices[Math.max(0, appliedIndex)]?.key ?? ""
    }

    function moveSelection(offset: int) {
        if (!choices.length)
            return
        const index = Math.max(0, gallery.currentIndex)
        const target = index + offset
        if (offset === -columns && index < columns)
            return
        if (offset === columns && Math.floor(index / columns) === Math.floor((choices.length - 1) / columns))
            return
        selectedKey = choices[Math.max(0, Math.min(choices.length - 1, target))].key
    }

    function navigate(event): void {
        if (event.modifiers !== Qt.NoModifier)
            return
        const verticalStep = choices.length <= columns ? 1 : columns
        const offset = event.key === Qt.Key_Left ? -1 : event.key === Qt.Key_Right ? 1
            : event.key === Qt.Key_Up ? -verticalStep : event.key === Qt.Key_Down ? verticalStep : 0
        if (offset !== 0) {
            moveSelection(offset)
            event.accepted = true
        }
    }

    function artwork(number: int): url {
        return artworkDirectory + "synthetic-" + number + ".png"
    }

    function resetSearch() {
        search.clear()
        selectAppliedOrFirst()
        gallery.positionViewAtBeginning()
    }

    function activateSelection() {
        if (canApply)
            activated()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.baseSpacing

        RowLayout {
            Layout.fillWidth: true
            visible: !panel.wallpaperMode
            spacing: ShellStyle.inlineGap
            PanelSearch {
                id: search
                objectName: "appearanceSearch"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                implicitHeight: panel.headerHeight
                filled: !panel.wallpaperMode
                framed: true
                textFamily: panel.fontFamily
                iconFamily: panel.iconFamily
                placeholderText: panel.wallpaperMode ? qsTr("Buscar papel de parede") : qsTr("Buscar tema")
                Keys.onPressed: event => panel.navigate(event)
                onAccepted: panel.activateSelection()
            }
            RowLayout {
                visible: !panel.wallpaperMode
                spacing: ShellStyle.rowGap
                RadioRow {
                    objectName: "appearanceLightMode"
                    Layout.preferredWidth: panel.compact ? 55 : 72
                    Layout.preferredHeight: panel.headerHeight
                    text: qsTr("Claro")
                    textAlignment: Text.AlignHCenter
                    fontFamily: panel.fontFamily
                    textPixelSize: ShellStyle.captionSize
                    leftPadding: 4
                    rightPadding: 4
                    selected: DesktopTheme.mode === "light"
                    Accessible.name: qsTr("Modo claro")
                    Accessible.checkable: true
                    Accessible.checked: selected
                    onClicked: panel.appearanceModeRequested("light")
                    Keys.onEnterPressed: click()
                    Keys.onReturnPressed: click()
                }
                RadioRow {
                    objectName: "appearanceDarkMode"
                    Layout.preferredWidth: panel.compact ? 62 : 72
                    Layout.preferredHeight: panel.headerHeight
                    text: qsTr("Escuro")
                    textAlignment: Text.AlignHCenter
                    fontFamily: panel.fontFamily
                    textPixelSize: ShellStyle.captionSize
                    leftPadding: 4
                    rightPadding: 4
                    selected: DesktopTheme.mode === "dark"
                    Accessible.name: qsTr("Modo escuro")
                    Accessible.checkable: true
                    Accessible.checked: selected
                    onClicked: panel.appearanceModeRequested("dark")
                    Keys.onEnterPressed: click()
                    Keys.onReturnPressed: click()
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            GridView {
                id: gallery

                objectName: "appearanceGallery"
                anchors.fill: parent
                model: panel.choices
                currentIndex: panel.selectionIndex
                cellWidth: Math.floor(width / panel.columns)
                cellHeight: panel.themeCellHeight + (panel.wallpaperMode
                    ? Math.floor((panel.headerHeight + panel.baseSpacing) / panel.visibleRows) : 0)
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                visible: count > 0
                activeFocusOnTab: true
                keyNavigationEnabled: false
                Accessible.role: Accessible.List
                Accessible.name: panel.wallpaperMode ? qsTr("Papéis de parede") : qsTr("Temas")
                Keys.onPressed: event => {
                    if (panel.wallpaperMode && count && event.modifiers === Qt.NoModifier
                            && (event.key === Qt.Key_Home || event.key === Qt.Key_End)) {
                        panel.selectedKey = panel.choices[event.key === Qt.Key_Home ? 0 : count - 1].key
                        event.accepted = true
                    } else {
                        panel.navigate(event)
                    }
                }
                Keys.onReturnPressed: panel.activateSelection()
                Keys.onEnterPressed: panel.activateSelection()
                Keys.onSpacePressed: panel.activateSelection()
                ScrollBar.vertical: ScrollBar {}
                onCurrentIndexChanged: Qt.callLater(revealSelection)
                onHeightChanged: Qt.callLater(revealSelection)

                function revealSelection() {
                    if (currentIndex >= 0 && visible) {
                        forceLayout()
                        positionViewAtIndex(currentIndex, GridView.Contain)
                    }
                }

                delegate: Button {
                    id: tile

                    required property int index
                    required property var modelData
                    readonly property bool selected: gallery.currentIndex === index
                    readonly property bool active: panel.appliedKey === modelData.key

                    width: gallery.cellWidth
                    height: gallery.cellHeight
                    focusPolicy: Qt.NoFocus
                    Accessible.name: modelData.name
                    Accessible.checkable: true
                    Accessible.checked: active
                    Accessible.selected: selected
                    onClicked: {
                        panel.selectedKey = modelData.key
                        panel.activateSelection()
                        if (panel.wallpaperMode)
                            gallery.forceActiveFocus()
                        else
                            search.forceActiveFocus()
                    }

                    background: Item {}

                    contentItem: Item {
                        Rectangle {
                            id: card

                            readonly property int artworkInset: radius > 0 ? 4 : 0
                            anchors.fill: parent
                            anchors.margins: 3
                            clip: true
                            color: radius > 0 ? DesktopTheme.colors.tile : "transparent"
                            radius: ShellStyle.controlRadius

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: card.artworkInset
                                anchors.bottomMargin: panel.wallpaperMode ? card.artworkInset : 23
                                color: tile.modelData.desktop ?? DesktopTheme.colors.tile
                            }

                            Image {
                                anchors.fill: parent
                                anchors.margins: card.artworkInset
                                anchors.bottomMargin: panel.wallpaperMode ? card.artworkInset : 23
                                visible: panel.wallpaperMode || !!tile.modelData.preview
                                source: tile.modelData.directory ? ""
                                    : !panel.wallpaperMode ? (tile.modelData.preview ?? "")
                                    : panel.wallpaperPreviews === null ? (tile.modelData.video ? "" : tile.modelData.source)
                                    : panel.wallpaperPreviews[tile.modelData.previewKey] ?? ""
                                sourceSize.width: 380
                                sourceSize.height: panel.wallpaperMode ? 380 : 0
                                autoTransform: panel.wallpaperMode
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: tile.modelData.directory ?? false
                                text: "▸"
                                color: panel.accent
                                font.family: panel.fontFamily
                                font.pixelSize: 24
                            }

                            Rectangle {
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.margins: 4
                                width: 20
                                height: 18
                                radius: Math.min(3, ShellStyle.controlRadius)
                                visible: tile.modelData.video ?? false
                                color: panel.frameColor

                                Text {
                                    anchors.centerIn: parent
                                    text: "▶"
                                    color: panel.foreground
                                    font.pixelSize: ShellStyle.captionSize
                                }
                            }

                            Item {
                                anchors.fill: parent
                                anchors.bottomMargin: 23
                                visible: !panel.wallpaperMode && !tile.modelData.preview

                                Rectangle {
                                    x: parent.width * 0.1
                                    y: parent.height * 0.2
                                    width: parent.width * 0.47
                                    height: parent.height * 0.6
                                    color: tile.modelData.window ?? "transparent"
                                    border.width: 2
                                    border.color: tile.modelData.accent ?? panel.accent
                                    radius: ShellStyle.controlRadius

                                    Column {
                                        anchors.left: parent.left
                                        anchors.top: parent.top
                                        anchors.margins: 7
                                        spacing: 4

                                        Rectangle {
                                            width: 21
                                            height: 2
                                            color: tile.modelData.accent ?? "transparent"
                                        }

                                        Rectangle {
                                            width: 12
                                            height: 2
                                            color: tile.modelData.text ?? "transparent"
                                        }
                                    }
                                }

                                Rectangle {
                                    x: parent.width * 0.63
                                    y: parent.height * 0.2
                                    width: parent.width * 0.27
                                    height: parent.height * 0.6
                                    color: tile.modelData.window ?? "transparent"
                                    border.width: 2
                                    border.color: tile.modelData.text ?? panel.secondary
                                    radius: ShellStyle.controlRadius
                                    opacity: 0.6
                                }
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 21
                                visible: !panel.wallpaperMode
                                color: panel.wallpaperMode ? Qt.rgba(panel.frameColor.r, panel.frameColor.g, panel.frameColor.b, 0.87) : "transparent"

                                Text {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: tile.modelData.name
                                    color: panel.foreground
                                    font.family: panel.fontFamily
                                    font.pixelSize: ShellStyle.captionSize
                                    textFormat: Text.PlainText
                                    width: parent.width - 12
                                    elide: Text.ElideRight
                                }
                            }

                            Rectangle {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 4
                                width: 16
                                height: 16
                                radius: Math.min(3, ShellStyle.controlRadius)
                                color: panel.accent
                                objectName: "appearanceAppliedMarker"
                                visible: tile.active

                                Text {
                                    anchors.centerIn: parent
                                    text: "✓"
                                    color: DesktopTheme.colors.frame
                                    font.family: panel.fontFamily
                                    font.pixelSize: 12
                                }
                            }

                            Rectangle {
                                anchors.fill: parent
                                color: "transparent"
                                radius: card.radius
                                border.width: tile.selected ? ShellStyle.focusStroke : tile.hovered ? 1 : 0
                                border.color: tile.selected ? ShellStyle.menuFocusInk : panel.secondary
                            }
                        }
                    }

                    padding: 0
                }
            }

            Text {
                objectName: "appearanceEmpty"
                anchors.centerIn: parent
                visible: !gallery.visible
                text: panel.emptyText
                color: panel.secondary
                font.family: panel.fontFamily
                font.pixelSize: 13
            }
        }

        Label {
            Layout.fillWidth: true
            visible: panel.statusText !== ""
            text: panel.statusText
            elide: Text.ElideLeft
            color: panel.secondary
            font.family: panel.fontFamily
            font.pixelSize: 11
        }

    }
}
