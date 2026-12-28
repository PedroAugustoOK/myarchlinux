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
    readonly property bool compact: height < 350 || width < 400
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color separator: DesktopTheme.colors.divider
    readonly property color accent: DesktopTheme.colors.accent
    readonly property var numberLocale: Qt.locale("pt_BR")
    property bool live: false
    property var snapshot: null
    property string liveError: ""
    property int selectedPid: -1
    readonly property var fixtureProcesses: [
        { name: "Chromium", pid: 2841, cpu: 8.2, ram: 1229, glyph: "\ue80b" },
        { name: "Hyprland", pid: 912, cpu: 3.1, ram: 180, glyph: "\ue30c" },
        { name: "Quickshell", pid: 1042, cpu: 1.8, ram: 96, glyph: "\uea22" },
        { name: "Kitty", pid: 1620, cpu: 0.4, ram: 72, glyph: "\uea35" },
        { name: "PipeWire", pid: 840, cpu: 0.2, ram: 24, glyph: "\ue050" }
    ]
    readonly property var processes: live ? (snapshot?.processes ?? []) : fixtureProcesses
    readonly property var filteredProcesses: {
        const query = searchable(search.text.trim())
        const direction = descending ? -1 : 1
        return processes.filter(process => !query || searchable(process.name).includes(query)
            || String(process.pid).includes(query)).sort((left, right) => {
            const order = sortKey === "name" ? left.name.localeCompare(right.name)
                : left[sortKey] - right[sortKey]
            return order * direction || left.pid - right.pid
        })
    }
    readonly property int pidWidth: compact ? 39 : 60
    readonly property int cpuWidth: compact ? 42 : 65
    readonly property int ramWidth: compact ? 57 : 80
    property bool showingProcesses: false
    property string sortKey: "cpu"
    property bool descending: true

    objectName: "resourcePanel"
    width: Math.min(488, parent.width - 16)
    height: Math.min(620, parent.height - 16)
    padding: compact ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        showingProcesses = false
        overviewScroll.resetScroll()
        search.clear()
        sortKey = "cpu"
        descending = true
        resetSelection()
    }
    onOpened: {
        if (compact)
            overviewButton.forceActiveFocus()
        else
            search.forceActiveFocus()
    }
    onFilteredProcessesChanged: {
        const index = filteredProcesses.findIndex(entry => entry.pid === selectedPid)
        processList.currentIndex = index >= 0 ? index : (filteredProcesses.length ? 0 : -1)
        syncSelectedPid()
    }
    onCompactChanged: {
        if (opened)
            showProcesses(showingProcesses)
    }

    function searchable(text: string): string {
        return text.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()
    }

    function resetSelection() {
        processList.currentIndex = filteredProcesses.length ? 0 : -1
        syncSelectedPid()
        processList.positionViewAtBeginning()
    }

    function syncSelectedPid() {
        const index = processList.currentIndex
        selectedPid = index >= 0 && index < filteredProcesses.length ? filteredProcesses[index].pid : -1
    }

    function showProcesses(show: bool) {
        showingProcesses = show
        if (show || !compact)
            search.forceActiveFocus()
        else
            overviewButton.forceActiveFocus()
    }

    function sortBy(key: string) {
        if (key === sortKey) {
            descending = !descending
        } else {
            sortKey = key
            descending = key === "cpu" || key === "ram"
        }
    }

    function moveSelection(offset: int) {
        if (filteredProcesses.length)
            processList.currentIndex = Math.max(0, Math.min(filteredProcesses.length - 1,
                processList.currentIndex + offset))
    }

    function metricValue(value): string {
        return value === null || value === undefined ? "—" : Math.round(value) + "%"
    }

    function temperature(value): string {
        return value === null || value === undefined ? "—" : Math.round(value) + " °C"
    }

    function usage(value): string {
        return !value?.total ? "—" : qsTr("%1 / %2 GiB")
            .arg((value.used / 1073741824).toLocaleString(numberLocale, "f", 1))
            .arg((value.total / 1073741824).toLocaleString(numberLocale, "f", 1))
    }

    function fraction(value): real { return value?.total ? Math.max(0, Math.min(1, value.used / value.total)) : 0 }

    function rate(value): string {
        if (value === null || value === undefined) return "—"
        return value >= 1048576 ? qsTr("%1 MiB/s").arg((value / 1048576).toLocaleString(numberLocale, "f", 1))
            : qsTr("%1 KiB/s").arg((value / 1024).toLocaleString(numberLocale, "f", 0))
    }

    function formatPercent(value: real): string {
        return value.toLocaleString(numberLocale, "f", 1) + "%"
    }

    function formatMemory(value: real): string {
        return value >= 1024 ? qsTr("%1 GiB").arg((value / 1024).toLocaleString(numberLocale, "f", 1))
            : qsTr("%1 MiB").arg(value)
    }

    Shortcut {
        sequence: "Ctrl+Tab"
        enabled: panel.visible && panel.compact
        onActivated: panel.showProcesses(!panel.showingProcesses)
    }

    Shortcut {
        sequence: "PgDown"
        enabled: panel.opened && overviewButton.activeFocus
        onActivated: overviewScroll.scrollBy(overviewScroll.height)
    }

    Shortcut {
        sequence: "PgUp"
        enabled: panel.opened && overviewButton.activeFocus
        onActivated: overviewScroll.scrollBy(-overviewScroll.height)
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.compact ? 4 : ShellStyle.sectionGap

        RowLayout {
            Layout.fillWidth: true

            PanelTitle {
                Layout.fillWidth: true
                title: qsTr("Monitor de recursos")
                glyph: Icons.resources
                fontFamily: panel.fontFamily
                iconFamily: panel.iconFamily
            }

            MetricLabel {
                text: panel.live ? (!panel.snapshot && !panel.liveError ? qsTr("Carregando…")
                    : (panel.snapshot?.processTotal ?? 0) > panel.processes.length
                        ? qsTr("%1 de %2 processos").arg(panel.processes.length).arg(panel.snapshot.processTotal) : "")
                    : panel.compact ? qsTr("Prévia") : qsTr("Dados de exemplo")
                visible: text !== "" && !panel.liveError
            }
        }

        MetricLabel {
            Layout.fillWidth: true
            visible: panel.liveError !== ""
            text: panel.liveError
            color: DesktopTheme.colors.error
            wrapMode: Text.Wrap
        }

        RowLayout {
            Layout.fillWidth: true
            visible: panel.compact
            spacing: 4

            RadioRow {
                id: overviewButton

                objectName: "resourceOverviewButton"
                Layout.fillWidth: true
                implicitHeight: 26
                fontFamily: panel.fontFamily
                text: qsTr("Visão geral")
                selected: !panel.showingProcesses
                emphasizeSelection: true
                onClicked: panel.showProcesses(false)
                Keys.onReturnPressed: panel.showProcesses(false)
                Keys.onEnterPressed: panel.showProcesses(false)
            }

            RadioRow {
                objectName: "resourceProcessesButton"
                Layout.fillWidth: true
                implicitHeight: 26
                fontFamily: panel.fontFamily
                text: qsTr("Processos")
                selected: panel.showingProcesses
                emphasizeSelection: true
                onClicked: panel.showProcesses(true)
                Keys.onReturnPressed: panel.showProcesses(true)
                Keys.onEnterPressed: panel.showProcesses(true)
            }
        }

        PanelScroll {
            id: overviewScroll

            objectName: "resourceOverviewScroll"
            Layout.fillWidth: true
            Layout.fillHeight: panel.compact
            Layout.minimumHeight: 0
            Layout.preferredHeight: bodyHeight
            visible: !panel.compact || !panel.showingProcesses
            body: ColumnLayout {
                spacing: panel.compact ? 4 : ShellStyle.sectionGap

                GridLayout {
                    objectName: "resourceMetrics"
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: panel.compact ? 12 : 24
                    rowSpacing: panel.compact ? 4 : 12

                    ResourceMetric {
                        title: "CPU"
                        reading: panel.live ? panel.metricValue(panel.snapshot?.cpu) : history[history.length - 1] + "%"
                        detail: panel.live ? panel.temperature(panel.snapshot?.cpuTemp) : "48 °C"
                        history: panel.live ? (panel.snapshot?.cpuHistory ?? []) : [23, 31, 25, 36, 29, 20, 32, 50, 29, 24, 35, 24]
                        graph: true
                    }

                    ResourceMetric {
                        title: "GPU"
                        reading: panel.live ? panel.metricValue(panel.snapshot?.gpu) : history[history.length - 1] + "%"
                        detail: panel.live ? panel.temperature(panel.snapshot?.gpuTemp) : "42 °C"
                        history: panel.live ? (panel.snapshot?.gpuHistory ?? []) : [16, 24, 19, 26, 42, 21, 27, 33, 26, 34, 23, 16]
                        graph: true
                    }

                    ResourceMetric {
                        title: "RAM"
                        reading: panel.live ? panel.usage(panel.snapshot?.memory) : qsTr("8,4 / 32 GiB")
                        detail: panel.live ? (panel.snapshot?.memory ? panel.metricValue(panel.fraction(panel.snapshot.memory) * 100) : "—") : "26%"
                        fraction: panel.live ? panel.fraction(panel.snapshot?.memory) : 8.4 / 32
                    }

                    ResourceMetric {
                        title: qsTr("Disco")
                        reading: panel.live ? panel.usage(panel.snapshot?.disk) : qsTr("186 / 512 GiB")
                        detail: panel.live ? (panel.snapshot?.disk ? panel.metricValue(panel.fraction(panel.snapshot.disk) * 100) : "—") : "36%"
                        fraction: panel.live ? panel.fraction(panel.snapshot?.disk) : 186 / 512
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: panel.separator
                }

                RowLayout {
                    objectName: "resourceNetwork"
                    Layout.fillWidth: true
                    spacing: panel.compact ? 5 : 8

                    Text {
                        text: "\ue63e"
                        font.family: panel.iconFamily
                        font.pixelSize: 15
                        color: panel.accent
                    }

                    MetricLabel {
                        Layout.fillWidth: true
                        text: qsTr("Rede")
                    }

                    MetricLabel {
                        text: panel.live ? "↓ " + panel.rate(panel.snapshot?.network?.down) : qsTr("↓ 2,4 MiB/s")
                        Accessible.name: qsTr("Download: %1").arg(text)
                        color: panel.foreground
                    }

                    MetricLabel {
                        Layout.leftMargin: panel.compact ? 5 : 14
                        text: panel.live ? "↑ " + panel.rate(panel.snapshot?.network?.up) : qsTr("↑ 320 KiB/s")
                        Accessible.name: qsTr("Upload: %1").arg(text)
                        color: panel.foreground
                    }
                }
            }
        }

        ColumnLayout {
            objectName: "resourceProcessView"
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !panel.compact || panel.showingProcesses
            spacing: panel.compact ? 2 : 5

            PanelSearch {
                id: search

                objectName: "resourceSearch"
                Layout.fillWidth: true
                implicitHeight: panel.compact ? ShellStyle.compactMenuRowHeight : ShellStyle.compactSearchHeight
                filled: true
                framed: true
                placeholderText: qsTr("Buscar processo ou PID")
                textFamily: panel.fontFamily
                iconFamily: panel.iconFamily
                Keys.onUpPressed: panel.moveSelection(-1)
                Keys.onDownPressed: panel.moveSelection(1)
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                spacing: 6

                SortColumn {
                    Layout.fillWidth: true
                    field: "name"
                    text: qsTr("Processo")
                }
                SortColumn {
                    Layout.preferredWidth: panel.pidWidth
                    field: "pid"
                    text: "PID"
                    rightAligned: true
                }
                SortColumn {
                    Layout.preferredWidth: panel.cpuWidth
                    field: "cpu"
                    text: "CPU"
                    rightAligned: true
                }
                SortColumn {
                    Layout.preferredWidth: panel.ramWidth
                    field: "ram"
                    text: "RAM"
                    rightAligned: true
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ListView {
                    id: processList

                    objectName: "resourceProcessList"
                    anchors.fill: parent
                    clip: true
                    model: panel.filteredProcesses
                    boundsBehavior: Flickable.StopAtBounds
                    onCurrentIndexChanged: {
                        panel.syncSelectedPid()
                        Qt.callLater(revealCurrentRow)
                    }
                    onHeightChanged: Qt.callLater(revealCurrentRow)
                    ScrollBar.vertical: ScrollBar {}

                    function revealCurrentRow() {
                        if (currentIndex >= 0 && visible) {
                            forceLayout()
                            positionViewAtIndex(currentIndex, ListView.Contain)
                        }
                    }

                    delegate: ItemDelegate {
                        id: processRow

                        required property int index
                        required property var modelData
                        readonly property bool selected: processList.currentIndex === index

                        width: processList.width
                        height: panel.compact ? 24 : 38
                        leftPadding: 8
                        rightPadding: 8
                        focusPolicy: Qt.NoFocus
                        Accessible.checkable: true
                        Accessible.checked: selected
                        Accessible.name: qsTr("%1, PID %2, CPU %3, RAM %4").arg(modelData.name)
                            .arg(modelData.pid).arg(panel.formatPercent(modelData.cpu)).arg(panel.formatMemory(modelData.ram))
                        onClicked: {
                            processList.currentIndex = index
                            search.forceActiveFocus()
                        }

                        background: Rectangle {
                            color: processRow.selected ? DesktopTheme.colors.selected : processRow.hovered ? DesktopTheme.colors.tile : "transparent"

                            Rectangle {
                                anchors.left: parent.left
                                anchors.leftMargin: ShellStyle.rowGap
                                anchors.verticalCenter: parent.verticalCenter
                                width: ShellStyle.focusStroke
                                height: parent.height / 2
                                color: panel.accent
                                visible: processRow.selected
                            }
                        }

                        contentItem: RowLayout {
                            spacing: 6

                            Text {
                                text: processRow.modelData.glyph
                                color: processRow.selected ? panel.accent : panel.secondary
                                font.family: panel.iconFamily
                                font.pixelSize: panel.compact ? 13 : 14
                            }

                            MetricLabel {
                                objectName: "resourceProcessName"
                                Layout.fillWidth: true
                                text: processRow.modelData.name
                                color: panel.foreground
                                elide: Text.ElideRight
                            }
                            MetricLabel {
                                Layout.preferredWidth: panel.pidWidth
                                text: processRow.modelData.pid
                                color: processRow.selected ? panel.foreground : panel.secondary
                                horizontalAlignment: Text.AlignRight
                            }
                            MetricLabel {
                                Layout.preferredWidth: panel.cpuWidth
                                text: panel.formatPercent(processRow.modelData.cpu)
                                color: processRow.selected ? panel.foreground : panel.secondary
                                horizontalAlignment: Text.AlignRight
                            }
                            MetricLabel {
                                Layout.preferredWidth: panel.ramWidth
                                text: panel.formatMemory(processRow.modelData.ram)
                                color: processRow.selected ? panel.foreground : panel.secondary
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }
                }

                MetricLabel {
                    objectName: "resourceEmpty"
                    anchors.centerIn: parent
                    visible: processList.count === 0
                    text: qsTr("Nenhum processo encontrado")
                }
            }
        }
    }

    component MetricLabel: Text {
        textFormat: Text.PlainText
        color: panel.secondary
        font.family: panel.fontFamily
        font.pixelSize: panel.compact ? 11 : 14
    }

    component ResourceMetric: ColumnLayout {
        id: metric

        required property string title
        required property string reading
        required property string detail
        property var history: []
        property bool graph: false
        property real fraction: 0
        onHistoryChanged: chart.requestPaint()
        objectName: "resourceMetric-" + title

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        spacing: panel.compact ? 1 : 3

        RowLayout {
            Layout.fillWidth: true
            MetricLabel { Layout.fillWidth: true; text: metric.title }
            MetricLabel { text: metric.detail }
        }

        RowLayout {
            Layout.fillWidth: true
            MetricLabel {
                objectName: "resourceMetricReading"
                Layout.fillWidth: true
                text: metric.reading
                color: panel.foreground
                font.weight: Font.Medium
                font.pixelSize: panel.compact ? 13 : 22
            }
        }

        Canvas {
            id: chart
            Layout.fillWidth: true
            Layout.preferredHeight: panel.compact ? 13 : 32
            visible: metric.graph
            Connections {
                target: panel
                function onAccentChanged() { chart.requestPaint() }
            }

            onPaint: {
                const context = getContext("2d")
                const samples = metric.history
                context.clearRect(0, 0, width, height)
                if (samples.length < 2)
                    return
                context.beginPath()
                for (let index = 0; index < samples.length; index++) {
                    const x = 1 + index * (width - 2) / (samples.length - 1)
                    const y = height - 1 - samples[index] * (height - 2) / 100
                    if (index === 0)
                        context.moveTo(x, y)
                    else
                        context.lineTo(x, y)
                }
                context.lineWidth = 1.5
                context.strokeStyle = panel.accent
                context.stroke()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: panel.compact ? 3 : 5
            color: DesktopTheme.colors.divider
            visible: !metric.graph

            Rectangle {
                width: parent.width * metric.fraction
                height: parent.height
                color: panel.accent
            }
        }
    }

    component SortColumn: Button {
        id: header

        required property string field
        property bool rightAligned: false
        readonly property bool sorted: panel.sortKey === field

        objectName: "resourceSort-" + field
        implicitHeight: panel.compact ? 19 : 24
        padding: 0
        Accessible.name: sorted ? qsTr("%1, ordem %2").arg(text)
            .arg(panel.descending ? qsTr("decrescente") : qsTr("crescente")) : text
        onClicked: panel.sortBy(field)
        Keys.onReturnPressed: panel.sortBy(field)
        Keys.onEnterPressed: panel.sortBy(field)

        contentItem: Text {
            text: header.text + (header.sorted ? (panel.descending ? " ↓" : " ↑") : "")
            color: header.sorted ? panel.accent : panel.secondary
            font.family: panel.fontFamily
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: header.rightAligned ? Text.AlignRight : Text.AlignLeft
        }

        background: Rectangle {
            color: header.hovered ? DesktopTheme.colors.tile : "transparent"
            border.width: header.activeFocus ? ShellStyle.focusStroke : 0
            border.color: panel.accent
        }
    }
}
