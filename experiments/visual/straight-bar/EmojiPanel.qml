pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "fixtures/EmojiSamples.js" as EmojiSamples
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    readonly property bool compact: height < 260
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property color separator: DesktopTheme.colors.divider
    readonly property var categories: EmojiSamples.categories
    readonly property int columns: Math.max(1, Math.floor(grid.width / (compact ? 36 : 44)))
    readonly property string query: EmojiSamples.searchText(search.text)
    readonly property var results: {
        if (query === "")
            return categoryIndex === 0 ? recent : categories[categoryIndex].entries
        return EmojiSamples.catalog.filter(entry =>
            EmojiSamples.searchText(entry.join(" ")).includes(query))
    }
    readonly property var selection: results[grid.currentIndex] ?? null
    property int categoryIndex: 1
    property var recent: []
    property string feedback: ""

    objectName: "emojiPanel"
    width: Math.min(408, parent.width - 16)
    height: Math.min(344, parent.height - 16)
    padding: compact ? 8 : 12
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        search.clear()
        categoryIndex = 1
        resetSelection()
    }
    onOpened: search.forceActiveFocus()
    onResultsChanged: resetSelection()

    function resetSelection() {
        feedback = ""
        grid.currentIndex = results.length ? 0 : -1
        grid.positionViewAtBeginning()
    }

    function chooseCategory(index: int) {
        categoryIndex = (index + categories.length) % categories.length
        search.clear()
        resetSelection()
    }

    function handleCategoryKey(event: KeyEvent) {
        if (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown) {
            chooseCategory(categoryIndex + (event.key === Qt.Key_PageUp ? -1 : 1))
            event.accepted = true
        }
    }

    function moveSelection(step: int) {
        if (results.length)
            grid.currentIndex = Math.max(0, Math.min(results.length - 1, grid.currentIndex + step))
    }

    function copySelection() {
        if (!selection)
            return
        const chosen = selection
        const index = grid.currentIndex
        const nextRecent = [chosen, ...recent.filter(entry => entry[0] !== chosen[0])].slice(0, 16)
        recent = nextRecent
        if (categoryIndex === 0 && query === "")
            grid.currentIndex = 0
        else
            grid.currentIndex = index
        feedback = qsTr("Cópia simulada")
    }

    background: PanelFrame {}

    contentItem: RowLayout {
        spacing: panel.compact ? 6 : 10

        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: panel.compact ? 1 : 4

            Repeater {
                model: panel.categories

                delegate: Button {
                    id: categoryButton

                    required property int index
                    required property var modelData
                    readonly property bool chosen: panel.query === "" && panel.categoryIndex === index

                    objectName: "emojiCategory" + index
                    implicitWidth: panel.compact ? 26 : 34
                    implicitHeight: panel.compact ? 22 : 32
                    Accessible.name: modelData.label
                    Accessible.checkable: true
                    Accessible.checked: chosen
                    ToolTip.text: modelData.label
                    ToolTip.visible: hovered
                    ToolTip.delay: 350

                    onClicked: panel.chooseCategory(index)
                    Keys.onReturnPressed: panel.chooseCategory(index)
                    Keys.onEnterPressed: panel.chooseCategory(index)

                    background: Rectangle {
                        color: categoryButton.chosen ? DesktopTheme.colors.selected : categoryButton.hovered ? DesktopTheme.colors.tile : "transparent"
                        border.color: panel.accent
                        border.width: categoryButton.activeFocus ? 2 : 0

                        Rectangle {
                            anchors.left: parent.left
                            width: 2
                            height: parent.height
                            visible: categoryButton.chosen
                            color: panel.accent
                        }
                    }

                    contentItem: Text {
                        text: categoryButton.modelData.icon
                        color: categoryButton.chosen ? panel.accent : panel.secondary
                        font.family: panel.iconFamily
                        font.pixelSize: panel.compact ? 16 : 19
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        Rectangle {
            Layout.fillHeight: true
            implicitWidth: 1
            color: panel.separator
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: panel.compact ? 4 : 7

            TextField {
                id: search

                objectName: "emojiSearch"
                Layout.fillWidth: true
                implicitHeight: panel.compact ? 28 : 34
                leftPadding: 26
                placeholderText: qsTr("Buscar emoji")
                placeholderTextColor: panel.secondary
                Accessible.name: placeholderText
                font.family: panel.fontFamily
                font.pixelSize: 13
                color: panel.foreground
                Keys.onUpPressed: panel.moveSelection(-panel.columns)
                Keys.onDownPressed: panel.moveSelection(panel.columns)
                Keys.onPressed: event => panel.handleCategoryKey(event)
                onAccepted: panel.copySelection()

                background: Item {
                    Text {
                        x: 3
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\uef7a"
                        color: panel.accent
                        font.family: panel.iconFamily
                        font.pixelSize: 17
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: search.activeFocus ? 2 : 1
                        color: search.activeFocus ? panel.accent : panel.separator
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                GridView {
                    id: grid

                    objectName: "emojiGrid"
                    anchors.fill: parent
                    cellWidth: Math.floor(width / panel.columns)
                    cellHeight: panel.compact ? 34 : 43
                    model: panel.results
                    clip: true
                    visible: count > 0
                    Accessible.role: Accessible.List
                    Accessible.name: qsTr("Resultados de emojis")
                    activeFocusOnTab: true
                    keyNavigationEnabled: false
                    boundsBehavior: Flickable.StopAtBounds

                    onCurrentIndexChanged: {
                        panel.feedback = ""
                        Qt.callLater(revealSelection)
                    }
                    onWidthChanged: Qt.callLater(revealSelection)
                    onHeightChanged: Qt.callLater(revealSelection)
                    Keys.onLeftPressed: panel.moveSelection(-1)
                    Keys.onRightPressed: panel.moveSelection(1)
                    Keys.onUpPressed: panel.moveSelection(-panel.columns)
                    Keys.onDownPressed: panel.moveSelection(panel.columns)
                    Keys.onPressed: event => panel.handleCategoryKey(event)
                    Keys.onReturnPressed: panel.copySelection()
                    Keys.onEnterPressed: panel.copySelection()

                    function revealSelection() {
                        if (currentIndex >= 0 && visible) {
                            forceLayout()
                            positionViewAtIndex(currentIndex, GridView.Contain)
                        }
                    }

                    ScrollBar.vertical: ScrollBar {}

                    delegate: Button {
                        id: emoji

                        required property var modelData
                        required property int index
                        readonly property bool selected: grid.currentIndex === index

                        width: grid.cellWidth
                        height: grid.cellHeight
                        focusPolicy: Qt.NoFocus
                        Accessible.name: modelData[1]
                        Accessible.checkable: true
                        Accessible.checked: selected
                        onClicked: {
                            grid.currentIndex = index
                            panel.copySelection()
                        }

                        background: Rectangle {
                            anchors.fill: parent
                            anchors.margins: 2
                            color: emoji.selected ? DesktopTheme.colors.selected : emoji.hovered ? DesktopTheme.colors.tile : "transparent"
                            border.width: emoji.selected && grid.activeFocus ? 2 : 0
                            border.color: panel.accent

                            Rectangle {
                                anchors.left: parent.left
                                width: 2
                                height: parent.height
                                visible: emoji.selected
                                color: panel.accent
                            }
                        }

                        contentItem: Text {
                            text: emoji.modelData[0]
                            font.family: "Noto Color Emoji"
                            font.pixelSize: panel.compact ? 19 : 24
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                Text {
                    objectName: "emojiEmpty"
                    anchors.centerIn: parent
                    visible: !grid.visible
                    text: panel.query !== "" ? qsTr("Nenhum emoji encontrado") : qsTr("Nenhum emoji recente")
                    font.family: panel.fontFamily
                    font.pixelSize: 13
                    color: panel.secondary
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: panel.separator
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.minimumHeight: 16

                Text {
                    objectName: "emojiSelection"
                    Layout.fillWidth: true
                    text: panel.selection ? panel.selection[1] : ""
                    color: panel.foreground
                    font.family: panel.fontFamily
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }

                Text {
                    objectName: "emojiFeedback"
                    text: panel.feedback
                    color: panel.accent
                    font.family: panel.fontFamily
                    font.pixelSize: 11
                }
            }
        }
    }
}
