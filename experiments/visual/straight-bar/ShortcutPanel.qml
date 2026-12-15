pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    property var entries: [
        {keys: "SUPER + ENTER", description: qsTr("Abrir terminal"), submap: ""},
        {keys: "SUPER + SHIFT + F", description: qsTr("Abrir gerenciador de arquivos"), submap: ""},
        {keys: "SUPER + F", description: qsTr("Alternar tela cheia"), submap: ""}
    ]
    property string liveError: ""
    property string selectedKey: ""
    property string lastQuery: ""
    property int selectionIndex: -1
    readonly property bool compact: width < 502
    readonly property int preferredWidth: 720
    readonly property int preferredHeight: 560
    readonly property string query: normalize(search.text)
    readonly property var filteredEntries: {
        if (liveError)
            return []
        return query ? entries.filter(entry => normalize([entry.keys, entry.description, entry.submap].join(" ")).includes(query))
            : entries
    }

    objectName: "shortcutPanel"
    width: parent ? Math.min(preferredWidth, parent.width - 16) : preferredWidth
    height: parent ? Math.min(preferredHeight, parent.height - 16) : preferredHeight
    padding: compact ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    closePolicy: Popup.CloseOnEscape
    onAboutToShow: {
        search.clear()
        choose(0)
        list.positionViewAtBeginning()
    }
    onOpened: search.forceActiveFocus()
    onSelectionIndexChanged: list.currentIndex = selectionIndex
    onFilteredEntriesChanged: {
        const current = filteredEntries[selectionIndex]
        const index = query === lastQuery && selectedKey
            ? (current && entryKey(current) === selectedKey
                ? selectionIndex : filteredEntries.findIndex(entry => entryKey(entry) === selectedKey))
            : -1
        lastQuery = query
        choose(index)
        if (index < 0)
            list.positionViewAtBeginning()
        Qt.callLater(list.revealCurrent)
    }

    function normalize(value: string): string {
        return value.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()
            .replace(/\s*\+\s*/g, " + ").replace(/\s+/g, " ").trim()
    }

    function entryKey(entry): string {
        return JSON.stringify([entry.keys, entry.description, entry.submap])
    }

    function choose(index: int) {
        selectionIndex = filteredEntries.length ? Math.max(0, Math.min(filteredEntries.length - 1, index)) : -1
        const entry = filteredEntries[selectionIndex]
        selectedKey = entry ? entryKey(entry) : ""
    }

    function moveSelection(step: int) {
        choose(selectionIndex + step)
    }

    background: PanelFrame {}
    contentItem: ColumnLayout {
        spacing: ShellStyle.inlineGap

        PanelTitle {
            Layout.fillWidth: true
            title: qsTr("Atalhos de teclado")
            fontFamily: panel.fontFamily
            iconFamily: panel.iconFamily
            glyph: Icons.shortcuts
        }

        PanelSearch {
            id: search
            objectName: "shortcutSearch"
            Layout.fillWidth: true
            implicitHeight: panel.compact ? ShellStyle.compactSearchHeight : ShellStyle.searchHeight
            placeholderText: qsTr("Buscar comando ou tecla")
            textFamily: panel.fontFamily
            iconFamily: panel.iconFamily
            filled: true
            framed: true
            font.pixelSize: panel.compact ? ShellStyle.captionSize : ShellStyle.textSize
            Keys.onUpPressed: panel.moveSelection(-1)
            Keys.onDownPressed: panel.moveSelection(1)
            Keys.onPressed: event => {
                if (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown) {
                    const count = Math.max(1, Math.floor(list.height / ((list.currentItem?.height ?? 40) + list.spacing)))
                    panel.moveSelection(event.key === Qt.Key_PageUp ? -count : count)
                    event.accepted = true
                }
                if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_Home || event.key === Qt.Key_End)) {
                    panel.choose(event.key === Qt.Key_Home ? 0 : panel.filteredEntries.length - 1)
                    event.accepted = true
                }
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
                spacing: ShellStyle.rowGap
                model: panel.filteredEntries
                keyNavigationEnabled: false
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                onCurrentIndexChanged: Qt.callLater(revealCurrent)
                onHeightChanged: Qt.callLater(revealCurrent)
                function revealCurrent() {
                    if (currentIndex !== panel.selectionIndex)
                        currentIndex = panel.selectionIndex
                    if (currentIndex >= 0 && visible) {
                        forceLayout()
                        positionViewAtIndex(currentIndex, ListView.Contain)
                    }
                }
                delegate: ItemDelegate {
                    id: row
                    required property int index
                    required property var modelData
                    readonly property bool selected: panel.selectionIndex === index
                    width: list.width
                    height: Math.max(40, contentItem.implicitHeight + topPadding + bottomPadding)
                    padding: 7
                    leftPadding: ShellStyle.rowInset
                    rightPadding: ShellStyle.rowInset
                    focusPolicy: Qt.NoFocus
                    Accessible.name: [modelData.description, modelData.keys, modelData.submap].filter(Boolean).join(", ")
                    onClicked: {
                        panel.choose(row.index)
                        search.forceActiveFocus()
                    }
                    background: Rectangle {
                        color: row.selected ? DesktopTheme.colors.selected
                            : row.hovered ? DesktopTheme.colors.tile : "transparent"
                        Rectangle {
                            visible: row.selected
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            width: ShellStyle.focusStroke
                            height: parent.height - 2 * row.topPadding
                            color: DesktopTheme.colors.accent
                        }
                    }
                    contentItem: GridLayout {
                        columns: panel.compact ? 1 : 2
                        rowSpacing: 4
                        columnSpacing: ShellStyle.inlineGap

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 2

                            Text {
                                objectName: "shortcutDescription"
                                Layout.fillWidth: true
                                text: row.modelData.description
                                textFormat: Text.PlainText
                                color: DesktopTheme.colors.foreground
                                font.family: panel.fontFamily
                                font.pixelSize: ShellStyle.textSize
                                font.weight: row.selected ? Font.DemiBold : Font.Normal
                                wrapMode: Text.Wrap
                            }

                            Text {
                                objectName: "shortcutSubmap"
                                Layout.fillWidth: true
                                visible: Boolean(row.modelData.submap)
                                text: qsTr("Modo · %1").arg(row.modelData.submap)
                                textFormat: Text.PlainText
                                color: row.selected ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
                                font.family: panel.fontFamily
                                font.pixelSize: ShellStyle.captionSize
                                wrapMode: Text.Wrap
                            }
                        }

                        Text {
                            objectName: "shortcutKeys"
                            Layout.fillWidth: panel.compact
                            Layout.preferredWidth: panel.compact ? -1 : Math.round(row.width * 0.38)
                            Layout.minimumWidth: 0
                            Layout.alignment: Qt.AlignVCenter
                            text: row.modelData.keys
                            textFormat: Text.PlainText
                            horizontalAlignment: panel.compact ? Text.AlignLeft : Text.AlignRight
                            color: row.selected ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
                            font.family: panel.fontFamily
                            font.pixelSize: ShellStyle.captionSize
                            wrapMode: Text.Wrap
                        }
                    }
                }
            }
            Text {
                anchors.centerIn: parent
                objectName: "shortcutFeedback"
                width: parent.width
                visible: panel.liveError !== "" || list.count === 0
                text: panel.liveError || qsTr("Nenhum atalho encontrado")
                textFormat: Text.PlainText
                color: DesktopTheme.colors.muted
                font.family: panel.fontFamily
                font.pixelSize: ShellStyle.textSize
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
            }
        }
    }
}
