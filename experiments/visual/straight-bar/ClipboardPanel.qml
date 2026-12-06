pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    readonly property int preferredWidth: 704
    readonly property int preferredHeight: 306
    readonly property bool wide: width >= 540
    readonly property color foreground: "#e9e1f1"
    readonly property color secondary: "#b2a8bf"
    readonly property color accent: "#cbb8f4"

    property var entries: [
        { title: qsTr("Imagem"), detail: "480 × 270", glyph: "\ue3f4",
            image: "fixtures/clipboard-image.png" },
        { title: qsTr("Ajustes do Hyprland"), detail: qsTr("Texto"), glyph: "\ue873",
            text: "decoration {\n    rounding = 0\n}", code: true },
        { title: "example.org/myarch", detail: qsTr("Link"), glyph: "\ue250",
            text: "https://example.org/myarch" },
        { title: "MyArchLinux", detail: qsTr("Texto"), glyph: "\ue873",
            text: qsTr("Design da barra reta e dos painéis independentes.") }
    ]
    readonly property var filteredEntries: {
        const query = search.text.trim().toLowerCase()
        return entries.filter(entry => [entry.title, entry.detail, entry.text ?? ""].join(" ").toLowerCase().includes(query))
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
    }
    onOpened: search.forceActiveFocus()

    function moveSelection(offset: int) {
        if (filteredEntries.length > 0)
            selectedIndex = Math.max(0, Math.min(filteredEntries.length - 1, selectedIndex + offset))
    }

    function copySelection() {
        if (selectedEntry)
            feedback = qsTr("Cópia simulada")
    }

    function removeSelection() {
        if (!selectedEntry)
            return
        entries = entries.filter(entry => entry !== selectedEntry)
        selectedIndex = Math.max(0, Math.min(selectedIndex, filteredEntries.length - 1))
        showingDetails = false
        feedback = qsTr("Item removido")
        search.forceActiveFocus()
    }

    background: Rectangle {
        color: "#1d1b25"
        border.color: "#51485f"
    }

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
            onAccepted: panel.copySelection()

            background: Item {
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: search.activeFocus ? 2 : 1
                    color: search.activeFocus ? panel.accent : "#51485f"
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

                        background: Rectangle {
                            color: row.selected ? "#393047" : row.hovered ? "#292633" : "transparent"

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: 2
                                visible: row.selected
                                color: panel.accent
                            }
                        }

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
                color: "#373140"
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
                    source: panel.selectedEntry?.image ?? ""
                    visible: source.toString() !== ""
                    fillMode: Image.PreserveAspectFit
                    Accessible.name: qsTr("Imagem de exemplo")
                }

                ScrollView {
                    id: textPreview

                    anchors.fill: parent
                    anchors.margins: panel.wide ? 10 : 8
                    visible: panel.selectedEntry?.text !== undefined
                    clip: true
                    contentWidth: availableWidth
                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                    Text {
                        objectName: "clipboardPreviewText"
                        width: textPreview.availableWidth
                        text: panel.selectedEntry?.text ?? ""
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
        cornerRadius: 0
        fill: "transparent"
        focusBorderWidth: 2
    }
}
