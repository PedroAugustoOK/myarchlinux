pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string heading
    required property string fontFamily
    required property string iconFamily
    required property var catalog
    property bool showsRecipe: false

    readonly property bool compact: width < 548
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property color separator: DesktopTheme.colors.divider
    readonly property var results: {
        const query = search.text.trim().toLowerCase()
        return catalog.filter(entry => [entry.name, entry.applicationId, entry.summary].join(" ").toLowerCase().includes(query))
    }
    readonly property var selection: results[resultsList.currentIndex] ?? null
    readonly property var sections: {
        if (!selection)
            return []
        const groups = [
            { title: qsTr("Geral"), fields: [
                [qsTr("Repositório"), selection.repository], [qsTr("Site"), selection.sourceUrl],
                [qsTr("Licença"), selection.license], [qsTr("Arquitetura"), selection.architecture],
                [qsTr("Fornece"), selection.provides], [qsTr("Conflita"), selection.conflicts],
                [qsTr("Grupos"), selection.groups], [qsTr("Substitui"), selection.replaces],
                [qsTr("ID do aplicativo"), selection.applicationId], [qsTr("Ramo"), selection.branch],
                [qsTr("Runtime"), selection.runtime]] },
            { title: qsTr("Dependências"), fields: [
                [qsTr("Requer"), selection.requires], [qsTr("Opcionais"), selection.optional],
                [qsTr("Compilação"), selection.build], [qsTr("Verificação"), selection.check]] },
            { title: qsTr("Comunidade"), fields: [
                [qsTr("Mantenedor"), selection.maintainer], [qsTr("Votos"), selection.votes],
                [qsTr("Enviado"), selection.submitted], [qsTr("Atualizado"), selection.modified],
                [qsTr("URL do AUR"), selection.packageUrl], [qsTr("Palavras-chave"), selection.keywords],
                [qsTr("Pacote base"), selection.base]] }
        ]
        return groups.map(group => ({ title: group.title, fields: group.fields.filter(field => field[1]) }))
            .filter(group => group.fields.length)
    }
    property var marked: []
    property bool showingDetails: false
    property bool recipeVisible: false
    property string feedback: ""

    width: Math.min(800, parent.width - 16)
    height: Math.min(650, parent.height - 16)
    padding: compact ? 8 : 12
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        search.clear()
        marked = []
        showingDetails = false
        recipeVisible = false
        feedback = ""
        resetResults()
    }
    onOpened: search.forceActiveFocus()
    onResultsChanged: resetResults()
    onSelectionChanged: Qt.callLater(details.resetScroll)

    function resetResults() {
        resultsList.currentIndex = results.length ? 0 : -1
        resultsList.positionViewAtBeginning()
        if (!results.length)
            showingDetails = false
    }

    function moveSelection(offset: int) {
        if (results.length)
            resultsList.currentIndex = Math.max(0, Math.min(results.length - 1, resultsList.currentIndex + offset))
    }

    function toggleMark() {
        if (!selection)
            return
        const name = selection.name
        marked = marked.includes(name) ? marked.filter(entry => entry !== name) : [...marked, name]
        feedback = ""
    }

    function toggleDetails() {
        if (!selection)
            return
        showingDetails = !showingDetails
        if (showingDetails)
            details.resetScroll()
    }

    function toggleRecipe() {
        recipeVisible = !recipeVisible
        if (recipeVisible)
            showingDetails = true
        details.resetScroll()
    }

    function simulateInstall() {
        if (!marked.length)
            return
        feedback = marked.length === 1 ? qsTr("Simulação concluída · 1 pacote")
            : qsTr("Simulação concluída · %1 pacotes").arg(marked.length)
        marked = []
        search.forceActiveFocus()
    }

    Shortcut {
        sequence: "Ctrl+Space"
        enabled: panel.opened && panel.selection !== null
        onActivated: panel.toggleMark()
    }

    Shortcut {
        sequence: "Ctrl+D"
        enabled: panel.opened && panel.compact && panel.selection !== null
        onActivated: panel.toggleDetails()
    }

    Shortcut {
        sequence: "Alt+B"
        enabled: panel.opened && panel.showsRecipe && panel.selection !== null
        onActivated: panel.toggleRecipe()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.compact ? 5 : 8

        RowLayout {
            Layout.fillWidth: true
            spacing: panel.compact ? 6 : 12

            PanelSearch {
                id: search

                objectName: "packageSearch"
                Layout.fillWidth: true
                implicitHeight: panel.compact ? 26 : 33
                textFamily: panel.fontFamily
                iconFamily: panel.iconFamily
                placeholderText: qsTr("Buscar pacote")
                Keys.onUpPressed: panel.moveSelection(-1)
                Keys.onDownPressed: panel.moveSelection(1)
                Keys.onTabPressed: panel.toggleMark()
                onAccepted: panel.simulateInstall()
                Keys.onPressed: event => {
                    if (!details.visible)
                        return
                    if ((event.modifiers & Qt.AltModifier) && (event.key === Qt.Key_J || event.key === Qt.Key_K)) {
                        details.scrollBy(event.key === Qt.Key_J ? 36 : -36)
                        event.accepted = true
                    }
                    if (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown) {
                        details.scrollBy(event.key === Qt.Key_PageUp ? -details.height : details.height)
                        event.accepted = true
                    }
                }
            }

            PackageLabel {
                objectName: "packageHeading"
                text: panel.heading
                color: panel.accent
            }

            PackageLabel {
                objectName: "packageCount"
                text: qsTr("%1 marcados").arg(panel.marked.length)
            }
        }

        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: panel.separator }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: panel.compact ? 0 : 5

            Rectangle {
                Layout.fillWidth: panel.compact
                Layout.fillHeight: true
                Layout.preferredWidth: panel.compact ? 0 : Math.round(panel.availableWidth * 0.32)
                color: "transparent"
                border.width: 0
                visible: !panel.compact || !panel.showingDetails

                ListView {
                    id: resultsList

                    objectName: "packageResults"
                    anchors.fill: parent
                    anchors.margins: 5
                    clip: true
                    spacing: 2
                    model: panel.results
                    boundsBehavior: Flickable.StopAtBounds
                    highlightMoveDuration: 0
                    onCurrentIndexChanged: Qt.callLater(revealSelection)
                    onHeightChanged: Qt.callLater(revealSelection)
                    ScrollBar.vertical: ScrollBar {}

                    function revealSelection() {
                        if (visible && currentIndex >= 0) {
                            forceLayout()
                            positionViewAtIndex(currentIndex, ListView.Contain)
                        }
                    }

                    delegate: ItemDelegate {
                        id: row

                        required property int index
                        required property var modelData
                        readonly property bool marked: panel.marked.includes(modelData.name)
                        readonly property bool selected: resultsList.currentIndex === index

                        width: resultsList.width
                        height: panel.compact ? 25 : 34
                        padding: 0
                        leftPadding: 5
                        rightPadding: 5
                        focusPolicy: Qt.NoFocus
                        Accessible.name: modelData.name
                        Accessible.checkable: true
                        Accessible.checked: marked
                        onClicked: {
                            if (selected)
                                panel.toggleMark()
                            else
                                resultsList.currentIndex = index
                            search.forceActiveFocus()
                        }

                        background: Rectangle {
                            color: row.selected ? DesktopTheme.colors.selected : row.hovered ? DesktopTheme.colors.tile : "transparent"
                        }

                        contentItem: RowLayout {
                            spacing: 6
                            Rectangle {
                                Layout.preferredWidth: 15
                                Layout.preferredHeight: 15
                                color: "transparent"
                                border.width: 1
                                border.color: row.marked ? panel.accent : panel.secondary
                                Text {
                                    anchors.centerIn: parent
                                    visible: row.marked
                                    text: "✓"
                                    color: panel.accent
                                    font.pixelSize: 12
                                }
                            }
                            PackageLabel {
                                Layout.fillWidth: true
                                text: row.modelData.name
                                color: row.selected ? panel.accent : panel.foreground
                                elide: Text.ElideRight
                            }
                        }
                    }
                }

                PackageLabel {
                    objectName: "packageEmpty"
                    anchors.centerIn: parent
                    visible: resultsList.count === 0
                    text: qsTr("Nenhum pacote encontrado")
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: !panel.compact || panel.showingDetails
                color: "transparent"
                border.width: 0

                PanelScroll {
                    id: details

                    objectName: "packageDetails"
                    anchors.fill: parent
                    anchors.margins: panel.compact ? 6 : 9
                    revealFocus: false

                    body: ColumnLayout {
                        spacing: panel.compact ? 4 : 6

                        RowLayout {
                            Layout.fillWidth: true
                            visible: panel.selection !== null && !panel.recipeVisible
                            PackageLabel {
                                text: panel.selection?.name ?? ""
                                color: panel.foreground
                                font.pixelSize: panel.compact ? 14 : 18
                                font.weight: Font.Medium
                            }
                            PackageLabel { Layout.fillWidth: true; text: panel.selection?.version ?? ""; elide: Text.ElideRight }
                        }

                        PackageLabel {
                            Layout.fillWidth: true
                            visible: panel.selection !== null && !panel.recipeVisible
                            text: panel.selection?.summary ?? ""
                            wrapMode: Text.WordWrap
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: warning.implicitHeight + 10
                            visible: Boolean(panel.selection?.alternative)
                            color: "transparent"

                            PackageLabel {
                                id: warning

                                objectName: "packageWarning"
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 5
                                text: panel.selection?.alternative
                                    ? qsTr("⚠ Existe versão oficial: %1. Este pacote conflita com ela.").arg(panel.selection.alternative)
                                    : ""
                                color: DesktopTheme.colors.warning
                                wrapMode: Text.WordWrap
                            }
                        }

                        PackageLabel {
                            objectName: "packageRecipe"
                            Layout.fillWidth: true
                            visible: panel.recipeVisible && panel.selection !== null
                            text: panel.selection ? qsTr("# Exemplo de metadados do PKGBUILD") + "\n\n"
                                + "pkgname=" + panel.selection.name + "\n"
                                + "pkgver=" + panel.selection.version + "\n"
                                + "license=('" + panel.selection.license + "')" : ""
                            wrapMode: Text.WrapAnywhere
                            color: panel.foreground
                        }

                        Repeater {
                            model: panel.recipeVisible ? [] : panel.sections

                            delegate: ColumnLayout {
                                id: group
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: 6
                                Rectangle { Layout.fillWidth: true; Layout.topMargin: 6; implicitHeight: 1; color: panel.separator }
                                PackageLabel { text: group.modelData.title; font.pixelSize: panel.compact ? 10 : 13 }
                                Repeater {
                                    model: group.modelData.fields
                                    delegate: RowLayout {
                                        id: field
                                        required property var modelData
                                        Layout.fillWidth: true
                                        spacing: 8
                                        PackageLabel {
                                            Layout.preferredWidth: panel.compact ? 95 : 120
                                            text: field.modelData[0]
                                            elide: Text.ElideRight
                                        }
                                        PackageLabel {
                                            Layout.fillWidth: true
                                            text: field.modelData[1]
                                            color: panel.foreground
                                            font.family: "monospace"
                                            wrapMode: Text.Wrap
                                        }
                                    }
                                }
                            }
                        }

                        PackageLabel {
                            Layout.fillWidth: true
                            visible: panel.selection === null
                            text: qsTr("Selecione um pacote para ver os detalhes")
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }

        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: panel.separator }

        RowLayout {
            Layout.fillWidth: true
            spacing: panel.compact ? 4 : 8

            PackageLabel {
                objectName: "packageFeedback"
                Layout.fillWidth: true
                text: panel.feedback || (panel.compact ? qsTr("Tab marcar")
                    : panel.showsRecipe ? qsTr("Tab marcar · Alt+J/K rolar · Alt+B PKGBUILD · Esc sair")
                    : qsTr("Tab marcar · Alt+J/K rolar · Esc sair"))
                elide: Text.ElideRight
            }

            RadioRow {
                objectName: "packageDetailsButton"
                visible: panel.compact
                enabled: panel.selection !== null
                implicitHeight: 24
                fontFamily: panel.fontFamily
                text: panel.showingDetails ? qsTr("Lista") : qsTr("Detalhes")
                onClicked: panel.toggleDetails()
            }

            RadioRow {
                objectName: "packageInstall"
                enabled: panel.marked.length > 0
                implicitHeight: panel.compact ? 24 : 27
                fontFamily: panel.fontFamily
                    text: qsTr("Simular instalação %1").arg(panel.marked.length)
                textColor: enabled ? panel.accent : DesktopTheme.colors.muted
                onClicked: panel.simulateInstall()
            }
        }
    }

    component PackageLabel: Text {
        color: panel.secondary
        font.family: panel.fontFamily
        font.pixelSize: panel.compact ? 10 : 14
    }
}
