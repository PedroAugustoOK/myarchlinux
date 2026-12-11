pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    property var entries: [
        {keys: "SUPER + ENTER", description: qsTr("Abrir terminal"), submap: ""},
        {keys: "SUPER + SHIFT + F", description: qsTr("Abrir gerenciador de arquivos"), submap: ""},
        {keys: "SUPER + F", description: qsTr("Alternar tela cheia"), submap: ""}
    ]
    property string liveError: ""
    readonly property int preferredWidth: 720
    readonly property int preferredHeight: 560
    readonly property var filteredEntries: {
        const query = search.text.trim().toLocaleLowerCase()
        return entries.filter(entry => [entry.keys, entry.description, entry.submap].join(" ").toLocaleLowerCase().includes(query))
    }

    objectName: "shortcutPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - 16)
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape
    onAboutToShow: { search.clear(); list.currentIndex = 0 }
    onOpened: search.forceActiveFocus()
    onFilteredEntriesChanged: {
        if (list.currentIndex >= filteredEntries.length)
            list.currentIndex = filteredEntries.length ? filteredEntries.length - 1 : -1
        else if (list.currentIndex < 0 && filteredEntries.length)
            list.currentIndex = 0
    }

    function moveSelection(step: int) {
        if (filteredEntries.length)
            list.currentIndex = Math.max(0, Math.min(filteredEntries.length - 1, list.currentIndex + step))
    }

    background: PanelFrame {}
    contentItem: ColumnLayout {
        spacing: 8
        TextField {
            id: search
            objectName: "shortcutSearch"
            Layout.fillWidth: true
            implicitHeight: 36
            placeholderText: qsTr("Atalhos de teclado…")
            placeholderTextColor: DesktopTheme.colors.muted
            Accessible.name: placeholderText
            font.family: panel.fontFamily
            font.pixelSize: 15
            color: DesktopTheme.colors.foreground
            onTextChanged: { list.currentIndex = 0; list.positionViewAtBeginning() }
            Keys.onUpPressed: panel.moveSelection(-1)
            Keys.onDownPressed: panel.moveSelection(1)
            background: Rectangle {
                color: "transparent"
                border.width: search.activeFocus ? 1 : 0
                border.color: DesktopTheme.colors.accent
            }
        }
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ListView {
                id: list
                objectName: "shortcutList"
                anchors.fill: parent
                clip: true
                spacing: 0
                model: panel.filteredEntries
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onCurrentIndexChanged: Qt.callLater(revealCurrent)
                onHeightChanged: Qt.callLater(revealCurrent)
                function revealCurrent() {
                    if (currentIndex >= 0 && visible) {
                        forceLayout()
                        positionViewAtIndex(currentIndex, ListView.Contain)
                    }
                }
                delegate: ItemDelegate {
                    id: row
                    required property int index
                    required property var modelData
                    width: list.width
                    height: 40
                    padding: 8
                    focusPolicy: Qt.NoFocus
                    Accessible.name: modelData.keys + ": " + modelData.description
                    onClicked: { list.currentIndex = row.index; search.forceActiveFocus() }
                    background: Rectangle {
                        color: list.currentIndex === row.index ? DesktopTheme.colors.selected
                            : row.hovered ? DesktopTheme.colors.tile : "transparent"
                    }
                    contentItem: RowLayout {
                        spacing: 8
                        Text {
                            objectName: "shortcutKeys"
                            Layout.preferredWidth: Math.max(90, row.width * 0.42)
                            text: row.modelData.keys
                            textFormat: Text.PlainText
                            color: list.currentIndex === row.index ? DesktopTheme.colors.accent : DesktopTheme.colors.foreground
                            font.family: panel.fontFamily
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                        Text {
                            text: "→"
                            color: list.currentIndex === row.index ? DesktopTheme.colors.accent : DesktopTheme.colors.muted
                            font.pixelSize: 15
                        }
                        Text {
                            objectName: "shortcutDescription"
                            Layout.fillWidth: true
                            text: row.modelData.description + (row.modelData.submap ? " (" + row.modelData.submap + ")" : "")
                            textFormat: Text.PlainText
                            color: list.currentIndex === row.index ? DesktopTheme.colors.accent : DesktopTheme.colors.foreground
                            font.family: panel.fontFamily
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                }
            }
            Text {
                anchors.centerIn: parent
                visible: panel.liveError !== "" || list.count === 0
                text: panel.liveError || qsTr("Nenhum atalho encontrado")
                textFormat: Text.PlainText
                color: DesktopTheme.colors.muted
                font.family: panel.fontFamily
                font.pixelSize: 13
            }
        }
    }
}
