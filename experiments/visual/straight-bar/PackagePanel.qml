pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

Popup {
    id: panel

    required property string heading
    required property string fontFamily
    required property string iconFamily
    required property var catalog
    property bool showsRecipe: false
    property bool live: false
    property bool remoteSearch: false
    property bool flatpakSource: false
    property bool removing: false
    property bool needsCatalogSource: false
    property bool catalogBusy: false
    property string catalogError: ""
    property string catalogNotice: ""
    property bool detailsBusy: false
    property string detailsError: ""
    property var metadata: null
    property string recipeText: ""
    property string recipeError: ""
    property bool recipeBusy: false
    property bool transactionBusy: false
    property var review: null
    readonly property string query: search.text.trim()
    readonly property var selectedDetails: (flatpakSource || removing) && metadata ? Object.assign({}, selection, metadata)
        : metadata ?? selection
    signal reviewRequested()
    signal launchRequested()
    signal retryRequested()
    signal catalogSourceRequested()

    readonly property bool compact: width < 548
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property color actionColor: removing && review ? DesktopTheme.colors.error : accent
    readonly property color separator: DesktopTheme.colors.divider
    readonly property int detailPadding: compact ? 9 : 16
    readonly property var reviewRows: review?.rows ?? []
    readonly property string reviewWarning: review?.conflicts?.length
        ? qsTr("Conflitos com pacotes instalados: %1. Revise a seleção para continuar.").arg(review.conflicts.join(", "))
        : review?.notes || (review && !review.toolsReady ? qsTr("Ferramenta de pacotes indisponível.") : "")
    readonly property int resultRowHeight: compact ? 27 : 36
    readonly property bool showDetailPane: review !== null
        || ((!compact || showingDetails) && (!live || selection !== null))
    readonly property var results: {
        if (remoteSearch)
            return catalog.slice(0, 250)
        const value = query.toLowerCase()
        if (!value)
            return live ? catalog.slice(0, 250) : catalog
        const exact = []
        const prefix = []
        const matches = []
        for (const entry of catalog) {
            const name = entry.name.toLowerCase()
            const applicationId = (entry.applicationId ?? "").toLowerCase()
            if (live && (name === value || applicationId === value))
                exact.push(entry)
            else if (live && name.startsWith(value) && prefix.length < 250)
                prefix.push(entry)
            else if ((!live || matches.length < 250) && (name.includes(value)
                    || applicationId.includes(value)
                    || (entry.summary ?? "").toLowerCase().includes(value)))
                matches.push(entry)
        }
        return live ? exact.concat(prefix, matches).slice(0, 250) : matches
    }
    readonly property var selection: results[resultsList.currentIndex] ?? null
    readonly property var sections: {
        const selection = panel.selectedDetails
        if (!selection)
            return []
        const groups = [
            { title: qsTr("Geral"), fields: [
                [qsTr("Site"), selection.sourceUrl, "link"],
                [qsTr("Licença"), selection.license], [qsTr("Arquitetura"), selection.architecture],
                [qsTr("Download"), selection.download],
                [qsTr("Tamanho instalado"), selection.size],
                [qsTr("Fornece"), selection.provides, "tokens"], [qsTr("Conflita"), selection.conflicts, "tokens"],
                [qsTr("Grupos"), selection.groups], [qsTr("Substitui"), selection.replaces, "tokens"],
                [qsTr("ID do aplicativo"), selection.applicationId], [qsTr("Ramo"), selection.branch],
                [qsTr("Fonte"), selection.origin], [qsTr("Runtime"), selection.runtime]] },
            { title: qsTr("Permissões declaradas"), fields: [
                [qsTr("Sistema de arquivos"), selection.filesystems, "tokens"],
                [qsTr("Sockets"), selection.sockets, "tokens"],
                [qsTr("Recursos compartilhados"), selection.shared, "tokens"],
                [qsTr("Dispositivos"), selection.devices, "tokens"]] },
            { title: qsTr("Dependências"), fields: [
                [qsTr("Requer"), selection.requires, "tokens"], [qsTr("Exigido por"), selection.requiredBy, "tokens"],
                [qsTr("Opcionais"), selection.optional],
                [qsTr("Compilação"), selection.build, "tokens"], [qsTr("Verificação"), selection.check, "tokens"]] },
            { title: qsTr("Comunidade"), fields: [
                [qsTr("Mantenedor"), selection.maintainer], [qsTr("Votos"), selection.votes],
                [qsTr("Enviado"), selection.submitted], [qsTr("Atualizado"), selection.modified],
                [qsTr("Marcado como desatualizado"), selection.outdated],
                [qsTr("Página do AUR"), selection.packageUrl, "link"], [qsTr("Palavras-chave"), selection.keywords],
                [qsTr("Pacote base"), selection.base]] }
        ]
        return groups.map(group => ({ title: group.title, fields: group.fields.filter(field => field[1]) }))
            .filter(group => group.fields.length)
    }
    property var marked: []
    property bool showingDetails: false
    property bool detailKeys: false
    property bool recipeVisible: false
    property string feedback: ""
    property string resultQuery: ""
    property string cursorTarget: ""

    readonly property int preferredWidth: live ? 900 : 800
    readonly property int preferredHeight: live ? 740 : 650
    width: parent ? Math.min(800, parent.width - 16) : 800
    height: parent ? Math.min(650, parent.height - 16) : 650
    padding: compact ? 8 : 12
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        search.clear()
        marked = []
        showingDetails = false
        detailKeys = false
        recipeVisible = false
        review = null
        feedback = ""
        cursorTarget = ""
        resetResults()
    }
    onOpened: search.forceActiveFocus()
    onResultsChanged: resetResults()
    onSelectionChanged: {
        if (live && selection && entryKey(selection) !== cursorTarget)
            recipeVisible = false
        Qt.callLater(details.resetScroll)
    }
    onReviewChanged: {
        if (review && visible) {
            if (removing) {
                Qt.callLater(() => {
                    if (panel.visible && panel.review)
                        (installButton.enabled ? installButton : reviewBack).forceActiveFocus()
                })
            } else {
                details.forceActiveFocus()
            }
        }
        Qt.callLater(details.resetScroll)
    }

    function resetResults() {
        const index = query === resultQuery && cursorTarget
            ? results.findIndex(entry => entryKey(entry) === cursorTarget) : -1
        resultQuery = query
        chooseResult(index >= 0 ? index : results.length ? 0 : -1)
        if (index < 0)
            resultsList.positionViewAtBeginning()
        if (!results.length) {
            showingDetails = false
            detailKeys = false
        }
    }

    function chooseResult(index: int) {
        resultsList.currentIndex = index
        cursorTarget = results[index] ? entryKey(results[index]) : ""
    }

    function moveSelection(offset: int) {
        if (review || detailKeys || recipeVisible) {
            details.scrollBy(offset * 36)
        } else if (results.length) {
            chooseResult((resultsList.currentIndex + offset + results.length) % results.length)
        }
    }

    function movePage(direction: int) {
        if (review || detailKeys || recipeVisible) {
            details.scrollBy(direction * details.height)
        } else if (results.length) {
            const count = Math.max(1, Math.floor(resultsList.height / (resultRowHeight + resultsList.spacing)))
            chooseResult(Math.max(0, Math.min(results.length - 1, resultsList.currentIndex + direction * count)))
        }
    }

    function scrollKey(event) {
        if (details.visible && (event.modifiers & Qt.AltModifier)
                && (event.key === Qt.Key_J || event.key === Qt.Key_K)) {
            details.scrollBy(event.key === Qt.Key_J ? 36 : -36)
            event.accepted = true
        } else if (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown) {
            movePage(event.key === Qt.Key_PageUp ? -1 : 1)
            event.accepted = true
        }
    }

    function focusSearch() {
        detailKeys = false
        showingDetails = false
        recipeVisible = false
        search.forceActiveFocus()
    }

    function leaveReview() {
        review = null
        feedback = ""
        focusSearch()
    }

    function toggleMark() {
        if (!selection || transactionBusy || review)
            return
        const name = entryKey(selection)
        if (live && marked.length >= 64 && !marked.includes(name)) {
            feedback = qsTr("Limite de 64 pacotes por operação.")
            return
        }
        marked = marked.includes(name) ? marked.filter(entry => entry !== name) : [...marked, name]
        review = null
        feedback = ""
    }

    function entryKey(entry): string {
        return live ? entry.target ?? (entry.repository + "/" + entry.name) : entry.name
    }

    function accentText(): color {
        const linear = value => value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4)
        const color = actionColor
        const luminance = 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b)
        return luminance >= 0.179 ? "#000000" : "#ffffff"
    }

    function downloadLabel(): string {
        const bytes = reviewRows.reduce((total, entry) => total + (entry.download ?? 0), 0)
        if (!bytes)
            return qsTr("Arquivos já em cache")
        const unit = bytes >= 1048576 ? 1048576 : 1024
        return (flatpakSource ? qsTr("Download máximo · %1 %2") : qsTr("Download previsto · %1 %2"))
            .arg((bytes / unit).toLocaleString(Qt.locale("pt_BR"), "f", 1))
            .arg(unit === 1048576 ? "MiB" : "KiB")
    }

    function installAction() {
        if (transactionBusy)
            return
        if (review) {
            if (review.canLaunch) {
                if (live)
                    launchRequested()
                else
                    simulateInstall()
            }
            return
        }
        if (needsCatalogSource) {
            if (catalogBusy)
                return
            catalogSourceRequested()
            return
        }
        if (!marked.length && !selection)
            return
        if (!marked.length)
            marked = [entryKey(selection)]
        recipeVisible = false
        detailKeys = false
        showingDetails = true
        feedback = ""
        if (live) {
            reviewRequested()
        } else {
            const rows = catalog.filter(entry => marked.includes(entryKey(entry)))
            review = { rows, toolsReady: true, canLaunch: rows.length > 0 }
        }
    }

    function toggleDetails() {
        if (!selection)
            return
        detailKeys = !detailKeys
        showingDetails = detailKeys
        if (showingDetails)
            details.resetScroll()
        search.forceActiveFocus()
    }

    function toggleRecipe() {
        recipeVisible = !recipeVisible
        if (recipeVisible)
            showingDetails = true
        details.resetScroll()
    }

    function simulateInstall() {
        const count = marked.length
        marked = []
        leaveReview()
        feedback = count === 1 ? qsTr("Simulação concluída · 1 pacote")
            : qsTr("Simulação concluída · %1 pacotes").arg(count)
    }

    Shortcut {
        sequences: ["Tab", "Ctrl+Space"]
        enabled: panel.opened && panel.selection !== null && !panel.review
        onActivated: {
            panel.toggleMark()
            search.forceActiveFocus()
        }
    }

    Shortcut {
        sequence: "Ctrl+D"
        enabled: panel.opened && panel.selection !== null
            && !panel.review && !panel.recipeVisible
        onActivated: panel.toggleDetails()
    }

    Shortcut {
        sequence: "F6"
        enabled: panel.opened && panel.selection !== null && !panel.review && !panel.recipeVisible
        onActivated: panel.toggleDetails()
    }

    Shortcut {
        sequence: "Ctrl+L"
        enabled: panel.opened && panel.live && !panel.review && !panel.transactionBusy
        onActivated: {
            panel.focusSearch()
            search.selectAll()
        }
    }

    Shortcut {
        sequence: "Ctrl+R"
        enabled: panel.opened && panel.live && !panel.transactionBusy
            && Boolean(panel.catalogError || panel.detailsError || panel.recipeError || panel.catalogNotice)
        onActivated: panel.retryRequested()
    }

    Shortcut {
        sequence: "Alt+B"
        enabled: panel.opened && panel.showsRecipe && panel.selection !== null && !panel.review
        onActivated: panel.toggleRecipe()
    }

    Shortcut {
        sequence: "Escape"
        enabled: panel.opened && !panel.transactionBusy
            && (panel.review !== null || panel.recipeVisible || panel.detailKeys)
        onActivated: panel.leaveReview()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.compact ? 6 : 10

        RowLayout {
            Layout.fillWidth: true
            spacing: ShellStyle.inlineGap

            PanelTitle {
                Layout.fillWidth: true
                title: panel.heading
                iconFamily: panel.iconFamily
                glyph: panel.flatpakSource ? Icons.flatpak : panel.showsRecipe ? Icons.aur : Icons.packageBox
                fontFamily: panel.fontFamily
            }

            PackageLabel {
                objectName: "packageCount"
                visible: panel.marked.length > 0
                text: panel.marked.length === 1 ? qsTr("1 marcado") : qsTr("%1 marcados").arg(panel.marked.length)
                font.pixelSize: ShellStyle.captionSize
            }
        }

        PanelSearch {
            id: search

            objectName: "packageSearch"
            visible: panel.review === null
            Layout.fillWidth: true
            implicitHeight: panel.compact ? ShellStyle.compactSearchHeight : ShellStyle.searchHeight
            textFamily: panel.fontFamily
            iconFamily: panel.iconFamily
            filled: true
            framed: true
            font.pixelSize: panel.compact ? ShellStyle.captionSize : ShellStyle.textSize
            placeholderText: panel.flatpakSource ? qsTr("Buscar por nome ou ID")
                : panel.showsRecipe ? qsTr("Buscar no AUR") : qsTr("Buscar pacote")
            readOnly: panel.transactionBusy
            onTextEdited: if (panel.detailKeys || panel.recipeVisible) panel.focusSearch()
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
            Keys.onPressed: event => {
                panel.scrollKey(event)
                if (!event.accepted && !panel.recipeVisible && (event.modifiers & Qt.ControlModifier)
                        && (event.key === Qt.Key_Home || event.key === Qt.Key_End)) {
                    panel.focusSearch()
                    panel.chooseResult(!panel.results.length ? -1
                        : event.key === Qt.Key_Home ? 0 : panel.results.length - 1)
                    event.accepted = true
                }
            }
        }

        PackageLabel {
            Layout.fillWidth: true
            visible: panel.review === null && Boolean(panel.catalogNotice)
            text: panel.catalogNotice
            wrapMode: Text.Wrap
        }

        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: panel.separator }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: panel.compact ? 0 : 9

            Rectangle {
                Layout.fillWidth: panel.compact || !panel.showDetailPane
                Layout.fillHeight: true
                Layout.preferredWidth: panel.compact ? 0 : Math.round(panel.availableWidth * 0.30)
                color: "transparent"
                border.width: 0
                visible: panel.review === null && (!panel.compact || !panel.showingDetails)

                PackageLabel {
                    id: resultHeader
                    visible: resultsList.count > 0
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.leftMargin: 9
                    height: visible ? 24 : 0
                    verticalAlignment: Text.AlignVCenter
                    text: resultsList.count === 1 ? qsTr("1 resultado") : qsTr("%1 resultados").arg(resultsList.count)
                    font.pixelSize: panel.compact ? 10 : 12
                }

                ListView {
                    id: resultsList

                    objectName: "packageResults"
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.top: resultHeader.bottom
                    anchors.margins: 5
                    clip: true
                    spacing: 3
                    model: panel.results
                    boundsBehavior: Flickable.StopAtBounds
                    highlightMoveDuration: 0
                    onCurrentIndexChanged: Qt.callLater(revealSelection)
                    onHeightChanged: Qt.callLater(revealSelection)
                    ScrollBar.vertical: ScrollBar {}

                    function revealSelection() {
                        if (visible && currentIndex >= 0) {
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
                        height: panel.resultRowHeight
                        padding: 0
                        leftPadding: 5
                        rightPadding: 5
                        focusPolicy: Qt.NoFocus
                        Accessible.name: modelData.name
                            + (panel.live ? ", " + modelData.repository : "")
                        Accessible.checkable: true
                        Accessible.checked: marked
                        onClicked: {
                            if (panel.review || panel.transactionBusy)
                                return
                            panel.chooseResult(index)
                            panel.focusSearch()
                        }

                        background: Rectangle {
                            color: row.marked ? DesktopTheme.colors.selected : row.hovered ? DesktopTheme.colors.tile : "transparent"
                            radius: Math.min(8, DesktopTheme.windowRadius)
                            border.width: row.selected && !panel.detailKeys && !panel.recipeVisible ? ShellStyle.focusStroke : 0
                            border.color: ShellStyle.menuFocusInk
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
                                    enabled: !panel.review && !panel.transactionBusy
                                    onClicked: {
                                        panel.chooseResult(row.index)
                                        panel.toggleMark()
                                        panel.focusSearch()
                                    }
                                }
                            }
                            PackageLabel {
                                Layout.fillWidth: true
                                text: row.modelData.name
                                color: panel.foreground
                                font.weight: row.selected ? Font.DemiBold : Font.Normal
                                elide: Text.ElideRight
                            }
                            PackageLabel {
                                visible: panel.live && !panel.removing && Boolean(row.modelData.installed)
                                text: "✓"
                                color: DesktopTheme.colors.success
                                Accessible.name: qsTr("Já instalado")
                            }
                            PackageLabel {
                                objectName: "packageResultSource"
                                visible: !panel.showsRecipe && resultsList.width >= 185
                                text: panel.flatpakSource && !panel.removing && row.modelData.branch !== "stable"
                                    ? row.modelData.branch : row.modelData.repository
                                Layout.maximumWidth: 78
                                color: row.marked || row.selected ? panel.foreground : panel.secondary
                                elide: Text.ElideRight
                                font.pixelSize: 11
                            }
                        }
                    }
                }

                ColumnLayout {
                    objectName: "packageEmpty"
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 16, 360)
                    spacing: 7
                    visible: resultsList.count === 0

                    PackageLabel {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: panel.catalogError ? qsTr("Busca indisponível")
                            : panel.catalogBusy ? qsTr("Buscando pacotes…")
                            : panel.needsCatalogSource ? qsTr("Conectar ao Flathub")
                            : panel.remoteSearch && panel.query.length < 2 ? qsTr("Buscar no AUR")
                            : panel.removing && !panel.query ? qsTr("Nenhum pacote instalado")
                            : qsTr("Nenhum pacote encontrado")
                        font.pixelSize: panel.compact ? 13 : 18
                        font.weight: Font.DemiBold
                        color: panel.foreground
                        wrapMode: Text.Wrap
                    }

                    PackageLabel {
                        Layout.fillWidth: true
                        visible: Boolean(text)
                        text: panel.catalogError || (panel.remoteSearch && panel.query.length < 2
                            ? qsTr("Digite pelo menos dois caracteres.")
                            : panel.needsCatalogSource && !panel.catalogBusy
                                ? qsTr("Adicione a fonte assinada à sua conta para buscar aplicativos.") : "")
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: panel.showDetailPane
                color: DesktopTheme.colors.tile
                border.width: panel.detailKeys || (panel.review && details.activeFocus) ? 1 : 0
                border.color: panel.accent
                radius: Math.min(12, DesktopTheme.windowRadius)

                PanelScroll {
                    id: details

                    objectName: "packageDetails"
                    anchors.fill: parent
                    anchors.margins: panel.detailPadding
                    revealFocus: false
                    Keys.onUpPressed: panel.moveSelection(-1)
                    Keys.onDownPressed: panel.moveSelection(1)
                    Keys.onPressed: event => panel.scrollKey(event)
                    Keys.onReturnPressed: event => {
                        if (!event.isAutoRepeat && !panel.removing)
                            panel.installAction()
                    }
                    Keys.onEnterPressed: event => {
                        if (!event.isAutoRepeat && !panel.removing)
                            panel.installAction()
                    }

                    body: ColumnLayout {
                        spacing: panel.compact ? 7 : 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            visible: panel.selection !== null && !panel.recipeVisible && !panel.review

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                PackageLabel {
                                    Layout.fillWidth: true
                                    text: panel.selection?.name ?? ""
                                    color: panel.foreground
                                    font.pixelSize: panel.compact ? 17 : 25
                                    font.weight: Font.DemiBold
                                    wrapMode: Text.WrapAnywhere
                                }
                                RadioRow {
                                    visible: panel.showsRecipe
                                    text: "PKGBUILD"
                                    fontFamily: panel.fontFamily
                                    textPixelSize: panel.compact ? 10 : 12
                                    textColor: panel.accent
                                    fill: DesktopTheme.colors.frame
                                    implicitHeight: panel.compact ? 23 : 27
                                    focusPolicy: Qt.NoFocus
                                    onClicked: panel.toggleRecipe()
                                }
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 6

                                PackageDetailTag {
                                    fontFamily: panel.fontFamily
                                    compact: panel.compact
                                    text: panel.selectedDetails?.repository === "aur" ? "AUR"
                                        : panel.selectedDetails?.repository ?? ""
                                }
                                PackageDetailTag {
                                    fontFamily: panel.fontFamily
                                    compact: panel.compact
                                    text: panel.removing ? "" : panel.selectedDetails?.version ?? ""
                                }
                                PackageDetailTag {
                                    fontFamily: panel.fontFamily
                                    compact: panel.compact
                                    text: panel.selectedDetails?.installed
                                        ? qsTr("Instalado · %1").arg(panel.selectedDetails.installed) : ""
                                    labelColor: DesktopTheme.colors.success
                                }
                            }

                            PackageLabel {
                                Layout.fillWidth: true
                                text: panel.selectedDetails?.summary ?? ""
                                visible: Boolean(text)
                                wrapMode: Text.Wrap
                                lineHeight: 1.15
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: warning.implicitHeight + 16
                            visible: !panel.review && !panel.recipeVisible && Boolean(warning.text)
                            color: DesktopTheme.colors.frame
                            border.color: panel.separator
                            radius: Math.min(7, DesktopTheme.windowRadius)

                            PackageLabel {
                                id: warning
                                objectName: "packageWarning"
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.margins: 8
                                text: panel.live ? (panel.metadata?.matchingConflicts?.length
                                    ? qsTr("⚠ Conflita com pacote instalado: %1").arg(panel.metadata.matchingConflicts.join(", ")) : "")
                                    : panel.selection?.alternative
                                    ? qsTr("⚠ Existe versão oficial: %1. Este pacote conflita com ela.").arg(panel.selection.alternative)
                                    : ""
                                color: DesktopTheme.colors.warning
                                wrapMode: Text.Wrap
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            visible: panel.recipeVisible && panel.selection !== null && !panel.review
                            PackageLabel {
                                Layout.fillWidth: true
                                text: "PKGBUILD"
                                color: panel.foreground
                                font.pixelSize: panel.compact ? 16 : 21
                                font.weight: Font.DemiBold
                            }
                            RadioRow {
                                text: qsTr("Detalhes")
                                fontFamily: panel.fontFamily
                                implicitHeight: 25
                                focusPolicy: Qt.NoFocus
                                onClicked: panel.toggleRecipe()
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: recipeContent.implicitHeight + 18
                            visible: panel.recipeVisible && panel.selection !== null && !panel.review
                            color: DesktopTheme.colors.frame
                            border.color: panel.separator
                            radius: Math.min(7, DesktopTheme.windowRadius)

                            PackageLabel {
                                id: recipeContent
                                objectName: "packageRecipe"
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 9
                                visible: parent.visible
                                text: panel.live ? panel.recipeError || (panel.recipeBusy ? qsTr("Carregando PKGBUILD…")
                                    : panel.recipeText) : panel.selection ? qsTr("# Exemplo de metadados do PKGBUILD") + "\n\n"
                                    + "pkgname=" + panel.selection.name + "\n"
                                    + "pkgver=" + panel.selection.version + "\n"
                                    + "license=('" + panel.selection.license + "')" : ""
                                wrapMode: Text.WrapAnywhere
                                color: panel.foreground
                                font.family: "monospace"
                                font.pixelSize: panel.compact ? 10 : 12
                            }
                        }

                        PackageLabel {
                            Layout.fillWidth: true
                            visible: !panel.review && !panel.recipeVisible && Boolean(text)
                            text: panel.detailsError || (panel.detailsBusy ? qsTr("Carregando detalhes…") : "")
                            color: panel.detailsError ? DesktopTheme.colors.warning : panel.secondary
                            wrapMode: Text.Wrap
                        }

                        Repeater {
                            model: panel.recipeVisible || panel.review ? [] : panel.sections

                            delegate: ColumnLayout {
                                id: group
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: panel.compact ? 5 : 8
                                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: panel.separator }
                                PackageLabel {
                                    text: group.modelData.title
                                    color: panel.foreground
                                    font.weight: Font.DemiBold
                                    font.pixelSize: panel.compact ? 11 : 14
                                }
                                Repeater {
                                    model: group.modelData.fields
                                    delegate: PackageDetailField {
                                        Layout.fillWidth: true
                                        fontFamily: panel.fontFamily
                                        compact: panel.compact
                                    }
                                }
                            }
                        }

                        PackageLabel {
                            Layout.fillWidth: true
                            visible: panel.selection === null && !panel.review
                            text: qsTr("Selecione um pacote para ver os detalhes.")
                            wrapMode: Text.Wrap
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: panel.review !== null
                            spacing: panel.compact ? 7 : 11

                            PackageLabel {
                                objectName: "packageReviewHeading"
                                Layout.fillWidth: true
                                color: panel.foreground
                                font.weight: Font.DemiBold
                                font.pixelSize: ShellStyle.titleSize
                                text: panel.removing ? qsTr("Revisar remoção") : qsTr("Revisar instalação")
                            }

                            PackageLabel {
                                Layout.fillWidth: true
                                text: !panel.live
                                    ? qsTr("Simulação com dados de exemplo.")
                                    : panel.removing ? (panel.flatpakSource
                                        ? qsTr("O Flatpak removerá os itens abaixo e manterá os dados dos aplicativos.")
                                        : qsTr("O pacman removerá os itens abaixo após a autorização sudo."))
                                    : !panel.reviewRows.length
                                    ? (panel.flatpakSource ? qsTr("Os aplicativos selecionados já estão instalados.")
                                        : qsTr("Os pacotes selecionados já estão atualizados."))
                                    : panel.flatpakSource
                                    ? qsTr("O Flatpak vai aplicar as alterações abaixo à sua conta, sem pedir sudo.")
                                    : panel.remoteSearch
                                    ? qsTr("O yay vai compilar os pacotes do AUR e resolver as dependências. Revise o PKGBUILD antes de instalar.")
                                    : qsTr("O pacman vai instalar os pacotes e as dependências listados abaixo.")
                                wrapMode: Text.Wrap
                            }

                            PackageDetailTag {
                                fontFamily: panel.fontFamily
                                compact: panel.compact
                                visible: !panel.removing
                                text: !panel.live ? "" : panel.remoteSearch ? qsTr("Compilação do AUR")
                                    : panel.reviewRows.length ? panel.downloadLabel() : ""
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: reviewWarningLabel.implicitHeight + 16
                                visible: Boolean(panel.reviewWarning)
                                color: DesktopTheme.colors.frame
                                border.color: panel.separator
                                radius: Math.min(7, DesktopTheme.windowRadius)

                                PackageLabel {
                                    id: reviewWarningLabel
                                    objectName: "packageReviewWarning"
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.margins: 8
                                    text: panel.reviewWarning
                                    color: DesktopTheme.colors.warning
                                    wrapMode: Text.Wrap
                                }
                            }

                            Repeater {
                                model: panel.reviewRows
                                delegate: ColumnLayout {
                                    id: changeRow
                                    required property var modelData
                                    readonly property bool requested: panel.marked.includes(panel.entryKey(modelData))
                                    Layout.fillWidth: true
                                    spacing: 4
                                    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: panel.separator }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 7
                                        PackageLabel {
                                            Layout.fillWidth: true
                                            text: changeRow.modelData.name
                                            color: panel.foreground
                                            font.weight: Font.DemiBold
                                            elide: Text.ElideRight
                                        }
                                        PackageLabel {
                                            text: changeRow.modelData.version
                                            font.family: "monospace"
                                            font.pixelSize: panel.compact ? 10 : 12
                                            Layout.maximumWidth: panel.compact ? 98 : 190
                                            elide: Text.ElideRight
                                        }
                                    }
                                    PackageLabel {
                                        Layout.fillWidth: true
                                        text: (changeRow.modelData.repository === "aur" ? "AUR" : changeRow.modelData.repository)
                                            + " · " + (changeRow.requested
                                                ? qsTr("Selecionado") : changeRow.modelData.kind === "runtime"
                                                    ? qsTr("Runtime ou extensão") : qsTr("Dependência"))
                                            + (changeRow.modelData.action === "update" ? " · " + qsTr("Atualizar") : "")
                                        color: changeRow.requested ? panel.foreground : panel.secondary
                                        font.pixelSize: ShellStyle.captionSize
                                        wrapMode: Text.Wrap
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: panel.separator }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            PackageLabel {
                objectName: "packageFeedback"
                Layout.fillWidth: true
                text: panel.feedback || (panel.transactionBusy ? qsTr("Preparando…")
                    : panel.review ? (panel.review.canLaunch ? (panel.removing && !panel.compact
                        ? qsTr("Enter confirmar · PgUp/PgDn rolar · Esc voltar")
                        : qsTr("Enter confirmar · Esc voltar")) : qsTr("Esc voltar"))
                    : panel.needsCatalogSource ? (panel.catalogBusy ? qsTr("Preparando catálogo…") : qsTr("Enter adicionar Flathub"))
                    : (panel.detailKeys || panel.recipeVisible) ? qsTr("↑/↓ rolar · Esc voltar")
                    : panel.compact ? qsTr("↑/↓ navegar · Tab marcar")
                    : qsTr("↑/↓ navegar · Tab marcar · PgUp/PgDn paginar · F6 detalhes"))
                color: panel.live && panel.feedback ? DesktopTheme.colors.warning : panel.secondary
                font.pixelSize: ShellStyle.captionSize
                wrapMode: Text.Wrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: ShellStyle.inlineGap

                Item { Layout.fillWidth: true }

                RadioRow {
                    visible: panel.live && !panel.review && !panel.transactionBusy
                        && Boolean(panel.catalogError || panel.detailsError || panel.recipeError || panel.catalogNotice)
                    text: panel.compact ? qsTr("Repetir") : qsTr("Tentar de novo")
                    fontFamily: panel.fontFamily
                    textPixelSize: panel.compact ? ShellStyle.captionSize : ShellStyle.textSize
                    implicitHeight: 30
                    fill: DesktopTheme.colors.tile
                    onClicked: panel.retryRequested()
                }

                RadioRow {
                    id: reviewBack
                    objectName: "packageBack"
                    visible: panel.review !== null
                    enabled: !panel.transactionBusy
                    text: qsTr("Voltar")
                    fontFamily: panel.fontFamily
                    textPixelSize: panel.compact ? ShellStyle.captionSize : ShellStyle.textSize
                    implicitHeight: 30
                    fill: DesktopTheme.colors.tile
                    onClicked: panel.leaveReview()
                    Keys.onPressed: event => panel.scrollKey(event)
                    Keys.onReturnPressed: event => {
                        if (!event.isAutoRepeat)
                            panel.leaveReview()
                    }
                    Keys.onEnterPressed: event => {
                        if (!event.isAutoRepeat)
                            panel.leaveReview()
                    }
                }

                RadioRow {
                    objectName: "packageDetailsButton"
                    visible: panel.compact && !panel.review && !panel.needsCatalogSource
                    enabled: panel.selection !== null && !panel.transactionBusy
                    implicitHeight: 30
                    fontFamily: panel.fontFamily
                    textPixelSize: ShellStyle.captionSize
                    fill: DesktopTheme.colors.tile
                    text: panel.showingDetails ? qsTr("Lista") : qsTr("Detalhes")
                    onClicked: {
                        if (panel.showingDetails)
                            panel.focusSearch()
                        else
                            panel.toggleDetails()
                    }
                }

                Button {
                    id: installButton
                    objectName: "packageInstall"
                    enabled: !panel.transactionBusy && (panel.review ? panel.review.canLaunch
                        : panel.needsCatalogSource ? !panel.catalogBusy
                        : panel.marked.length > 0 || panel.selection !== null)
                    implicitHeight: panel.compact ? 30 : 34
                    implicitWidth: Math.max(90, contentItem.implicitWidth + 24)
                    font.family: panel.fontFamily
                    font.pixelSize: panel.compact ? ShellStyle.captionSize : ShellStyle.textSize
                    text: panel.review ? (panel.live ? (panel.removing ? qsTr("Remover") : qsTr("Instalar")) : qsTr("Simular"))
                        : panel.needsCatalogSource ? qsTr("Adicionar Flathub") : qsTr("Revisar")
                    onClicked: panel.installAction()
                    Keys.onPressed: event => panel.scrollKey(event)
                    Keys.onReturnPressed: event => {
                        if (!event.isAutoRepeat)
                            panel.installAction()
                    }
                    Keys.onEnterPressed: event => {
                        if (!event.isAutoRepeat)
                            panel.installAction()
                    }

                    background: Rectangle {
                        radius: Math.min(6, DesktopTheme.windowRadius)
                        color: installButton.enabled ? panel.actionColor : DesktopTheme.colors.tile
                        opacity: installButton.down ? 0.85 : 1
                        border.width: installButton.activeFocus ? ShellStyle.focusStroke : 0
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
    }

    component PackageLabel: Text {
        textFormat: Text.PlainText
        color: panel.secondary
        font.family: panel.fontFamily
        font.pixelSize: panel.compact ? 11 : ShellStyle.textSize
    }
}
