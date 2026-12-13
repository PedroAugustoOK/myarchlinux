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
    property bool live: false
    property bool remoteSearch: false
    property bool catalogBusy: false
    property string catalogError: ""
    property bool detailsBusy: false
    property string detailsError: ""
    property var metadata: null
    property string recipeText: ""
    property string recipeError: ""
    property bool recipeBusy: false
    property bool transactionBusy: false
    property var review: null
    readonly property string query: search.text.trim()
    readonly property var selectedDetails: metadata ?? selection
    signal reviewRequested()
    signal launchRequested()

    readonly property bool compact: width < 548
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property color separator: DesktopTheme.colors.divider
    readonly property var results: {
        if (remoteSearch)
            return catalog.slice(0, 250)
        const value = query.toLowerCase()
        if (!value)
            return live ? catalog.slice(0, 250) : catalog
        const matches = catalog.filter(entry => [entry.name, entry.applicationId, entry.summary]
            .join(" ").toLowerCase().includes(value))
        if (!live)
            return matches
        return matches.filter(entry => entry.name.startsWith(value))
            .concat(matches.filter(entry => !entry.name.startsWith(value))).slice(0, 250)
    }
    readonly property var selection: results[resultsList.currentIndex] ?? null
    readonly property var sections: {
        const selection = panel.selectedDetails
        if (!selection)
            return []
        const groups = [
            { title: qsTr("Geral"), fields: [
                [qsTr("Repositório"), selection.repository], [qsTr("Site"), selection.sourceUrl],
                [qsTr("Licença"), selection.license], [qsTr("Arquitetura"), selection.architecture],
                [qsTr("Instalado"), selection.installed], [qsTr("Download"), selection.download],
                [qsTr("Tamanho instalado"), selection.size],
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
                [qsTr("Marcado como desatualizado"), selection.outdated],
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

    readonly property int preferredWidth: live ? 900 : 800
    readonly property int preferredHeight: live ? 740 : 650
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
        review = null
        feedback = ""
        resetResults()
    }
    onOpened: search.forceActiveFocus()
    onResultsChanged: resetResults()
    onSelectionChanged: {
        if (live)
            recipeVisible = false
        Qt.callLater(details.resetScroll)
    }
    onReviewChanged: Qt.callLater(details.resetScroll)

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
        if (!selection || transactionBusy)
            return
        const name = entryKey(selection)
        if (live && marked.length >= 64 && !marked.includes(name)) {
            feedback = qsTr("Limite de 64 pacotes por instalação.")
            return
        }
        marked = marked.includes(name) ? marked.filter(entry => entry !== name) : [...marked, name]
        review = null
        feedback = ""
    }

    function entryKey(entry): string {
        return live ? entry.repository + "/" + entry.name : entry.name
    }

    function accentText(): color {
        const linear = value => value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4)
        const luminance = 0.2126 * linear(accent.r) + 0.7152 * linear(accent.g) + 0.0722 * linear(accent.b)
        return luminance >= 0.179 ? "#000000" : "#ffffff"
    }

    function installAction() {
        if (!marked.length || transactionBusy)
            return
        if (!live) {
            simulateInstall()
        } else if (review) {
            if (review.canLaunch)
                launchRequested()
        } else {
            recipeVisible = false
            showingDetails = true
            feedback = ""
            reviewRequested()
        }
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
        sequences: ["Tab", "Ctrl+Space"]
        enabled: panel.opened && panel.selection !== null
        onActivated: {
            panel.toggleMark()
            search.forceActiveFocus()
        }
    }

    Shortcut {
        sequence: "Ctrl+D"
        enabled: panel.opened && panel.compact && panel.selection !== null
        onActivated: panel.toggleDetails()
    }

    Shortcut {
        sequence: "Alt+B"
        enabled: panel.opened && panel.showsRecipe && panel.selection !== null && !panel.review
        onActivated: panel.toggleRecipe()
    }

    Shortcut {
        sequence: "Escape"
        enabled: panel.opened && panel.review !== null
        onActivated: {
            panel.review = null
            search.forceActiveFocus()
        }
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
                Keys.onReturnPressed: event => {
                    if (!event.isAutoRepeat)
                        panel.installAction()
                }
                Keys.onEnterPressed: event => {
                    if (!event.isAutoRepeat)
                        panel.installAction()
                }
                onTextEdited: if (panel.live) panel.review = null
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
                text: panel.marked.length === 1 ? qsTr("1 marcado") : qsTr("%1 marcados").arg(panel.marked.length)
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
                        readonly property bool marked: panel.marked.includes(panel.entryKey(modelData))
                        readonly property bool selected: resultsList.currentIndex === index

                        width: resultsList.width
                        height: panel.compact ? 25 : 34
                        padding: 0
                        leftPadding: 5
                        rightPadding: 5
                        focusPolicy: Qt.NoFocus
                        Accessible.name: modelData.name
                            + (panel.live ? ", " + modelData.repository : "")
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
                            radius: Math.min(8, DesktopTheme.windowRadius)
                        }

                        contentItem: RowLayout {
                            spacing: 6
                            Rectangle {
                                Layout.preferredWidth: 15
                                Layout.preferredHeight: 15
                                color: "transparent"
                                border.width: 1
                                border.color: row.marked ? panel.accent : panel.secondary
                                radius: Math.min(3, DesktopTheme.windowRadius)
                                Text {
                                    anchors.centerIn: parent
                                    visible: row.marked
                                    text: "✓"
                                    color: panel.accent
                                    font.pixelSize: 12
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: panel.live
                                    onClicked: {
                                        resultsList.currentIndex = row.index
                                        panel.toggleMark()
                                        search.forceActiveFocus()
                                    }
                                }
                            }
                            PackageLabel {
                                Layout.fillWidth: true
                                text: row.modelData.name
                                color: row.selected ? panel.accent : panel.foreground
                                elide: Text.ElideRight
                            }
                            PackageLabel {
                                visible: panel.live && !panel.remoteSearch && resultsList.width >= 185
                                text: row.modelData.repository
                                font.pixelSize: 11
                            }
                        }
                    }
                }

                PackageLabel {
                    objectName: "packageEmpty"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 8
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    visible: resultsList.count === 0
                    text: panel.catalogError || (panel.catalogBusy ? qsTr("Consultando pacotes…")
                        : panel.remoteSearch && panel.query.length < 2 ? qsTr("Digite ao menos dois caracteres")
                        : qsTr("Nenhum pacote encontrado"))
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
                            visible: panel.selection !== null && !panel.recipeVisible && !panel.review
                            PackageLabel {
                                text: panel.selection?.name ?? ""
                                color: panel.foreground
                                font.pixelSize: panel.compact ? 14 : 18
                                font.weight: Font.Medium
                            }
                            PackageLabel { Layout.fillWidth: true; text: panel.selectedDetails?.version ?? ""; elide: Text.ElideRight }
                        }

                        PackageLabel {
                            Layout.fillWidth: true
                            visible: panel.selection !== null && !panel.recipeVisible && !panel.review
                            text: panel.selectedDetails?.summary ?? ""
                            wrapMode: Text.WordWrap
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: warning.implicitHeight + 10
                            visible: !panel.review && !panel.recipeVisible && Boolean(warning.text)
                            color: "transparent"

                            PackageLabel {
                                id: warning

                                objectName: "packageWarning"
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 5
                                text: panel.live ? (panel.metadata?.matchingConflicts?.length
                                    ? qsTr("⚠ Conflita com requisito instalado: %1").arg(panel.metadata.matchingConflicts.join(", ")) : "")
                                    : panel.selection?.alternative
                                    ? qsTr("⚠ Existe versão oficial: %1. Este pacote conflita com ela.").arg(panel.selection.alternative)
                                    : ""
                                color: DesktopTheme.colors.warning
                                wrapMode: Text.WordWrap
                            }
                        }

                        PackageLabel {
                            objectName: "packageRecipe"
                            Layout.fillWidth: true
                            visible: panel.recipeVisible && panel.selection !== null && !panel.review
                            text: panel.live ? panel.recipeError || (panel.recipeBusy ? qsTr("Carregando PKGBUILD…")
                                : panel.recipeText) : panel.selection ? qsTr("# Exemplo de metadados do PKGBUILD") + "\n\n"
                                + "pkgname=" + panel.selection.name + "\n"
                                + "pkgver=" + panel.selection.version + "\n"
                                + "license=('" + panel.selection.license + "')" : ""
                            wrapMode: Text.WrapAnywhere
                            color: panel.foreground
                            font.family: "monospace"
                        }

                        PackageLabel {
                            Layout.fillWidth: true
                            visible: !panel.review && !panel.recipeVisible && Boolean(text)
                            text: panel.detailsError || (panel.detailsBusy ? qsTr("Consultando detalhes…") : "")
                            wrapMode: Text.Wrap
                        }

                        Repeater {
                            model: panel.recipeVisible || panel.review ? [] : panel.sections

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
                            visible: panel.selection === null && !panel.review
                            text: qsTr("Selecione um pacote para ver os detalhes")
                            wrapMode: Text.WordWrap
                        }

                        PackageLabel {
                            Layout.fillWidth: true
                            visible: panel.review !== null
                            color: panel.foreground
                            font.weight: Font.Medium
                            font.pixelSize: panel.compact ? 14 : 18
                            text: panel.remoteSearch ? qsTr("Pacotes selecionados no AUR") : qsTr("Prévia do pacman")
                        }

                        PackageLabel {
                            Layout.fillWidth: true
                            visible: panel.review !== null
                            text: !panel.review?.rows.length ? qsTr("Nenhuma instalação necessária.")
                                : panel.remoteSearch
                                ? qsTr("O yay mostrará os arquivos de build, as dependências e as confirmações no terminal.")
                                : qsTr("O pacman mostrará os provedores, conflitos e demais confirmações no terminal.")
                            wrapMode: Text.Wrap
                        }

                        Repeater {
                            model: panel.review?.rows ?? []
                            delegate: PackageLabel {
                                required property var modelData
                                Layout.fillWidth: true
                                text: modelData.repository + "/" + modelData.name + "  " + modelData.version
                                color: panel.foreground
                                font.family: "monospace"
                                wrapMode: Text.WrapAnywhere
                            }
                        }

                        PackageLabel {
                            Layout.fillWidth: true
                            visible: panel.review !== null && Boolean(text)
                            color: DesktopTheme.colors.warning
                            text: panel.review?.notes || (panel.review?.rows.length && !panel.review.canLaunch
                                ? qsTr("Terminal ou ferramenta de instalação indisponível.") : "")
                            wrapMode: Text.Wrap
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
                text: panel.feedback || (panel.transactionBusy ? qsTr("Consultando plano…")
                    : panel.review ? qsTr("Esc voltar") : panel.compact ? qsTr("Tab marcar")
                    : panel.showsRecipe ? qsTr("Tab marcar · Alt+J/K rolar · Alt+B PKGBUILD · Esc sair")
                    : qsTr("Tab marcar · Alt+J/K rolar · Esc sair"))
                elide: Text.ElideRight
            }

            RadioRow {
                objectName: "packageDetailsButton"
                visible: panel.compact && !panel.review
                enabled: panel.selection !== null
                implicitHeight: 24
                fontFamily: panel.fontFamily
                text: panel.showingDetails ? qsTr("Lista") : qsTr("Detalhes")
                onClicked: panel.toggleDetails()
            }

            Button {
                id: installButton
                objectName: "packageInstall"
                enabled: panel.marked.length > 0 && !panel.transactionBusy && (!panel.review || panel.review.canLaunch)
                implicitHeight: panel.compact ? 26 : 32
                implicitWidth: Math.max(90, contentItem.implicitWidth + 24)
                font.family: panel.fontFamily
                font.pixelSize: panel.compact ? 11 : 14
                text: !panel.live ? qsTr("Simular instalação %1").arg(panel.marked.length)
                    : panel.review ? qsTr("Abrir no terminal") : qsTr("Instalar %1").arg(panel.marked.length)
                onClicked: panel.installAction()

                background: Rectangle {
                    radius: Math.min(6, DesktopTheme.windowRadius)
                    color: installButton.enabled ? panel.accent : DesktopTheme.colors.tile
                    opacity: installButton.down ? 0.85 : 1
                    border.width: installButton.activeFocus ? 1 : 0
                    border.color: panel.foreground
                }

                contentItem: Text {
                    text: installButton.text
                    font: installButton.font
                    color: installButton.enabled ? panel.accentText() : panel.secondary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    component PackageLabel: Text {
        textFormat: Text.PlainText
        color: panel.secondary
        font.family: panel.fontFamily
        font.pixelSize: panel.compact ? 10 : 14
    }
}
