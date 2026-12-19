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
    property var monitorStatus: null
    property var backlight: null
    property bool liveScaleEnabled: false
    property bool scaleChanging: false
    property string scaleMessage: ""
    signal scaleRequested(string output, real scale)
    readonly property bool isPreview: monitorStatus === null
    readonly property int preferredWidth: 320
    readonly property bool compact: width < preferredWidth
    readonly property int bodyGap: 9
    readonly property int brightnessHeight: 48
    readonly property int settingHeight: 44
    readonly property int settingsGap: 4
    readonly property int tileWidth: 128
    readonly property int tilePadding: 4
    readonly property int tileGap: 8
    readonly property int screenTileHeight: 70
    readonly property int displayLabelHeight: Math.ceil(monitorCaption.lineSpacing * 2)
    readonly property int tileHeight: screenTileHeight + displayLabelHeight + ShellStyle.focusStroke
        + 2 * (tileGap + tilePadding)
    readonly property int diagramColumns: Math.max(1, Math.min(displays.length,
        Math.floor((availableWidth - 12 + tileGap) / (tileWidth + tileGap))))
    readonly property int diagramRows: Math.ceil(displays.length / diagramColumns)
    readonly property int diagramHeight: Math.max(150, diagramRows * tileHeight
        + Math.max(0, diagramRows - 1) * tileGap + 20)
    readonly property bool showBacklightError: !isPreview && internalDisplay
        && (!backlightMapped || !!backlight?.lastError)
    // Hidden Qt layouts may still report the previous output's body size.
    readonly property int liveBodyHeight: diagramHeight + 1 + 4 * settingHeight + 3 * settingsGap
        + 2 * bodyGap + (internalDisplay ? brightnessHeight + bodyGap : 0)
    readonly property int preferredHeight: Math.ceil(padding * 2 + Math.max(32, header.implicitHeight) + 12
        + (display ? (isPreview || showBacklightError || scaleMessage !== "" ? scroll.bodyHeight : liveBodyHeight)
            : emptyState.implicitHeight))
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property color tile: DesktopTheme.colors.tile
    readonly property color pendingColor: DesktopTheme.colors.warning
    readonly property var sampleDisplays: [
        { name: "Monitor principal Demo", port: "DP-1", resolutions: ["2560 × 1440", "1920 × 1080"],
            rates: [["165 Hz", "120 Hz", "60 Hz"], ["120 Hz", "60 Hz"]] },
        { name: "Monitor auxiliar Demo", port: "HDMI-A-1", resolutions: ["1920 × 1080", "1280 × 720"],
            rates: [["75 Hz", "60 Hz"], ["60 Hz"]] }
    ]

    readonly property var displays: isPreview ? sampleDisplays : monitorStatus.map(output => ({
        name: output.description || output.name,
        port: output.name,
        resolutions: [qsTr("%1 × %2 px").arg(output.width).arg(output.height)],
        rates: [[output.refreshRate > 0 ? qsTr("%1 Hz").arg(Number(output.refreshRate.toFixed(2))) : "—"]],
        orientations: output.transform >= 0 && output.transform < orientationLabels.length
            ? [orientationLabels[output.transform]] : ["—"],
        focused: output.focused,
        scale: output.scale,
        scales: Array.from(new Set([output.scale, ...scaleChoices(output)])).sort((a, b) => a - b)
    }))
    readonly property var orientationLabels: [
        qsTr("Paisagem"), qsTr("Retrato"), qsTr("Paisagem invertida"), qsTr("Retrato invertido"),
        qsTr("Paisagem espelhada"), qsTr("Retrato espelhado"),
        qsTr("Paisagem invertida e espelhada"), qsTr("Retrato invertido e espelhado")
    ]
    property string selectedOutput: ""
    property string pendingOutput: ""
    property real pendingScale: 0

    property int previewIndex: 0
    readonly property int selectedDisplay: {
        if (isPreview)
            return previewIndex
        const selected = displays.findIndex(output => output.port === selectedOutput)
        if (selected >= 0)
            return selected
        return Math.max(0, displays.findIndex(output => output.focused))
    }
    property var applied: [
        { brightness: 75, resolution: 0, refresh: 0, scale: 0, orientation: 0 },
        { brightness: 65, resolution: 0, refresh: 0, scale: 0, orientation: 0 }
    ]
    property var drafts: applied.map(settings => Object.assign({}, settings))
    readonly property var display: displays[selectedDisplay] ?? null
    readonly property bool internalDisplay: !!display && /^(eDP|LVDS|DSI)-/i.test(display.port)
    // The backlight backend selects a system device, not an output-specific one.
    readonly property bool backlightMapped: internalDisplay
        && displays.filter(output => /^(eDP|LVDS|DSI)-/i.test(output.port)).length === 1
    readonly property var liveScales: display?.scales ?? []
    readonly property real liveScale: pendingOutput && display?.port === pendingOutput ? pendingScale : (display?.scale ?? 1)
    readonly property var draft: isPreview ? drafts[selectedDisplay] : {
        resolution: 0, refresh: 0, scale: liveScales.indexOf(liveScale), orientation: 0
    }
    readonly property bool pending: hasChanges(selectedDisplay)
    property bool identifying: false
    signal displayFocusRequested(int index)

    ListModel { id: outputRows }
    Component.onCompleted: syncOutputs()

    objectName: "monitorPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: compact ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    closePolicy: Popup.CloseOnEscape

    onOpened: {
        scroll.resetScroll()
        displayFocusRequested(selectedDisplay)
        if (!isPreview && backlightMapped)
            backlight?.refresh()
    }
    onClosed: {
        identifying = false
        pendingOutput = ""
    }
    onDisplaysChanged: {
        if (pendingOutput && !displays.some(output => output.port === pendingOutput && output.scales?.includes(pendingScale)))
            pendingOutput = ""
        syncOutputs()
    }

    function syncOutputs(): void {
        const ports = displays.map(output => output.port)
        for (let index = 0; index < ports.length; ++index) {
            let previous = index
            while (previous < outputRows.count && outputRows.get(previous).outputPort !== ports[index])
                previous++
            if (previous === outputRows.count)
                outputRows.insert(index, { outputPort: ports[index] })
            else if (previous !== index)
                outputRows.move(previous, index, 1)
        }
        if (outputRows.count > ports.length)
            outputRows.remove(ports.length, outputRows.count - ports.length)
    }

    function selectDisplay(index: int) {
        if (index < 0 || index >= displays.length)
            return
        if (isPreview)
            previewIndex = index
        else
            selectedOutput = displays[index].port
        displayFocusRequested(index)
        if (!isPreview && backlightMapped)
            backlight?.refresh()
    }

    function hasChanges(index: int): bool {
        if (!isPreview) {
            const output = displays[index]
            return !!output && pendingOutput === output.port && Math.abs(output.scale - pendingScale) >= 0.001
        }
        const settings = drafts[index]
        return Object.keys(settings).some(key => settings[key] !== applied[index][key])
    }

    function changeScale(index: int) {
        if (isPreview) {
            edit({ scale: index })
        } else if (liveScaleEnabled && !scaleChanging && index >= 0 && index < liveScales.length) {
            pendingOutput = display.port
            pendingScale = liveScales[index]
        }
    }

    function edit(changes: var) {
        const updated = drafts.slice()
        updated[selectedDisplay] = Object.assign({}, draft, changes)
        drafts = updated
    }

    function changeResolution(index: int) {
        const currentRate = display.rates[draft.resolution][draft.refresh]
        const supportedIndex = display.rates[index].indexOf(currentRate)
        edit({ resolution: index, refresh: Math.max(0, supportedIndex) })
    }

    function applyDraft() {
        if (!isPreview) {
            if (pending && liveScaleEnabled && !scaleChanging) {
                const output = pendingOutput
                const scale = pendingScale
                pendingOutput = ""
                scaleRequested(output, scale)
            }
            return
        }
        const updated = applied.slice()
        updated[selectedDisplay] = Object.assign({}, draft)
        applied = updated
    }

    function revertDraft() {
        if (isPreview)
            edit(applied[selectedDisplay])
        else
            pendingOutput = ""
    }

    function scaleChoices(output: var): var {
        return [1, 1.25, 1.5, 2].filter(scale =>
            Math.abs(output.width / scale - Math.round(output.width / scale)) < 0.01
            && Math.abs(output.height / scale - Math.round(output.height / scale)) < 0.01)
    }

    background: PanelFrame {}

    FontMetrics {
        id: monitorCaption
        font.family: panel.fontFamily
        font.pixelSize: ShellStyle.captionSize
    }

    contentItem: ColumnLayout {
        spacing: ShellStyle.sectionGap

        RowLayout {
            id: header
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            spacing: ShellStyle.inlineGap

            PanelTitle {
                objectName: "monitorTitle"
                Layout.fillWidth: true
                title: qsTr("Monitores")
                glyph: panel.compact && actions.visible ? "" : Icons.monitor
                fontFamily: panel.fontFamily
                iconFamily: panel.iconFamily
            }

            RowLayout {
                id: actions
                objectName: "monitorActions"
                spacing: ShellStyle.rowGap
                visible: panel.pending || opacity > 0
                enabled: panel.pending
                opacity: panel.pending ? 1 : 0
                Behavior on opacity {
                    enabled: panel.opened && ShellStyle.animationsEnabled
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }

                MonitorButton {
                    objectName: "monitorRevert"
                    Layout.preferredWidth: 82
                    text: qsTr("Descartar")
                    textPixelSize: ShellStyle.captionSize
                    leftPadding: 4
                    rightPadding: 4
                    fill: "transparent"
                    textAlignment: Text.AlignHCenter
                    onClicked: {
                        panel.revertDraft()
                        panel.displayFocusRequested(panel.selectedDisplay)
                    }
                }

                MonitorButton {
                    id: applyButton
                    objectName: "monitorApply"
                    Layout.preferredWidth: 70
                    text: qsTr("Aplicar")
                    textPixelSize: ShellStyle.captionSize
                    leftPadding: 4
                    rightPadding: 4
                    textAlignment: Text.AlignHCenter
                    textColor: enabled ? DesktopTheme.colors.frame : panel.secondary
                    enabled: panel.pending && (panel.isPreview || (panel.liveScaleEnabled && !panel.scaleChanging))
                    background: Rectangle {
                        color: applyButton.enabled ? panel.accent : panel.tile
                        border.color: DesktopTheme.colors.frame
                        border.width: applyButton.activeFocus ? ShellStyle.focusStroke : 0
                    }
                    onClicked: {
                        panel.applyDraft()
                        panel.displayFocusRequested(panel.selectedDisplay)
                    }
                }
            }
        }

        Rectangle {
            id: emptyState
            objectName: "monitorUnavailable"
            Layout.fillWidth: true
            implicitHeight: 42
            color: panel.tile
            visible: !panel.display

            StatusLabel {
                anchors.centerIn: parent
                width: parent.width - 2 * ShellStyle.rowInset
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("Nenhuma saída disponível.")
            }
        }

        PanelScroll {
            id: scroll

            objectName: "monitorScroll"
            visible: panel.display !== null
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealFocus: panel.opened

            body: ColumnLayout {
                spacing: panel.bodyGap

                Rectangle {
                    objectName: "monitorDiagramBackground"
                    Layout.fillWidth: true
                    implicitHeight: panel.diagramHeight
                    color: panel.tile

                    Flow {
                        id: diagram
                        width: panel.diagramColumns * (panel.tileWidth + spacing) - spacing
                        height: panel.diagramRows * (panel.tileHeight + spacing) - spacing
                        anchors.centerIn: parent
                        spacing: panel.tileGap

                        Repeater {
                            model: outputRows

                            Button {
                                id: screenTile

                                required property int index
                                required property string outputPort
                                readonly property var output: panel.displays.find(entry => entry.port === outputPort)
                                readonly property bool selected: panel.selectedDisplay === index
                                readonly property bool hasDraft: panel.hasChanges(index)

                                objectName: "monitorDisplay" + index
                                implicitWidth: panel.tileWidth
                                implicitHeight: panel.tileHeight
                                padding: panel.tilePadding
                                Accessible.name: qsTr("Monitor %1, %2").arg(index + 1).arg(outputPort)
                                Accessible.description: hasDraft ? qsTr("Alterações pendentes") : ""
                                Accessible.checkable: true
                                Accessible.checked: selected
                                onClicked: panel.selectDisplay(index)
                                Keys.onLeftPressed: panel.selectDisplay(index - 1)
                                Keys.onRightPressed: panel.selectDisplay(index + 1)
                                Keys.onUpPressed: panel.selectDisplay(index - panel.diagramColumns)
                                Keys.onDownPressed: panel.selectDisplay(index + panel.diagramColumns)
                                Keys.onEnterPressed: panel.selectDisplay(index)
                                Keys.onReturnPressed: panel.selectDisplay(index)

                                Connections {
                                    target: panel
                                    function onDisplayFocusRequested(index) {
                                        if (screenTile.index === index && screenTile.visible)
                                            screenTile.forceActiveFocus()
                                    }
                                }

                                background: Rectangle {
                                    color: screenTile.selected ? DesktopTheme.colors.selected
                                        : screenTile.hovered ? DesktopTheme.colors.raised : "transparent"
                                    radius: ShellStyle.controlRadius
                                    border.color: ShellStyle.menuFocusInk
                                    border.width: screenTile.activeFocus ? ShellStyle.focusStroke : 0
                                }

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 10
                                    width: 6
                                    height: 6
                                    color: panel.pendingColor
                                    visible: screenTile.hasDraft
                                }

                                contentItem: ColumnLayout {
                                    spacing: panel.tileGap

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: panel.screenTileHeight
                                        color: DesktopTheme.colors.frame
                                        opacity: 1
                                        border.width: 2
                                        border.color: screenTile.selected || panel.identifying
                                            ? panel.accent : DesktopTheme.colors.border

                                        Text {
                                            anchors.centerIn: parent
                                            text: String(screenTile.index + 1)
                                            font.family: panel.fontFamily
                                            font.pixelSize: panel.identifying ? 20 : 18
                                            color: panel.foreground
                                        }
                                    }
                                    Rectangle {
                                        objectName: "monitorSelectionMark"
                                        Layout.alignment: Qt.AlignHCenter
                                        implicitWidth: 14
                                        implicitHeight: ShellStyle.focusStroke
                                        color: panel.accent
                                        opacity: screenTile.selected ? 1 : 0
                                    }
                                    StatusLabel {
                                        objectName: "monitorDisplayName" + screenTile.index
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignHCenter
                                        Layout.preferredHeight: panel.displayLabelHeight
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        text: screenTile.output?.name || screenTile.outputPort
                                        textFormat: Text.PlainText
                                        color: screenTile.selected ? panel.foreground : panel.secondary
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: panel.brightnessHeight
                    spacing: 10
                    visible: panel.isPreview || panel.internalDisplay

                    Text {
                        text: "\ue518"
                        font.family: panel.iconFamily
                        font.pixelSize: 17
                        color: panel.secondary
                    }
                    PanelLevel {
                        id: brightnessControl
                        objectName: "monitorBrightness"
                        fontFamily: panel.fontFamily
                        Accessible.name: qsTr("Brilho")
                        square: true
                        enabled: panel.isPreview || (panel.backlightMapped && (panel.backlight?.percent ?? -1) >= 0)
                        value: panel.isPreview ? panel.draft.brightness ?? 0 : Math.max(0, panel.backlight?.percent ?? 0)
                        onMoved: {
                            if (panel.isPreview)
                                panel.edit({ brightness: value })
                            else
                                panel.backlight?.setAbsolute(value)
                        }
                    }
                }

                Connections {
                    target: panel.backlight
                    ignoreUnknownSignals: true
                    function onLastErrorChanged() {
                        if (panel.backlight?.lastError)
                            brightnessControl.value = Qt.binding(() => Math.max(0, panel.backlight?.percent ?? 0))
                    }
                }

                StatusLabel {
                    objectName: "monitorBacklightError"
                    Layout.fillWidth: true
                    visible: panel.showBacklightError
                    text: panel.backlightMapped ? qsTr("Não foi possível ajustar o brilho.")
                        : qsTr("Brilho indisponível para múltiplas telas internas.")
                    wrapMode: Text.WordWrap
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: DesktopTheme.colors.divider
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: panel.settingsGap

                    Setting {
                        label: qsTr("Resolução")
                        objectName: "monitorResolution"
                        enabled: panel.isPreview
                        model: panel.display?.resolutions ?? []
                        currentIndex: panel.draft.resolution
                        onActivated: index => panel.changeResolution(index)
                    }
                    Setting {
                        label: qsTr("Taxa")
                        objectName: "monitorRefresh"
                        enabled: panel.isPreview
                        model: panel.display?.rates[panel.draft.resolution] ?? []
                        currentIndex: panel.draft.refresh
                        onActivated: index => panel.edit({ refresh: index })
                    }
                    Setting {
                        label: qsTr("Escala")
                        objectName: "monitorScale"
                        enabled: panel.isPreview || (panel.liveScaleEnabled && !panel.scaleChanging && panel.liveScales.length > 1)
                        model: panel.isPreview ? ["100%", "125%", "150%", "200%"]
                            : panel.liveScales.map(scale => qsTr("%1%").arg(Math.round(scale * 100)))
                        currentIndex: panel.draft.scale
                        onActivated: index => panel.changeScale(index)
                    }
                    Setting {
                        label: qsTr("Orientação")
                        objectName: "monitorOrientation"
                        enabled: panel.isPreview
                        model: panel.isPreview ? panel.orientationLabels.slice(0, 4) : (panel.display?.orientations ?? [])
                        currentIndex: panel.draft.orientation
                        onActivated: index => panel.edit({ orientation: index })
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: panel.isPreview
                    spacing: 6

                    MonitorButton {
                        id: identify
                        objectName: "monitorIdentify"
                        visible: panel.isPreview
                        Layout.fillWidth: true
                        text: panel.identifying ? qsTr("Ocultar números") : qsTr("Identificar")
                        selected: panel.identifying
                    emphasizeSelection: true
                        checkable: true
                        checked: panel.identifying
                        onClicked: panel.identifying = checked
                    }

                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: panel.scaleMessage !== ""
                    spacing: 6

                    StatusLabel {
                        objectName: "monitorChangeStatus"
                        Layout.fillWidth: true
                        text: panel.scaleMessage
                        color: panel.accent
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }

    component MonitorButton: RadioRow {
        fontFamily: panel.fontFamily
        Keys.onEnterPressed: click()
        Keys.onReturnPressed: click()
    }

    component StatusLabel: Text {
        textFormat: Text.PlainText
        color: panel.secondary
        font.family: panel.fontFamily
        font.pixelSize: ShellStyle.captionSize
    }

    component Setting: RowLayout {
        id: setting

        required property string label
        property alias model: picker.model
        property alias currentIndex: picker.currentIndex
        signal activated(int index)

        Layout.fillWidth: true
        Layout.preferredHeight: panel.settingHeight

        Text {
            Layout.fillWidth: true
            text: setting.label
            color: panel.secondary
            font.family: panel.fontFamily
            font.pixelSize: ShellStyle.textSize
            Layout.preferredHeight: panel.settingHeight
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        PanelPicker {
            id: picker

            objectName: setting.objectName + "Picker"
            Layout.fillWidth: false
            Layout.preferredWidth: panel.compact ? 158 : 170
            filled: setting.enabled
            markSelection: true
            underline: false
            alignRight: true
            fontFamily: panel.fontFamily
            Accessible.name: setting.label
            Accessible.description: setting.enabled ? "" : qsTr("Somente leitura nesta sessão")
            onActivated: index => setting.activated(index)
        }
    }
}
