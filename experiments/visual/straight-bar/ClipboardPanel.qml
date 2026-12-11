pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    readonly property int preferredWidth: 704
    readonly property int preferredHeight: 306
    readonly property bool wide: width >= 540
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent

    property bool live: false
    property var livePreview: ({})
    readonly property var displayedEntry: live && livePreview.id === selectedEntry?.id ? livePreview : selectedEntry
    signal copyRequested(string identifier, bool paste)
    signal clearRequested()
    property bool confirmClear: false
    signal removeRequested(string identifier)
    property var fixtureEntries: [
        { title: qsTr("Imagem"), detail: "480 × 270", glyph: "\ue3f4",
            image: "fixtures/clipboard-image.png" },
        { title: qsTr("Ajustes do Hyprland"), detail: qsTr("Texto"), glyph: "\ue873",
            text: "decoration {\n    rounding = 0\n}", code: true },
        { title: "example.org/myarch", detail: qsTr("Link"), glyph: "\ue250",
            text: "https://example.org/myarch" },
        { title: "MyArchLinux", detail: qsTr("Texto"), glyph: "\ue873",
            text: qsTr("Design da barra reta e dos painéis independentes.") }
    ]
    property var entries: live ? [] : fixtureEntries
    readonly property var filteredEntries: {
        const query = search.text.trim().toLowerCase()
        const matching = entries.filter(entry => [entry.title, entry.detail, entry.text ?? ""].join(" ").toLowerCase().includes(query))
        return live ? matching.slice(0, 50) : matching
    }
    readonly property var selectedEntry: filteredEntries[selectedIndex] ?? null
    property int selectedIndex: 0
    property bool showingDetails: false
    property string feedback

    objectName: "clipboardPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - 16)
    padding: wide ? 12 : 8
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        search.clear()
        selectedIndex = 0
        showingDetails = false
        feedback = ""
        confirmClear = false
    }
    onOpened: search.forceActiveFocus()

    function moveSelection(offset: int) {
        if (filteredEntries.length > 0)
            selectedIndex = Math.max(0, Math.min(filteredEntries.length - 1, selectedIndex + offset))
    }

    function copySelection(paste = false) {
        if (!selectedEntry)
            return
        if (live)
            copyRequested(selectedEntry.id, paste)
        else
            feedback = qsTr("Cópia simulada")
    }

    function removeSelection() {
        if (!selectedEntry)
            return
        if (live) {
            removeRequested(selectedEntry.id)
            return
        }
        entries = entries.filter(entry => entry !== selectedEntry)
        selectedIndex = Math.max(0, Math.min(selectedIndex, filteredEntries.length - 1))
        showingDetails = false
        feedback = qsTr("Item removido")
        search.forceActiveFocus()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.wide ? 8 : 5

        TextField {
            id: search

            objectName: "clipboardSearch"
            Layout.fillWidth: true
            implicitHeight: 34
            leftPadding: 5
            rightPadding: 5
            placeholderText: qsTr("Buscar na área de transferência")
            placeholderTextColor: panel.secondary
            Accessible.name: placeholderText
            font.family: panel.fontFamily
            font.pixelSize: 13
            color: panel.foreground
            onTextChanged: {
                panel.selectedIndex = 0
                panel.showingDetails = false
                panel.feedback = ""
                history.positionViewAtBeginning()
            }
            Keys.onUpPressed: panel.moveSelection(-1)
            Keys.onDownPressed: panel.moveSelection(1)
            Keys.onReturnPressed: event => {
                if (panel.live) {
                    panel.copySelection(!(event.modifiers & Qt.ShiftModifier))
                    event.accepted = true
                } else {
                    panel.copySelection()
                }
            }
            Keys.onEnterPressed: event => {
                if (panel.live) {
                    panel.copySelection(!(event.modifiers & Qt.ShiftModifier))
                    event.accepted = true
                } else {
                    panel.copySelection()
                }
            }
            Keys.onDeletePressed: event => {
                if ((event.modifiers & Qt.ShiftModifier) && panel.live)
                    panel.confirmClear = true
                else
                    panel.removeSelection()
                event.accepted = true
            }

            background: Item {
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: search.activeFocus ? 2 : 1
                    color: search.activeFocus ? panel.accent : DesktopTheme.colors.border
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.maximumWidth: panel.wide && panel.selectedEntry ? 244 : Infinity
                visible: panel.wide || !panel.showingDetails || !panel.selectedEntry

                ListView {
                    id: history

                    objectName: "clipboardHistory"
                    anchors.fill: parent
                    clip: true
                    spacing: 2
                    boundsBehavior: Flickable.StopAtBounds
                    model: panel.filteredEntries
                    currentIndex: panel.selectedEntry ? panel.selectedIndex : -1
                    onCurrentIndexChanged: Qt.callLater(revealCurrentItem)
                    onHeightChanged: Qt.callLater(revealCurrentItem)

                    function revealCurrentItem() {
                        if (currentIndex < 0 || !visible)
                            return
                        forceLayout()
                        positionViewAtIndex(currentIndex, ListView.Contain)
                    }

                    delegate: ClipboardButton {
                        id: row

                        required property int index
                        required property var modelData
                        width: history.width
                        text: modelData.title
                        detail: modelData.image ? modelData.detail : ""
                        glyph: modelData.glyph
                        selected: panel.selectedIndex === index
                        focusPolicy: Qt.NoFocus
                        Accessible.checkable: true
                        Accessible.checked: selected
                        Accessible.description: modelData.detail

                        onClicked: {
                            panel.selectedIndex = row.index
                            panel.feedback = ""
                            search.forceActiveFocus()
                        }
                    }
                }

                Text {
                    objectName: "clipboardEmpty"
                    anchors.centerIn: parent
                    visible: history.count === 0
                    text: panel.entries.length === 0 ? qsTr("Histórico vazio") : qsTr("Nenhum resultado")
                    font.family: panel.fontFamily
                    font.pixelSize: 13
                    color: panel.secondary
                }
            }

            Rectangle {
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                Layout.topMargin: 3
                Layout.bottomMargin: 3
                visible: panel.wide && panel.selectedEntry !== null
                color: DesktopTheme.colors.divider
            }

            Item {
                objectName: "clipboardPreview"
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: panel.selectedEntry !== null && (panel.wide || panel.showingDetails)
                clip: true

                Image {
                    objectName: "clipboardImage"
                    anchors.fill: parent
                    anchors.margins: 4
                    source: panel.displayedEntry?.image ?? ""
                    visible: source.toString() !== ""
                    fillMode: Image.PreserveAspectFit
                    Accessible.name: qsTr("Prévia da imagem")
                }

                ScrollView {
                    id: textPreview

                    anchors.fill: parent
                    anchors.margins: panel.wide ? 10 : 8
                    visible: panel.displayedEntry?.text !== undefined
                    clip: true
                    contentWidth: availableWidth
                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                    Text {
                        objectName: "clipboardPreviewText"
                        width: textPreview.availableWidth
                        text: panel.displayedEntry?.text ?? ""
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        font.family: panel.selectedEntry?.code ? "monospace" : panel.fontFamily
                        font.pixelSize: 14
                        color: panel.foreground
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 5

            Text {
                objectName: "clipboardFeedback"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: panel.feedback
                elide: Text.ElideRight
                color: panel.accent
                font.family: panel.fontFamily
                font.pixelSize: 11
            }

            ClipboardButton {
                objectName: "clipboardTogglePreview"
                visible: !panel.wide && panel.selectedEntry !== null
                text: panel.showingDetails ? qsTr("Voltar") : qsTr("Prévia")
                onClicked: panel.showingDetails = !panel.showingDetails
            }

            ClipboardButton {
                objectName: "clipboardClear"
                visible: panel.live
                text: panel.confirmClear ? qsTr("Confirmar limpeza") : qsTr("Limpar")
                onClicked: {
                    if (panel.confirmClear) {
                        panel.confirmClear = false
                        panel.clearRequested()
                    } else {
                        panel.confirmClear = true
                    }
                }
            }

            ClipboardButton {
                objectName: "clipboardRemove"
                text: qsTr("Remover")
                enabled: panel.selectedEntry !== null
                onClicked: panel.removeSelection()
            }

            ClipboardButton {
                objectName: "clipboardCopy"
                text: qsTr("Copiar")
                textColor: enabled ? panel.accent : panel.secondary
                enabled: panel.selectedEntry !== null
                onClicked: panel.copySelection()
            }
        }
    }

    component ClipboardButton: RadioRow {
        fontFamily: panel.fontFamily
        iconFamily: panel.iconFamily
        fill: "transparent"
    }
}
