pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    required property bool wallpaperMode
    property string appliedKey: ""
    signal applied(var choice)

    readonly property bool compact: height < 275
    readonly property color foreground: "#e9e1f1"
    readonly property color secondary: "#b2a8bf"
    readonly property color accent: "#cbb8f4"
    readonly property var themes: [
        { key: "graphite", name: qsTr("Grafite"), wallpaper: 5, desktop: "#2c323d", window: "#0d0e12", text: "#afb1bc", accent: "#cbb8f4" },
        { key: "amethyst", name: qsTr("Ametista"), wallpaper: 3, desktop: "#393045", window: "#252036", text: "#e9d8fa", accent: "#d4b0f5" },
        { key: "aurora", name: qsTr("Aurora"), wallpaper: 1, desktop: "#234339", window: "#142822", text: "#d0eae0", accent: "#89d7b5" },
        { key: "dusk", name: qsTr("Crepúsculo"), wallpaper: 4, desktop: "#56424a", window: "#312229", text: "#ead7d0", accent: "#efb49e" },
        { key: "frost", name: qsTr("Geada"), wallpaper: 2, desktop: "#354655", window: "#1c2b3a", text: "#dcebf3", accent: "#99cbea" },
        { key: "coral", name: qsTr("Coral"), wallpaper: 6, desktop: "#574056", window: "#281d33", text: "#f1dcea", accent: "#efa4cd" }
    ]
    readonly property var wallpapers: [
        { key: "1", name: qsTr("Verde e ouro"), wallpaper: 1 },
        { key: "2", name: qsTr("Luz vertical"), wallpaper: 2 },
        { key: "3", name: qsTr("Azul e lilás"), wallpaper: 3 },
        { key: "4", name: qsTr("Horizonte quente"), wallpaper: 4 },
        { key: "5", name: qsTr("Luz violeta"), wallpaper: 5 },
        { key: "6", name: qsTr("Faixas coral"), wallpaper: 6 }
    ]
    readonly property var choices: {
        const query = search.text.trim().toLowerCase()
        return (wallpaperMode ? wallpapers : themes).filter(choice => choice.name.toLowerCase().includes(query))
    }
    readonly property var selection: choices[gallery.currentIndex] ?? null

    objectName: wallpaperMode ? "wallpaperPanel" : "themePanel"
    width: Math.min(452, parent.width - 16)
    height: Math.min(416, parent.height - 16)
    padding: compact ? 8 : 12
    closePolicy: Popup.CloseOnEscape
    focus: true

    onAboutToShow: {
        search.clear()
        const appliedIndex = choices.findIndex(choice => choice.key === appliedKey)
        gallery.currentIndex = Math.max(0, appliedIndex)
    }
    onOpened: search.forceActiveFocus()
    onChoicesChanged: {
        gallery.currentIndex = choices.length ? 0 : -1
        gallery.positionViewAtBeginning()
    }

    function moveSelection(offset: int) {
        if (choices.length)
            gallery.currentIndex = Math.max(0, Math.min(choices.length - 1, gallery.currentIndex + offset))
    }

    function applySelection() {
        if (selection)
            applied(selection)
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.compact ? 4 : 8

        RowLayout {
            Layout.fillWidth: true

            Label {
                Layout.fillWidth: true
                text: panel.wallpaperMode ? qsTr("Papéis de parede") : qsTr("Temas")
                color: panel.foreground
                font.family: panel.fontFamily
                font.weight: Font.Medium
                font.pixelSize: panel.compact ? 16 : 19
            }

            Label {
                text: qsTr("Prévia")
                color: panel.secondary
                font.family: panel.fontFamily
                font.pixelSize: 11
            }
        }

        PanelSearch {
            id: search

            objectName: "appearanceSearch"
            Layout.fillWidth: true
            implicitHeight: panel.compact ? 26 : 32
            textFamily: panel.fontFamily
            iconFamily: panel.iconFamily
            placeholderText: panel.wallpaperMode ? qsTr("Buscar papel de parede") : qsTr("Buscar tema")
            Keys.onUpPressed: panel.moveSelection(-2)
            Keys.onDownPressed: panel.moveSelection(2)
            onAccepted: panel.applySelection()
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            GridView {
                id: gallery

                objectName: "appearanceGallery"
                anchors.fill: parent
                model: panel.choices
                cellWidth: Math.floor(width / 2)
                cellHeight: panel.compact ? Math.max(46, Math.floor(height / 2)) : 90
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                visible: count > 0
                activeFocusOnTab: true
                keyNavigationEnabled: false
                Accessible.role: Accessible.List
                Accessible.name: panel.wallpaperMode ? qsTr("Papéis de parede") : qsTr("Temas")
                Keys.onLeftPressed: panel.moveSelection(-1)
                Keys.onRightPressed: panel.moveSelection(1)
                Keys.onUpPressed: panel.moveSelection(-2)
                Keys.onDownPressed: panel.moveSelection(2)
                Keys.onReturnPressed: panel.applySelection()
                Keys.onEnterPressed: panel.applySelection()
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
                    onClicked: {
                        gallery.currentIndex = index
                        search.forceActiveFocus()
                    }

                    background: Item {}

                    contentItem: Item {
                        Item {
                            id: card

                            anchors.fill: parent
                            anchors.margins: 3
                            clip: true

                            Image {
                                anchors.fill: parent
                                source: "../preview/wallpapers/synthetic-" + tile.modelData.wallpaper + ".png"
                                sourceSize.width: 380
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }

                            Item {
                                anchors.fill: parent
                                visible: !panel.wallpaperMode

                                Rectangle {
                                    anchors.top: parent.top
                                    width: parent.width
                                    height: 8
                                    color: tile.modelData.window ?? "transparent"

                                    Rectangle {
                                        x: 9
                                        width: 15
                                        height: 2
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: tile.modelData.accent ?? "transparent"
                                    }
                                }

                                Rectangle {
                                    x: parent.width * 0.1
                                    y: 16
                                    width: parent.width * 0.46
                                    height: Math.max(12, parent.height * 0.5)
                                    color: tile.modelData.window ?? "transparent"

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
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 21
                                color: "#df1d1b25"

                                Text {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: tile.modelData.name
                                    color: panel.foreground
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
                                visible: tile.active

                                Text {
                                    anchors.centerIn: parent
                                    text: "✓"
                                    color: "#1d1b25"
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
                text: qsTr("Nenhum resultado")
                color: panel.secondary
                font.family: panel.fontFamily
                font.pixelSize: 13
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Text {
                objectName: "appearanceSelection"
                Layout.fillWidth: true
                text: panel.selection?.name ?? ""
                color: panel.foreground
                font.family: panel.fontFamily
                font.pixelSize: 12
                elide: Text.ElideRight
            }

            RadioRow {
                objectName: "appearanceApply"
                implicitHeight: panel.compact ? 25 : 29
                fontFamily: panel.fontFamily
                enabled: panel.selection !== null && panel.selection.key !== panel.appliedKey
                text: panel.selection && panel.selection.key === panel.appliedKey
                    ? qsTr("Aplicado na prévia") : qsTr("Aplicar na prévia")
                textColor: enabled ? panel.accent : panel.secondary
                onClicked: panel.applySelection()
                Keys.onReturnPressed: panel.applySelection()
            }
        }
    }
}
