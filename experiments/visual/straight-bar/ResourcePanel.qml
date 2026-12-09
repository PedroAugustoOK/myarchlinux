pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    readonly property bool compact: height < 350
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color separator: DesktopTheme.colors.divider
    readonly property color accent: DesktopTheme.colors.accent
    readonly property var numberLocale: Qt.locale("pt_BR")
    readonly property var processes: [
        { name: "Chromium", pid: 2841, cpu: 8.2, ram: 1229, glyph: "\ue80b" },
        { name: "Hyprland", pid: 912, cpu: 3.1, ram: 180, glyph: "\ue30c" },
        { name: "Quickshell", pid: 1042, cpu: 1.8, ram: 96, glyph: "\uea22" },
        { name: "Kitty", pid: 1620, cpu: 0.4, ram: 72, glyph: "\uea35" },
        { name: "PipeWire", pid: 840, cpu: 0.2, ram: 24, glyph: "\ue050" }
    ]
    readonly property var filteredProcesses: {
        const query = search.text.trim().toLowerCase()
        const direction = descending ? -1 : 1
        return processes.filter(process => process.name.toLowerCase().includes(query)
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
    padding: compact ? 9 : 14
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        showingProcesses = false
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
    onFilteredProcessesChanged: resetSelection()
    onCompactChanged: {
        if (opened)
            showProcesses(showingProcesses)
    }

    function resetSelection() {
        processList.currentIndex = filteredProcesses.length ? 0 : -1
        processList.positionViewAtBeginning()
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

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.compact ? 4 : 10

        RowLayout {
            Layout.fillWidth: true

            Text {
                Layout.fillWidth: true
                text: qsTr("Monitor de recursos")
                color: panel.foreground
                font.family: panel.fontFamily
                font.weight: Font.Medium
                font.pixelSize: panel.compact ? 16 : 19
            }

            MetricLabel {
                text: qsTr("Dados de exemplo")
            }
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
                onClicked: panel.showProcesses(true)
                Keys.onReturnPressed: panel.showProcesses(true)
                Keys.onEnterPressed: panel.showProcesses(true)
            }
        }

        GridLayout {
            objectName: "resourceMetrics"
            Layout.fillWidth: true
            visible: !panel.compact || !panel.showingProcesses
            columns: 2
            columnSpacing: panel.compact ? 12 : 24
            rowSpacing: panel.compact ? 4 : 12

            ResourceMetric {
                title: "CPU"
                reading: history[history.length - 1] + "%"
                detail: "48 °C"
                history: [23, 31, 25, 36, 29, 20, 32, 50, 29, 24, 35, 24]
            }

            ResourceMetric {
                title: "GPU"
                reading: history[history.length - 1] + "%"
                detail: "42 °C"
                history: [16, 24, 19, 26, 42, 21, 27, 33, 26, 34, 23, 16]
            }

            ResourceMetric {
                title: "RAM"
                reading: qsTr("8,4 / 32 GiB")
                detail: "26%"
                fraction: 8.4 / 32
            }

            ResourceMetric {
                title: qsTr("Disco")
                reading: qsTr("186 / 512 GiB")
                detail: "36%"
                fraction: 186 / 512
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: panel.separator
            visible: !panel.compact || !panel.showingProcesses
        }

        RowLayout {
            objectName: "resourceNetwork"
            Layout.fillWidth: true
            visible: !panel.compact || !panel.showingProcesses
            spacing: panel.compact ? 5 : 8

            Text {
                text: "\ue63e"
                font.family: panel.iconFamily
                font.pixelSize: 17
                color: panel.accent
            }

            MetricLabel {
                Layout.fillWidth: true
                text: qsTr("Rede")
            }

            MetricLabel {
                text: qsTr("↓ 2,4 MiB/s")
                Accessible.name: qsTr("Download: 2,4 MiB/s")
                color: panel.foreground
            }

            MetricLabel {
                Layout.leftMargin: panel.compact ? 5 : 14
                text: qsTr("↑ 320 KiB/s")
                Accessible.name: qsTr("Upload: 320 KiB/s")
                color: panel.foreground
            }
        }

        Item {
            Layout.fillHeight: true
            visible: panel.compact && !panel.showingProcesses
        }

        ColumnLayout {
            objectName: "resourceProcessView"
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !panel.compact || panel.showingProcesses
            spacing: panel.compact ? 2 : 5

            TextField {
                id: search

                objectName: "resourceSearch"
                Layout.fillWidth: true
                implicitHeight: panel.compact ? 24 : 32
                leftPadding: 26
                placeholderText: qsTr("Buscar processo ou PID")
                placeholderTextColor: panel.secondary
                Accessible.name: placeholderText
                font.family: panel.fontFamily
                font.pixelSize: 13
                color: panel.foreground
                Keys.onUpPressed: panel.moveSelection(-1)
                Keys.onDownPressed: panel.moveSelection(1)

                background: Item {
                    Text {
                        x: 3
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\uef7a"
                        font.family: panel.iconFamily
                        font.pixelSize: 17
                        color: panel.accent
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: search.activeFocus ? 2 : 1
                        color: search.activeFocus ? panel.accent : panel.separator
                    }
                }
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
                    onCurrentIndexChanged: Qt.callLater(revealCurrentRow)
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
                        Accessible.name: qsTr("%1, PID %2, CPU %3, RAM %4").arg(modelData.name)
                            .arg(modelData.pid).arg(panel.formatPercent(modelData.cpu)).arg(panel.formatMemory(modelData.ram))
                        onClicked: {
                            processList.currentIndex = index
                            search.forceActiveFocus()
                        }

                        background: Rectangle {
                            color: processRow.selected ? DesktopTheme.colors.selected : processRow.hovered ? DesktopTheme.colors.tile : "transparent"

                        }

                        contentItem: RowLayout {
                            spacing: 6

                            Text {
                                text: processRow.modelData.glyph
                                color: processRow.selected ? panel.accent : panel.secondary
                                font.family: panel.iconFamily
                                font.pixelSize: panel.compact ? 13 : 17
                            }

                            MetricLabel {
                                Layout.fillWidth: true
                                text: processRow.modelData.name
                                color: panel.foreground
                                elide: Text.ElideRight
                            }
                            MetricLabel {
                                Layout.preferredWidth: panel.pidWidth
                                text: processRow.modelData.pid
                                horizontalAlignment: Text.AlignRight
                            }
                            MetricLabel {
                                Layout.preferredWidth: panel.cpuWidth
                                text: panel.formatPercent(processRow.modelData.cpu)
                                horizontalAlignment: Text.AlignRight
                            }
                            MetricLabel {
                                Layout.preferredWidth: panel.ramWidth
                                text: panel.formatMemory(processRow.modelData.ram)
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
        property real fraction: 0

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
                Layout.fillWidth: true
                text: metric.reading
                color: panel.foreground
                font.weight: Font.Medium
                font.pixelSize: panel.compact ? 13 : 26
            }
        }

        Canvas {
            Layout.fillWidth: true
            Layout.preferredHeight: panel.compact ? 13 : 32
            visible: metric.history.length > 0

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
            visible: metric.history.length === 0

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
            border.width: header.activeFocus ? 1 : 0
            border.color: panel.accent
        }
    }
}
