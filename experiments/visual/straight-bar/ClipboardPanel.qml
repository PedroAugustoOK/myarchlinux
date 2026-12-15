pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    readonly property int preferredWidth: 768
    readonly property int preferredHeight: 500
    readonly property bool wide: width >= 540
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent

    property bool live: false
    property var livePreview: ({})
    readonly property var displayedEntry: live && selectedEntry && livePreview.id === selectedEntry.id ? livePreview : selectedEntry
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
        const query = searchable(search.text.trim())
        const matching = entries.filter(entry => !query || searchable([entry.title, entry.detail, entry.text ?? ""]
            .join(" ")).includes(query))
        return live ? matching.slice(0, 50) : matching
    }
    readonly property var selectedEntry: filteredEntries[selectedIndex] ?? null
    property int selectedIndex: 0
    property bool showingDetails: false
    property string feedback

    objectName: "clipboardPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - 16)
    padding: wide ? ShellStyle.panelInset : ShellStyle.compactInset
    focus: true
    closePolicy: confirmClear ? Popup.NoAutoClose : Popup.CloseOnEscape

    onAboutToShow: {
        search.clear()
        selectedIndex = 0
        showingDetails = false
        feedback = ""
        confirmClear = false
    }
    onOpened: search.forceActiveFocus()

    function searchable(text: string): string {
        return text.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()
    }

    function replaceEntries(snapshot: var): void {
        const currentId = selectedEntry?.id
        const previousIndex = selectedIndex
        entries = snapshot
        const replacement = currentId ? filteredEntries.findIndex(entry => entry.id === currentId) : -1
        selectedIndex = replacement >= 0 ? replacement : Math.max(0, Math.min(previousIndex, filteredEntries.length - 1))
        if (replacement < 0)
            showingDetails = false
    }

    function requestClearConfirmation(): void {
        if (entries.length === 0)
            return
        confirmClear = true
        keepButton.forceActiveFocus()
    }

    function finishClear(confirmed: bool): void {
        if (!confirmClear)
            return
        confirmClear = false
        if (confirmed && entries.length > 0) {
            if (live)
                clearRequested()
            else
                replaceEntries([])
        }
        search.forceActiveFocus()
    }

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
        spacing: panel.wide ? ShellStyle.inlineGap : ShellStyle.rowGap + 2

        Keys.onEscapePressed: event => {
            event.accepted = panel.confirmClear
            if (event.accepted)
                panel.finishClear(false)
        }

        PanelSearch {
            id: search

            objectName: "clipboardSearch"
            Layout.fillWidth: true
            implicitHeight: panel.wide ? ShellStyle.searchHeight : ShellStyle.compactSearchHeight
            filled: true
            framed: true
            enabled: !panel.confirmClear
            placeholderText: qsTr("Buscar no histórico")
            Accessible.name: qsTr("Buscar na área de transferência")
            textFamily: panel.fontFamily
            iconFamily: panel.iconFamily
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
                if (event.modifiers & Qt.ShiftModifier)
                    panel.requestClearConfirmation()
                else
                    panel.removeSelection()
                event.accepted = true
            }

        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
            enabled: !panel.confirmClear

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
                        text: modelData.title || (modelData.image ? qsTr("Imagem") : qsTr("Texto"))
                        detail: modelData.image ? modelData.detail ?? "" : ""
                        glyph: modelData.glyph || (modelData.image ? "\ue3f4" : "\ue873")
                        implicitHeight: panel.wide ? ShellStyle.resultRowHeight : ShellStyle.compactResultRowHeight
                        selected: panel.selectedIndex === index
                        emphasizeSelection: true
                        focusPolicy: Qt.NoFocus
                        Accessible.checkable: true
                        Accessible.checked: selected
                        Accessible.description: modelData.detail ?? ""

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
            visible: !panel.confirmClear
            spacing: ShellStyle.rowGap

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

            ClipboardAction {
                objectName: "clipboardTogglePreview"
                visible: !panel.wide && panel.selectedEntry !== null
                text: panel.showingDetails ? qsTr("Voltar") : qsTr("Prévia")
                onClicked: panel.showingDetails = !panel.showingDetails
            }

            ClipboardAction {
                objectName: "clipboardClear"
                enabled: panel.entries.length > 0
                text: qsTr("Limpar")
                onClicked: panel.requestClearConfirmation()
            }

            ClipboardAction {
                objectName: "clipboardRemove"
                text: qsTr("Remover")
                enabled: panel.selectedEntry !== null
                onClicked: panel.removeSelection()
            }

            ClipboardAction {
                objectName: "clipboardCopy"
                text: qsTr("Copiar")
                textColor: enabled ? panel.accent : panel.secondary
                enabled: panel.selectedEntry !== null
                onClicked: panel.copySelection()
            }
        }

        ColumnLayout {
            visible: panel.confirmClear
            Layout.fillWidth: true
            spacing: ShellStyle.rowGap

            Text {
                Layout.fillWidth: true
                text: qsTr("Limpar todo o histórico?")
                color: panel.foreground
                font.family: panel.fontFamily
                font.pixelSize: ShellStyle.captionSize
                wrapMode: Text.Wrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: ShellStyle.inlineGap
                ClipboardAction {
                    id: keepButton
                    objectName: "clipboardKeepHistory"
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    textAlignment: Text.AlignHCenter
                    text: qsTr("Manter")
                    Keys.onRightPressed: clearButton.forceActiveFocus()
                    onClicked: panel.finishClear(false)
                }
                ClipboardAction {
                    id: clearButton
                    objectName: "clipboardConfirmClear"
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    textAlignment: Text.AlignHCenter
                    text: qsTr("Limpar")
                    textColor: DesktopTheme.colors.error
                    Keys.onLeftPressed: keepButton.forceActiveFocus()
                    onClicked: panel.finishClear(true)
                }
            }
        }
    }

    component ClipboardButton: RadioRow {
        fontFamily: panel.fontFamily
        iconFamily: panel.iconFamily
        fill: "transparent"
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
    }

    component ClipboardAction: ClipboardButton {
        Layout.minimumWidth: 0
        textPixelSize: panel.wide ? ShellStyle.textSize : ShellStyle.captionSize
    }
}
