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
    property string actionText: choice?.key === appliedKey ? qsTr("Aplicado") : qsTr("Aplicar")
    property alias headerAction: headerExtras.data
    property alias footerAction: footerExtras.data
    signal activated()
    signal appearanceModeRequested(string mode)

    readonly property bool compact: height < 275
    readonly property int columns: wallpaperMode || width < 340 ? 2 : 3
    readonly property int preferredHeight: wallpaperMode ? 416
        : 80 + Math.max(1, Math.ceil(choices.length / columns)) * (width < 340 ? 84 : 105)
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color frameColor: DesktopTheme.colors.frame
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent

    readonly property var choices: {
        const query = search.text.trim().toLowerCase()
        return entries.filter(choice => choice.name.toLowerCase().includes(query))
    }
    readonly property var choice: choices[gallery.currentIndex] ?? null

    width: Math.min(452, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - 16)
    padding: compact ? 8 : 12
    closePolicy: Popup.CloseOnEscape
    focus: true

    onAboutToShow: {
        resetSearch()
        const appliedIndex = choices.findIndex(choice => choice.key === appliedKey)
        gallery.currentIndex = Math.max(appliedIndex, gallery.currentIndex)
    }
    onOpened: search.forceActiveFocus()
    onChoicesChanged: {
        const appliedIndex = choices.findIndex(choice => choice.key === appliedKey)
        gallery.currentIndex = choices.length ? Math.max(0, appliedIndex) : -1
        gallery.positionViewAtBeginning()
    }

    function moveSelection(offset: int) {
        if (choices.length)
            gallery.currentIndex = Math.max(0, Math.min(choices.length - 1, gallery.currentIndex + offset))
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
            visible: panel.wallpaperMode || headerExtras.children.length > 0

            Label {
                Layout.fillWidth: true
                text: panel.wallpaperMode ? qsTr("Papéis de parede") : qsTr("Temas")
                color: panel.foreground
                font.family: panel.fontFamily
                font.weight: Font.Medium
                font.pixelSize: panel.compact ? 16 : 17
            }

            RowLayout { id: headerExtras }
        }

        RowLayout {
            Layout.fillWidth: true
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
                Keys.onUpPressed: panel.moveSelection(-panel.columns)
                Keys.onDownPressed: panel.moveSelection(panel.columns)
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
                cellHeight: panel.wallpaperMode
                    ? (panel.compact ? Math.max(46, Math.floor(height / 2))
                        : Math.max(64, Math.min(90, Math.floor(height / 3))))
                    : Math.max(62, Math.floor(cellWidth * 0.65) + 23)
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                visible: count > 0
                activeFocusOnTab: true
                keyNavigationEnabled: false
                Accessible.role: Accessible.List
                Accessible.name: panel.wallpaperMode ? qsTr("Papéis de parede") : qsTr("Temas")
                Keys.onLeftPressed: panel.moveSelection(-1)
                Keys.onRightPressed: panel.moveSelection(1)
                Keys.onUpPressed: panel.moveSelection(-panel.columns)
                Keys.onDownPressed: panel.moveSelection(panel.columns)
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
                        if (!panel.wallpaperMode)
                            panel.activateSelection()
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
                                source: tile.modelData.directory || tile.modelData.video ? "" : (panel.wallpaperMode ? (tile.modelData.source ?? "") : (tile.modelData.preview ?? ""))
                                sourceSize.width: 380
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

        RowLayout {
            Layout.fillWidth: true
            visible: panel.wallpaperMode

            Text {
                objectName: "appearanceSelection"
                Layout.fillWidth: true
                text: panel.choice?.name ?? ""
                color: panel.foreground
                font.family: panel.fontFamily
                font.pixelSize: 12
                elide: Text.ElideRight
            }

            RowLayout { id: footerExtras }

            RadioRow {
                objectName: panel.wallpaperMode ? "wallpaperApply" : "appearanceApply"
                implicitHeight: panel.compact ? 25 : 29
                fontFamily: panel.fontFamily
                enabled: panel.canApply
                text: panel.actionText
                textColor: enabled ? panel.accent : panel.secondary
                onClicked: panel.activateSelection()
                Keys.onReturnPressed: panel.activateSelection()
            }
        }
    }
}
