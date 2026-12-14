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
    signal activated()
    signal appearanceModeRequested(string mode)

    readonly property bool compact: width < 340 || height < 170
    readonly property int columns: width < 340 ? 2 : 3
    readonly property int visibleRows: Math.min(2, Math.max(1, Math.ceil(choices.length / columns)))
    readonly property int basePadding: width < 340 ? 8 : 12
    readonly property int headerHeight: width < 340 ? 26 : 34
    readonly property int baseSpacing: width < 340 ? 4 : 8
    readonly property int themeCellHeight: Math.max(62, Math.floor(Math.floor((width - 2 * basePadding) / columns) * 0.65) + 23)
    readonly property int preferredHeight: 2 * basePadding + headerHeight + baseSpacing
        + visibleRows * themeCellHeight + (statusText !== "" ? 20 : 0)
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color frameColor: DesktopTheme.colors.frame
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent

    readonly property var choices: {
        const query = wallpaperMode ? "" : search.text.trim().toLowerCase()
        return entries.filter(choice => choice.name.toLowerCase().includes(query))
    }
    readonly property var choice: choices[gallery.currentIndex] ?? null
    readonly property var visibleChoices: {
        const cell = Math.max(1, gallery.cellHeight)
        const start = Math.max(0, Math.floor((gallery.contentY - gallery.originY) / cell))
        const rows = Math.ceil(gallery.height / cell) + 1
        return choices.slice(start * columns, (start + rows) * columns)
    }

    width: Math.min(680, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - 16)
    padding: compact ? 8 : 12
    closePolicy: Popup.CloseOnEscape
    focus: true

    onAboutToShow: {
        resetSearch()
        const appliedIndex = choices.findIndex(choice => choice.key === appliedKey)
        gallery.currentIndex = Math.max(appliedIndex, gallery.currentIndex)
    }
    onOpened: wallpaperMode ? gallery.forceActiveFocus() : search.forceActiveFocus()
    onChoicesChanged: {
        const appliedIndex = choices.findIndex(choice => choice.key === appliedKey)
        gallery.currentIndex = choices.length ? Math.max(0, appliedIndex) : -1
        gallery.positionViewAtBeginning()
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
        gallery.currentIndex = Math.max(0, Math.min(choices.length - 1, target))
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
        gallery.currentIndex = choices.length ? 0 : -1
        gallery.positionViewAtBeginning()
    }

    function activateSelection() {
        if (canApply)
            activated()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.compact ? 4 : 8

        RowLayout {
            Layout.fillWidth: true
            visible: !panel.wallpaperMode
            spacing: 8
            PanelSearch {
                id: search
                objectName: "appearanceSearch"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                implicitHeight: panel.compact ? 26 : 34
                filled: !panel.wallpaperMode
                textFamily: panel.fontFamily
                iconFamily: panel.iconFamily
                placeholderText: panel.wallpaperMode ? qsTr("Buscar papel de parede") : qsTr("Buscar tema")
                Keys.onPressed: event => panel.navigate(event)
                onAccepted: panel.activateSelection()
            }
            RowLayout {
                visible: !panel.wallpaperMode
                spacing: 0
                Button {
                    objectName: "appearanceLightMode"
                    Layout.preferredWidth: panel.width < 340 ? 26 : 32
                    Layout.preferredHeight: panel.compact ? 26 : 34
                    focusPolicy: Qt.StrongFocus
                    Accessible.name: qsTr("Modo claro")
                    Accessible.checkable: true
                    Accessible.checked: DesktopTheme.mode === "light"
                    onClicked: panel.appearanceModeRequested("light")
                    background: Rectangle { color: DesktopTheme.mode === "light" ? DesktopTheme.colors.selected : DesktopTheme.colors.tile }
                    contentItem: Text { text: "☼"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; color: DesktopTheme.mode === "light" ? panel.accent : panel.secondary; font.pixelSize: 17 }
                }
                Rectangle {
                    Layout.preferredWidth: panel.width < 340 ? 48 : 66
                    Layout.preferredHeight: panel.compact ? 26 : 34
                    color: DesktopTheme.colors.selected
                    Text { anchors.centerIn: parent; text: DesktopTheme.mode === "light" ? qsTr("☼ Claro") : qsTr("☾ Escuro"); color: panel.accent; font.family: panel.fontFamily; font.pixelSize: panel.width < 340 ? 10 : 12 }
                    Accessible.role: Accessible.StaticText
                    Accessible.name: DesktopTheme.mode === "light" ? qsTr("Modo claro ativo") : qsTr("Modo escuro ativo")
                }
                Button {
                    objectName: "appearanceDarkMode"
                    Layout.preferredWidth: panel.width < 340 ? 26 : 32
                    Layout.preferredHeight: panel.compact ? 26 : 34
                    focusPolicy: Qt.StrongFocus
                    Accessible.name: qsTr("Modo escuro")
                    Accessible.checkable: true
                    Accessible.checked: DesktopTheme.mode === "dark"
                    onClicked: panel.appearanceModeRequested("dark")
                    background: Rectangle { color: DesktopTheme.mode === "dark" ? DesktopTheme.colors.selected : DesktopTheme.colors.tile }
                    contentItem: Text { text: "☾"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; color: DesktopTheme.mode === "dark" ? panel.accent : panel.secondary; font.pixelSize: 17 }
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
                Keys.onPressed: event => panel.navigate(event)
                Keys.onReturnPressed: panel.activateSelection()
                Keys.onEnterPressed: panel.activateSelection()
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
                        gallery.currentIndex = index
                        panel.activateSelection()
                        if (panel.wallpaperMode)
                            gallery.forceActiveFocus()
                        else
                            search.forceActiveFocus()
                    }

                    background: Item {}

                    contentItem: Item {
                        Item {
                            id: card

                            anchors.fill: parent
                            anchors.margins: 3
                            clip: true

                            Rectangle {
                                anchors.fill: parent
                                anchors.bottomMargin: panel.wallpaperMode ? 0 : 23
                                color: tile.modelData.desktop ?? DesktopTheme.colors.tile
                            }

                            Image {
                                anchors.fill: parent
                                anchors.bottomMargin: panel.wallpaperMode ? 0 : 23
                                visible: panel.wallpaperMode || !!tile.modelData.preview
                                source: tile.modelData.directory || tile.modelData.video ? ""
                                    : !panel.wallpaperMode ? (tile.modelData.preview ?? "")
                                    : panel.wallpaperPreviews === null ? tile.modelData.source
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

                            Text {
                                anchors.centerIn: parent
                                visible: tile.modelData.video ?? false
                                text: "▶"
                                color: panel.foreground
                                font.pixelSize: 20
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
                                    color: tile.selected ? panel.accent : panel.foreground
                                    font.family: panel.fontFamily
                                    font.pixelSize: 11
                                }
                            }

                            Rectangle {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 4
                                width: 16
                                height: 16
                                color: panel.accent
                                visible: tile.active && panel.wallpaperMode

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
                                border.width: tile.selected || tile.hovered ? 2 : 0
                                border.color: panel.accent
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
