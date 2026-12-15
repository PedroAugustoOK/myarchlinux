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
    property var notificationSource: null
    property bool fixtureEnabled: true
    property bool backendDisabled: false
    property bool fixtureQuiet: false
    readonly property bool doNotDisturb: notificationSource?.quiet ?? fixtureQuiet
    property bool showingHistory: false
    property bool requestHistory: false
    property bool confirmingClearHistory: false
    property string keyboardEntryId: ""
    property string selectedEntryId
    property string feedback
    readonly property var sampleEntries: [
        { id: "wifi", title: qsTr("Wi-Fi"), message: qsTr("Conectado à rede MyArch Demo."),
            time: qsTr("Agora"), bucket: qsTr("Agora"), glyph: "\ue63e", actions: [] },
        { id: "bluetooth", title: qsTr("Bluetooth"), message: qsTr("Fones de ouvido conectados."),
            time: qsTr("2 min"), bucket: qsTr("Agora"), glyph: "\ue1a7", actions: [] },
        { id: "update", title: qsTr("Atualização do sistema"), message: qsTr("3 pacotes prontos para instalar."),
            time: qsTr("18 min"), bucket: qsTr("Hoje"), glyph: "\ue627",
            actions: [{ label: qsTr("Atualizar"), feedback: qsTr("Atualização marcada na prévia.") }] },
        { id: "download", title: qsTr("Baixando arquivo"), message: qsTr("arquivo-exemplo.iso"), progress: 62,
            time: qsTr("24 min"), bucket: qsTr("Hoje"), glyph: "\uf090", actions: [
                { label: qsTr("Abrir"), feedback: qsTr("Abertura do arquivo simulada.") },
                { label: qsTr("Mostrar na pasta"), feedback: qsTr("Abertura da pasta simulada.") }
            ] },
        { id: "calendar", title: qsTr("Calendário"), message: qsTr("Reunião de revisão em 15 minutos."),
            time: qsTr("29 min"), bucket: qsTr("Hoje"), glyph: "\ue878", actions: [] }
    ]
    property var archivedEntryIds: []
    property var clearedEntryIds: []
    readonly property var recentEntries: notificationSource?.recentEntries
        ?? (fixtureEnabled ? sampleEntries.filter(entry => !archivedEntryIds.includes(entry.id) && !clearedEntryIds.includes(entry.id)) : [])
    readonly property var historyEntries: notificationSource?.historyEntries
        ?? (fixtureEnabled ? sampleEntries.filter(entry => archivedEntryIds.includes(entry.id) && !clearedEntryIds.includes(entry.id)) : [])
    readonly property var displayedEntries: showingHistory ? historyEntries : recentEntries
    readonly property string bellGlyph: doNotDisturb ? "\ue7f6" : "\ue7f5"
    readonly property int preferredWidth: 320
    readonly property bool compact: width < preferredWidth
    readonly property int avatarSize: compact ? 32 : 40
    readonly property int preferredHeight: Math.ceil(contentItem.implicitHeight + padding * 2)
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent

    signal entryFocusRequested(int index)

    ListModel { id: entryRows }
    Component.onCompleted: syncEntryRows()
    onDisplayedEntriesChanged: syncEntryRows()

    Connections {
        target: panel.notificationSource
        ignoreUnknownSignals: true
        function onCodeCopyFinished(success) {
            panel.feedback = success ? qsTr("Código copiado.") : qsTr("Não foi possível copiar o código.")
        }
    }

    objectName: "notificationsPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: compact ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        confirmingClearHistory = false
        showingHistory = requestHistory
        requestHistory = false
        selectedEntryId = ""
        keyboardEntryId = ""
        feedback = ""
    }
    onOpened: {
        scroll.resetScroll()
        focusEntry(0)
    }

    function syncEntryRows(): void {
        const ids = displayedEntries.map(entry => entry.id)
        for (let index = 0; index < ids.length; ++index) {
            let previous = index
            while (previous < entryRows.count && entryRows.get(previous).entryId !== ids[index])
                previous++
            if (previous === entryRows.count)
                entryRows.insert(index, { entryId: ids[index] })
            else if (previous !== index)
                entryRows.move(previous, index, 1)
        }
        if (entryRows.count > ids.length)
            entryRows.remove(ids.length, entryRows.count - ids.length)
        if (!ids.includes(selectedEntryId))
            selectedEntryId = ""
        if (!ids.includes(keyboardEntryId))
            keyboardEntryId = ""
    }

    function focusEntry(index: int) {
        Qt.callLater(() => {
            if (!panel.opened || panel.confirmingClearHistory)
                return
            quietButton.forceActiveFocus()
            if (panel.displayedEntries.length > 0)
                panel.entryFocusRequested(Math.min(index, panel.displayedEntries.length - 1))
        })
    }

    function archiveEntry(id: string) {
        const index = recentEntries.findIndex(entry => entry.id === id)
        if (index < 0)
            return
        if (notificationSource)
            notificationSource.archive(id)
        else
            archivedEntryIds = archivedEntryIds.concat(id)
        selectedEntryId = ""
        feedback = ""
        focusEntry(index)
    }

    function archiveAll() {
        if (notificationSource)
            notificationSource.archiveAll()
        else
            archivedEntryIds = sampleEntries.map(entry => entry.id)
        selectedEntryId = ""
        feedback = ""
        historyButton.forceActiveFocus()
    }

    function showHistoryView() {
        confirmingClearHistory = false
        showingHistory = true
        selectedEntryId = ""
        scroll.resetScroll()
        focusEntry(0)
    }

    function requestClearHistory() {
        if (showingHistory && historyEntries.length) {
            confirmingClearHistory = true
            keepHistoryButton.forceActiveFocus()
        }
    }

    function finishClearHistory(confirmed: bool) {
        if (!confirmingClearHistory)
            return
        confirmingClearHistory = false
        if (confirmed && showingHistory && historyEntries.length) {
            if (notificationSource)
                notificationSource.clearHistory()
            else
                clearedEntryIds = clearedEntryIds.concat(historyEntries.map(entry => entry.id))
            selectedEntryId = ""
            historyButton.forceActiveFocus()
        } else if (clearHistoryButton.visible) {
            clearHistoryButton.forceActiveFocus()
        } else {
            historyButton.forceActiveFocus()
        }
    }

    function invokeNumber(index: int): bool {
        if (showingHistory) return false
        const entry = displayedEntries.find(item => item.id === (keyboardEntryId || selectedEntryId))
        const action = entry?.actions?.[index]
        if (!action) return false
        if (notificationSource) notificationSource.invoke(entry.id, action.key)
        else feedback = action.feedback ?? ""
        return true
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 8

        Keys.onEscapePressed: event => {
            event.accepted = panel.confirmingClearHistory
            if (event.accepted)
                panel.finishClearHistory(false)
        }

        Keys.onPressed: event => {
            if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9 && panel.invokeNumber(event.key - Qt.Key_1))
                event.accepted = true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            PanelTitle {
                objectName: "notificationsTitle"
                Layout.fillWidth: true
                title: panel.showingHistory ? qsTr("Histórico") : qsTr("Notificações")
                glyph: Icons.notifications
                fontFamily: panel.fontFamily
                iconFamily: panel.iconFamily
            }

            NotificationButton {
                id: quietButton

                objectName: "notificationsQuiet"
                visible: !panel.confirmingClearHistory
                text: ""
                glyph: Icons.notificationsOff
                iconFamily: panel.iconFamily
                Accessible.name: qsTr("Não perturbe")
                Layout.preferredWidth: 36
                fill: "transparent"
                checkable: true
                checked: panel.doNotDisturb
                selected: checked
                emphasizeSelection: true
                enabled: panel.fixtureEnabled || !!panel.notificationSource
                onClicked: {
                    if (panel.notificationSource)
                        panel.notificationSource.quiet = checked
                    else
                        panel.fixtureQuiet = checked
                    checked = Qt.binding(() => panel.doNotDisturb)
                }
            }
        }

        PanelScroll {
            id: scroll

            objectName: "notificationsScroll"
            visible: !panel.confirmingClearHistory
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: scroll.bodyHeight
            revealFocus: panel.opened

            body: ColumnLayout {
                spacing: ShellStyle.inlineGap

                Text {
                    visible: !panel.showingHistory && panel.displayedEntries.length > 0 && !panel.displayedEntries[0].bucket
                    text: qsTr("Recentes")
                    color: panel.secondary
                    font.family: panel.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                    font.weight: Font.DemiBold
                }

                Repeater {
                    model: entryRows

                    ColumnLayout {
                        id: row

                        required property int index
                        required property string entryId
                        readonly property var modelData: panel.displayedEntries.find(entry => entry.id === entryId) ?? ({})
                        readonly property bool expanded: panel.selectedEntryId === entryId

                        Layout.fillWidth: true
                        visible: !!modelData.id
                        spacing: ShellStyle.rowGap

                        Text {
                            Layout.fillWidth: true
                            Layout.topMargin: row.index > 0 ? 10 : 0
                            visible: !!row.modelData.bucket && (row.index === 0 ||
                                panel.displayedEntries[row.index - 1]?.bucket !== row.modelData.bucket)
                            text: row.modelData.bucket ?? ""
                            color: panel.secondary
                            font.family: panel.fontFamily
                            font.pixelSize: ShellStyle.captionSize
                            font.weight: Font.DemiBold
                        }

                        NotificationButton {
                            id: entryButton

                            objectName: "notificationEntry-" + row.modelData.id
                            Layout.fillWidth: true
                            implicitHeight: row.expanded ? 48 : row.modelData.progress >= 0 ? 80 : 64
                            leftPadding: 2 * ShellStyle.rowInset + panel.avatarSize
                            rightPadding: ShellStyle.rowInset
                            textPixelSize: ShellStyle.textSize
                            detailPixelSize: ShellStyle.captionSize
                            text: row.modelData.title ?? ""
                            detail: row.expanded ? "" : row.modelData.message ?? ""
                            trailing: row.modelData.time ?? ""
                            trailingColor: selected ? panel.foreground : panel.secondary
                            trailingPixelSize: ShellStyle.captionSize
                            fill: DesktopTheme.colors.tile
                            selected: row.expanded
                            emphasizeSelection: true
                            Accessible.description: [row.modelData.critical ? qsTr("Crítica") : "",
                                row.modelData.origin || row.modelData.appName, row.modelData.message,
                                row.modelData.time].filter(Boolean).join(". ")
                            Accessible.checkable: true
                            Accessible.checked: row.expanded
                            onActiveFocusChanged: if (activeFocus) panel.keyboardEntryId = row.modelData.id
                            Keys.onUpPressed: event => {
                                event.accepted = row.index > 0
                                if (event.accepted)
                                    panel.entryFocusRequested(row.index - 1)
                            }
                            Keys.onDownPressed: event => {
                                event.accepted = row.index + 1 < panel.displayedEntries.length
                                if (event.accepted)
                                    panel.entryFocusRequested(row.index + 1)
                            }
                            onClicked: {
                                panel.selectedEntryId = row.expanded ? "" : row.modelData.id
                                panel.feedback = ""
                            }

                            contentItem: Item {
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    spacing: ShellStyle.rowGap

                                    Text {
                                        width: parent.width
                                        text: entryButton.text
                                        textFormat: Text.PlainText
                                        font.family: panel.fontFamily
                                        font.pixelSize: ShellStyle.textSize
                                        font.weight: row.expanded ? Font.DemiBold : Font.Normal
                                        color: panel.foreground
                                        elide: Text.ElideRight
                                    }

                                    RowLayout {
                                        width: parent.width
                                        spacing: ShellStyle.inlineGap

                                        Text {
                                            Layout.fillWidth: true
                                            text: entryButton.detail
                                            textFormat: Text.PlainText
                                            font.family: panel.fontFamily
                                            font.pixelSize: ShellStyle.captionSize
                                            color: panel.secondary
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            text: entryButton.trailing
                                            textFormat: Text.PlainText
                                            font.family: panel.fontFamily
                                            font.pixelSize: ShellStyle.captionSize
                                            color: entryButton.trailingColor
                                            visible: text !== ""
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                objectName: "notificationCritical-" + row.modelData.id
                                anchors.fill: parent
                                color: "transparent"
                                border.width: 1
                                border.color: DesktopTheme.colors.error
                                visible: row.modelData.critical === true
                            }

                            NotificationAvatar {
                                objectName: "notificationAvatar-" + row.modelData.id
                                anchors.left: parent.left
                                anchors.leftMargin: ShellStyle.rowInset
                                anchors.verticalCenter: parent.verticalCenter
                                width: panel.avatarSize
                                height: width
                                fontFamily: panel.fontFamily
                                iconFamily: panel.iconFamily
                                imageSource: row.modelData.imageSource ?? ""
                                iconSource: row.modelData.iconSource ?? ""
                                initials: row.modelData.initials ?? ""
                                glyph: row.modelData.glyph ?? "\ue7f5"
                            }

                            Rectangle {
                                objectName: "notificationProgress-" + row.modelData.id
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.leftMargin: entryButton.leftPadding
                                anchors.rightMargin: entryButton.rightPadding
                                anchors.bottomMargin: 10
                                height: 4
                                visible: !row.expanded && row.modelData.progress >= 0
                                color: DesktopTheme.colors.divider
                                Rectangle {
                                    width: parent.width * Math.max(0, Math.min(100, row.modelData.progress ?? 0)) / 100
                                    height: parent.height
                                    color: panel.accent
                                }
                            }

                            Connections {
                                target: panel

                                function onEntryFocusRequested(index) {
                                    if (row.index === index)
                                        entryButton.forceActiveFocus()
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: details.implicitHeight + 16
                            visible: row.expanded
                            color: "transparent"

                            ColumnLayout {
                                id: details

                                anchors.fill: parent
                                anchors.margins: 8
                                spacing: 6

                                Text {
                                    Layout.fillWidth: true
                                    visible: !!(row.modelData.origin || row.modelData.appName)
                                    text: qsTr("Origem: %1").arg(row.modelData.origin || row.modelData.appName || "")
                                    textFormat: Text.PlainText
                                    color: panel.secondary
                                    font.family: panel.fontFamily
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: row.modelData.message
                                    color: panel.foreground
                                    font.family: panel.fontFamily
                                    font.pixelSize: 13
                                    textFormat: Text.PlainText
                                    wrapMode: Text.Wrap
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    visible: !panel.showingHistory && (!!row.modelData.code || !!row.modelData.link)

                                    NotificationButton {
                                        objectName: "notificationCopyCode-" + row.modelData.id
                                        visible: !!row.modelData.code
                                        text: qsTr("Copiar código")
                                        fill: DesktopTheme.colors.raised
                                        onClicked: {
                                            if (!panel.notificationSource?.copyCode(row.modelData.id))
                                                panel.feedback = qsTr("Não foi possível copiar o código.")
                                        }
                                    }
                                    NotificationButton {
                                        objectName: "notificationOpenLink-" + row.modelData.id
                                        visible: !!row.modelData.link
                                        text: qsTr("Abrir link")
                                        fill: DesktopTheme.colors.raised
                                        onClicked: {
                                            if (!panel.notificationSource?.openLink(row.modelData.id))
                                                panel.feedback = qsTr("Não foi possível abrir o link.")
                                        }
                                    }
                                    Item { Layout.fillWidth: true }
                                }

                                GridLayout {
                                    Layout.fillWidth: true
                                    columns: 2
                                    columnSpacing: ShellStyle.rowGap
                                    rowSpacing: ShellStyle.rowGap
                                    visible: !panel.showingHistory && !!row.modelData.id

                                    Repeater {
                                        model: row.modelData.actions

                                        NotificationButton {
                                            required property int index
                                            required property var modelData

                                            objectName: "notificationAction-" + row.modelData.id + "-" + index
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: modelData.label
                                            fill: DesktopTheme.colors.raised
                                            onClicked: {
                                                if (panel.notificationSource)
                                                    panel.notificationSource.invoke(row.modelData.id, modelData.key)
                                                else
                                                    panel.feedback = modelData.feedback
                                            }
                                        }
                                    }

                                    NotificationButton {
                                        objectName: "notificationArchive-" + row.modelData.id
                                        Layout.fillWidth: true
                                        text: qsTr("Arquivar")
                                        fill: "transparent"
                                        onClicked: panel.archiveEntry(row.modelData.id)
                                    }
                                }
                            }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    Layout.topMargin: 24
                    visible: panel.displayedEntries.length === 0 && panel.doNotDisturb && !panel.backendDisabled
                    text: "\ue7f6"
                    horizontalAlignment: Text.AlignHCenter
                    color: panel.secondary
                    font.family: panel.iconFamily
                    font.pixelSize: 28
                }

                Text {
                    objectName: "notificationsEmpty"
                    Layout.fillWidth: true
                    Layout.topMargin: 18
                    Layout.bottomMargin: 18
                    visible: panel.displayedEntries.length === 0
                    text: panel.backendDisabled ? qsTr("Notificações gerenciadas pela sessão")
                        : !panel.fixtureEnabled && !panel.notificationSource ? qsTr("Serviço de notificações indisponível")
                        : panel.showingHistory ? qsTr("Histórico vazio")
                        : panel.doNotDisturb ? qsTr("Tudo em silêncio") : qsTr("Nenhuma notificação recente")
                    horizontalAlignment: Text.AlignHCenter
                    color: panel.secondary
                    font.family: panel.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                    wrapMode: Text.Wrap
                }
            }
        }

        Text {
            objectName: "notificationsFeedback"
            Layout.fillWidth: true
            Layout.leftMargin: 8
            visible: !panel.confirmingClearHistory && panel.feedback !== ""
            text: panel.feedback
            color: panel.accent
            font.family: panel.fontFamily
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }

        Text {
            objectName: "notificationsStorageError"
            Layout.fillWidth: true
            visible: panel.notificationSource?.storeFailed ?? false
            text: qsTr("Não foi possível salvar o histórico.")
            color: DesktopTheme.colors.error
            font.family: panel.fontFamily
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            visible: !panel.confirmingClearHistory

            NotificationButton {
                objectName: "notificationsArchiveAll"
                text: qsTr("Arquivar todas")
                fill: "transparent"
                visible: !panel.showingHistory && panel.recentEntries.length > 0
                onClicked: panel.archiveAll()
            }

            NotificationButton {
                id: clearHistoryButton
                objectName: "notificationsClearHistory"
                text: qsTr("Limpar histórico")
                fill: "transparent"
                visible: panel.showingHistory && panel.historyEntries.length > 0
                onClicked: panel.requestClearHistory()
            }

            Item { Layout.fillWidth: true }

            NotificationButton {
                id: historyButton

                objectName: "notificationsHistory"
                text: panel.showingHistory ? qsTr("Recentes") : qsTr("Histórico")
                fill: "transparent"
                onClicked: {
                    panel.showingHistory = !panel.showingHistory
                    panel.selectedEntryId = ""
                    panel.feedback = ""
                    scroll.resetScroll()
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: panel.confirmingClearHistory
            spacing: ShellStyle.inlineGap

            Text {
                Layout.fillWidth: true
                text: qsTr("Limpar todo o histórico?")
                color: panel.foreground
                font.family: panel.fontFamily
                font.pixelSize: ShellStyle.textSize
                wrapMode: Text.Wrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: ShellStyle.inlineGap

                NotificationButton {
                    id: keepHistoryButton
                    objectName: "notificationsKeepHistory"
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    text: qsTr("Manter")
                    textAlignment: Text.AlignHCenter
                    Keys.onRightPressed: if (confirmClearButton.enabled) confirmClearButton.forceActiveFocus()
                    onClicked: panel.finishClearHistory(false)
                }

                NotificationButton {
                    id: confirmClearButton
                    objectName: "notificationsConfirmClearHistory"
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    enabled: panel.historyEntries.length > 0
                    text: qsTr("Limpar")
                    textColor: DesktopTheme.colors.error
                    textAlignment: Text.AlignHCenter
                    Keys.onLeftPressed: keepHistoryButton.forceActiveFocus()
                    onClicked: panel.finishClearHistory(true)
                }
            }
        }
    }

    component NotificationButton: RadioRow {
        fontFamily: panel.fontFamily
        iconFamily: panel.iconFamily
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
    }
}
