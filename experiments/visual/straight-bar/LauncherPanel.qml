pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

Popup {
    id: launcher

    required property string fontFamily
    signal activationRequested(string identity)
    signal catalogRetryRequested()

    property var desktopApplications: null
    property var iconSource: icon => ""
    readonly property bool desktopMode: desktopApplications !== null
    property bool catalogLoading: false
    property string catalogError: ""
    property string activationError: ""
    property string activatingName: ""
    property bool activationDismissed: false
    readonly property bool activating: activatingName !== ""
    readonly property string statusText: activationError || (activating ? qsTr("Abrindo %1…").arg(activatingName)
        : results.length ? catalogError : "")

    readonly property var fixtureApplications: [
        { name: qsTr("Arquivos"), genericname: qsTr("Gerenciador de arquivos"), glyph: Icons.folder },
        { name: qsTr("Calculadora"), genericname: qsTr("Operações e conversões"), glyph: Icons.calculate },
        { name: qsTr("Editor de texto"), genericname: qsTr("Documentos e notas"), glyph: Icons.document },
        { name: "Firefox", genericname: qsTr("Navegador Web"), glyph: Icons.publicWeb },
        { name: "Firejail", genericname: qsTr("Isolamento de aplicativos"), glyph: Icons.lock },
        { name: qsTr("Terminal"), genericname: qsTr("Linha de comando"), glyph: Icons.terminal }
    ]
    readonly property var searchIndex: (desktopApplications ?? fixtureApplications).map(app => ({
        app,
        name: normalize(app.name),
        metadata: normalize([app.id, app.genericname, app.comment, app.keywords].filter(Boolean).join(" "))
    }))
    readonly property var labelCounts: {
        const counts = new Map()
        for (const entry of searchIndex) {
            const label = labelKey(entry.app)
            counts.set(label, (counts.get(label) ?? 0) + 1)
        }
        return counts
    }
    property var results: []
    property int selectedIndex: -1
    readonly property string emptyTitle: catalogError ? qsTr("Falha ao carregar aplicativos")
        : catalogLoading ? qsTr("Carregando aplicativos…") : searchIndex.length
            ? qsTr("Nenhum resultado") : qsTr("Nenhum aplicativo disponível")

    objectName: "straightBarLauncher"
    readonly property bool compact: width < 380
    readonly property int rowHeight: compact ? ShellStyle.compactResultRowHeight : ShellStyle.resultRowHeight
    readonly property int inputHeight: compact ? ShellStyle.compactSearchHeight : ShellStyle.searchHeight
    readonly property int labelInset: ShellStyle.rowInset + ShellStyle.iconColumn + ShellStyle.inlineGap
    readonly property int visibleRows: Math.max(2, Math.min(10, results.length))
    readonly property int footerHeight: 36
    readonly property real heightAvailable: Math.max(0, (parent?.height ?? 0) - topClearance - 16)
    readonly property real fixedHeight: 2 * padding + inputHeight + footerHeight + 2 * ShellStyle.inlineGap
    readonly property real expandedHeight: Math.min(heightAvailable, fixedHeight + Math.max(2, Math.min(10, searchIndex.length)) * rowHeight)
    property int topClearance: 0
    width: Math.max(0, Math.min(512, (parent?.width ?? 0) - 16))
    height: Math.min(heightAvailable, fixedHeight + visibleRows * rowHeight)
    x: Math.round(((parent?.width ?? 0) - width) / 2)
    // Anchor the search to the catalog's opening position while results change.
    y: Math.max(topClearance, Math.round(((parent?.height ?? 0) - expandedHeight) / 2))
    padding: compact ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    modal: true
    dim: false
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    onSearchIndexChanged: Qt.callLater(refreshCatalog)
    onAboutToShow: {
        activationError = ""
        search.clear()
        updateResults(false)
    }
    onOpened: search.forceActiveFocus()
    onAboutToHide: if (activating) activationDismissed = true

    function normalize(value: string): string {
        return value.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    }

    function identity(app: var): string { return app?.id ?? app?.name ?? "" }

    function appCategory(app: var): string {
        return app.genericname && normalize(app.genericname) !== normalize(app.name) ? app.genericname : ""
    }

    function labelKey(app: var): string { return normalize(app.name + "\n" + appCategory(app)) }

    function resultDetail(app: var): string {
        return (labelCounts.get(labelKey(app)) > 1 && app.id) ? app.id : appCategory(app)
    }

    function refreshCatalog(): void { updateResults(true) }

    function updateResults(keepSelection: bool): void {
        const previous = keepSelection ? identity(results[selectedIndex]) : ""
        const query = normalize(search.text).trim().replace(/\s+/g, " ")
        const terms = query.split(" ")
        const groups = [[], [], [], []]
        for (const entry of searchIndex) {
            if (!query || entry.name === query)
                groups[0].push(entry.app)
            else if (entry.name.startsWith(query))
                groups[1].push(entry.app)
            else if (terms.every(term => entry.name.includes(term)))
                groups[2].push(entry.app)
            else if (terms.every(term => entry.name.includes(term) || entry.metadata.includes(term)))
                groups[3].push(entry.app)
        }
        results = groups[0].concat(groups[1], groups[2], groups[3])
        selectedIndex = results.length ? Math.max(0, results.findIndex(app => identity(app) === previous)) : -1
        Qt.callLater(revealSelection)
    }

    function revealSelection(): void {
        if (selectedIndex >= 0)
            resultsList.positionViewAtIndex(selectedIndex, ListView.Contain)
    }

    function moveSelection(step: int): void {
        if (results.length) {
            selectedIndex = Math.min(results.length - 1, Math.max(0, selectedIndex + step))
            revealSelection()
        }
    }

    function activate(index: int): void {
        if (activating || index < 0 || index >= results.length || !opened)
            return
        const app = results[index]
        activationError = ""
        if (desktopMode) {
            activatingName = app.name
            activationDismissed = false
            activationRequested(app.id)
        } else {
            activationRequested(app.name)
            close()
        }
    }

    function finishActivation(success: bool): void {
        if (!activating)
            return
        const name = activatingName
        activatingName = ""
        if (activationDismissed) {
            activationDismissed = false
            return
        }
        if (success) {
            close()
        } else {
            activationError = qsTr("Falha ao abrir %1").arg(name)
            search.forceActiveFocus()
        }
    }

    background: PanelFrame {}

    Shortcut {
        sequence: "F2"
        enabled: launcher.opened
        onActivated: launcher.close()
    }

    FontLoader {
        id: symbols
        source: "fonts/MaterialSymbolsRounded-Bar.ttf"
    }

    contentItem: ColumnLayout {
        spacing: ShellStyle.inlineGap

        PanelSearch {
            id: search
            objectName: "straightLauncherInput"
            Layout.fillWidth: true
            Layout.preferredHeight: launcher.inputHeight
            filled: true
            framed: true
            leftPadding: launcher.labelInset
            rightPadding: clearButton.visible ? clearButton.width + 4 : ShellStyle.rowInset
            iconInset: ShellStyle.rowInset + 1
            selectByMouse: true
            placeholderText: qsTr("Buscar aplicativos")
            selectionColor: DesktopTheme.colors.selected
            selectedTextColor: DesktopTheme.colors.foreground
            textFamily: launcher.fontFamily
            iconFamily: symbols.name

            onTextChanged: {
                launcher.activationError = ""
                launcher.updateResults(false)
            }
            onAccepted: launcher.activate(launcher.selectedIndex)
            Keys.onUpPressed: launcher.moveSelection(-1)
            Keys.onDownPressed: launcher.moveSelection(1)

            ToolButton {
                id: clearButton
                objectName: "launcherClear"
                anchors.right: parent.right
                anchors.rightMargin: 2
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: parent.height - 4
                text: "×"
                visible: search.length > 0
                Accessible.name: qsTr("Limpar busca")
                contentItem: Text {
                    text: clearButton.text
                    color: DesktopTheme.colors.foreground
                    font.family: launcher.fontFamily
                    font.pixelSize: ShellStyle.titleSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: ShellStyle.controlRadius
                    color: clearButton.hovered ? DesktopTheme.colors.selected : "transparent"
                    border.width: clearButton.activeFocus ? ShellStyle.focusStroke : 0
                    border.color: DesktopTheme.colors.accent
                }
                onClicked: {
                    search.clear()
                    search.forceActiveFocus()
                }
                Keys.onReturnPressed: click()
                Keys.onEnterPressed: click()
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            clip: true

            ListView {
                id: resultsList
                objectName: "straightLauncherResults"
                anchors.fill: parent
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: launcher.results
                currentIndex: launcher.selectedIndex
                ScrollBar.vertical: ScrollBar {
                    policy: resultsList.contentHeight > resultsList.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
                }

                delegate: ItemDelegate {
                    id: result
                    required property var modelData
                    required property int index
                    readonly property bool selected: ListView.isCurrentItem
                    readonly property string detail: launcher.resultDetail(modelData)
                    width: ListView.view.width
                    height: launcher.rowHeight
                    padding: 0
                    hoverEnabled: true
                    focusPolicy: Qt.NoFocus
                    activeFocusOnTab: false
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.name
                    Accessible.description: detail
                    Accessible.selectable: true
                    Accessible.selected: selected
                    Accessible.onPressAction: launcher.activate(index)
                    onClicked: launcher.activate(index)

                    background: Rectangle {
                        radius: ShellStyle.controlRadius
                        color: result.selected ? DesktopTheme.colors.selected
                            : result.hovered ? DesktopTheme.colors.tile : "transparent"
                        Rectangle {
                            visible: result.selected
                            anchors.verticalCenter: parent.verticalCenter
                            width: ShellStyle.focusStroke
                            height: parent.height - 2 * ShellStyle.controlRadius
                            radius: Math.min(ShellStyle.controlRadius, width / 2)
                            color: DesktopTheme.colors.accent
                        }
                    }

                    contentItem: Item {
                        Image {
                            id: appIcon
                            objectName: "launcherAppIcon"
                            x: ShellStyle.rowInset
                            anchors.verticalCenter: parent.verticalCenter
                            width: ShellStyle.iconColumn
                            height: width
                            sourceSize.width: width
                            sourceSize.height: height
                            source: launcher.iconSource(result.modelData.icon ?? "")
                            fillMode: Image.PreserveAspectFit
                            visible: status === Image.Ready
                        }

                        Text {
                            objectName: "launcherIconFallback"
                            anchors.centerIn: appIcon
                            visible: !appIcon.visible
                            text: result.modelData.glyph ?? Icons.apps
                            font.family: symbols.name
                            font.pixelSize: ShellStyle.iconSize
                            color: DesktopTheme.colors.muted
                        }

                        Column {
                            x: launcher.labelInset
                            width: Math.max(0, parent.width - x - keyboardCue.width - 2 * ShellStyle.rowInset)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            FontMetrics { id: titleMetrics; font: resultTitle.font }
                            Text {
                                id: resultTitle
                                objectName: "launcherResultTitle"
                                readonly property bool spansTwoLines: result.detail !== result.modelData.id
                                    && titleMetrics.advanceWidth(text) > width
                                width: parent.width
                                text: result.modelData.name
                                textFormat: Text.PlainText
                                wrapMode: spansTwoLines ? Text.Wrap : Text.NoWrap
                                maximumLineCount: spansTwoLines ? 2 : 1
                                elide: Text.ElideRight
                                color: DesktopTheme.colors.foreground
                                font.family: launcher.fontFamily
                                font.pixelSize: ShellStyle.textSize
                                font.weight: result.selected ? Font.Medium : Font.Normal
                            }
                            Text {
                                objectName: "launcherResultDetail"
                                width: parent.width
                                visible: text !== "" && !resultTitle.spansTwoLines
                                text: result.detail
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: result.selected ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
                                font.family: launcher.fontFamily
                                font.pixelSize: ShellStyle.captionSize
                            }
                        }

                        Text {
                            id: keyboardCue
                            anchors.right: parent.right
                            anchors.rightMargin: ShellStyle.rowInset
                            anchors.verticalCenter: parent.verticalCenter
                            text: "↵"
                            color: DesktopTheme.colors.accent
                            font.family: launcher.fontFamily
                            font.pixelSize: ShellStyle.textSize
                            visible: result.selected && !launcher.activating
                        }
                    }
                }
            }

            Column {
                objectName: "straightLauncherEmpty"
                anchors.verticalCenter: parent.verticalCenter
                x: ShellStyle.rowInset
                width: parent.width - 2 * x
                spacing: ShellStyle.rowGap + 2
                visible: resultsList.count === 0

                Text {
                    width: parent.width
                    text: launcher.emptyTitle
                    wrapMode: Text.Wrap
                    color: DesktopTheme.colors.foreground
                    font.family: launcher.fontFamily
                    font.pixelSize: ShellStyle.textSize
                    font.weight: Font.Medium
                }
                Text {
                    width: parent.width
                    visible: !launcher.catalogError && !launcher.catalogLoading && search.length > 0
                    text: qsTr("Tente outro nome ou limpe a busca.")
                    wrapMode: Text.Wrap
                    color: DesktopTheme.colors.muted
                    font.family: launcher.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: launcher.footerHeight

            Rectangle {
                width: parent.width
                height: 1
                color: DesktopTheme.colors.divider
            }

            RowLayout {
                anchors.fill: parent
                anchors.topMargin: 1
                spacing: ShellStyle.inlineGap

                Text {
                    objectName: "straightLauncherStatus"
                    Layout.fillWidth: true
                    Layout.leftMargin: ShellStyle.rowInset
                    text: launcher.statusText || (launcher.results.length ? qsTr("↑↓ Navegar") : "")
                    textFormat: Text.PlainText
                    wrapMode: launcher.statusText ? Text.Wrap : Text.NoWrap
                    maximumLineCount: launcher.statusText ? 2 : 1
                    elide: Text.ElideRight
                    color: launcher.activationError || launcher.catalogError ? DesktopTheme.colors.error : DesktopTheme.colors.muted
                    font.family: launcher.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                    Accessible.ignored: text === ""
                }

                RadioRow {
                    objectName: "launcherRetryCatalog"
                    visible: launcher.catalogError !== ""
                    Layout.preferredHeight: launcher.footerHeight - 1
                    fontFamily: launcher.fontFamily
                    text: qsTr("Tentar novamente")
                    textPixelSize: ShellStyle.captionSize
                    onClicked: launcher.catalogRetryRequested()
                    Keys.onReturnPressed: click()
                    Keys.onEnterPressed: click()
                }

                Text {
                    visible: !launcher.catalogError && !launcher.statusText
                    Layout.rightMargin: ShellStyle.rowInset
                    text: qsTr("Esc Fechar")
                    color: DesktopTheme.colors.muted
                    font.family: launcher.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                }
            }
        }
    }
}
