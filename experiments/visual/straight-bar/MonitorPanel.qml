pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    property var monitorStatus: null
    property bool liveScaleEnabled: false
    property bool scaleChanging: false
    property string scaleMessage: ""
    signal scaleRequested(string output, real scale)
    readonly property bool isPreview: monitorStatus === null
    readonly property int preferredHeight: Math.ceil(padding * 2 + header.implicitHeight + 12
        + (display ? scroll.bodyHeight : emptyState.implicitHeight))
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property color tile: DesktopTheme.colors.tile
    readonly property color pendingColor: "#e5c89d"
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
    readonly property var liveScales: display?.scales ?? []
    readonly property real liveScale: pendingOutput && display?.port === pendingOutput ? pendingScale : (display?.scale ?? 1)
    readonly property var draft: isPreview ? drafts[selectedDisplay] : {
        resolution: 0, refresh: 0, scale: liveScales.indexOf(liveScale), orientation: 0
    }
    readonly property bool pending: hasChanges(selectedDisplay)
    property bool identifying: false
    property string message: ""
    signal displayFocusRequested(int index)

    objectName: "monitorPanel"
    width: Math.min(384, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape

    onOpened: {
        scroll.resetScroll()
        displayFocusRequested(selectedDisplay)
    }
    onClosed: {
        identifying = false
        message = ""
        pendingOutput = ""
    }
    onDisplaysChanged: {
        if (pendingOutput && !displays.some(output => output.port === pendingOutput && output.scales?.includes(pendingScale)))
            pendingOutput = ""
    }

    function selectDisplay(index: int) {
        if (index < 0 || index >= displays.length)
            return
        if (isPreview)
            previewIndex = index
        else
            selectedOutput = displays[index].port
        message = ""
        displayFocusRequested(index)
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
        message = ""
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
        message = qsTr("Alterações aplicadas à prévia")
    }

    function revertDraft() {
        if (isPreview)
            edit(applied[selectedDisplay])
        else
            pendingOutput = ""
        message = qsTr("Alterações descartadas")
    }

    function scaleChoices(output: var): var {
        return [1, 1.25, 1.5, 2].filter(scale =>
            Math.abs(output.width / scale - Math.round(output.width / scale)) < 0.01
            && Math.abs(output.height / scale - Math.round(output.height / scale)) < 0.01)
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 12

        RowLayout {
            id: header
            spacing: 10

            Rectangle {
                implicitWidth: 34
                implicitHeight: 34
                color: DesktopTheme.colors.raised

                Text {
                    anchors.centerIn: parent
                    text: "\uef5b"
                    color: panel.accent
                    font.family: panel.iconFamily
                    font.pixelSize: 22
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: qsTr("Monitores")
                    font.family: panel.fontFamily
                    font.weight: Font.Medium
                    font.pixelSize: 20
                    color: panel.foreground
                }
                StatusLabel {
                    text: panel.isPreview ? qsTr("Prévia · %1 monitores").arg(panel.displays.length)
                        : panel.liveScaleEnabled ? qsTr("Hyprland · Escala da sessão") : qsTr("Hyprland · Somente leitura")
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
                spacing: 9

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.max(78, diagram.implicitHeight + 12)
                    color: panel.tile

                    Flow {
                        id: diagram
                        readonly property int columns: Math.max(1, Math.min(panel.displays.length,
                            Math.floor((parent.width - 12 + spacing) / 98)))
                        width: panel.isPreview ? 206 : columns * 98 - spacing
                        anchors.centerIn: parent
                        spacing: 8

                        Repeater {
                            model: panel.displays

                            Button {
                                id: screenTile

                                required property int index
                                required property var modelData
                                readonly property bool selected: panel.selectedDisplay === index
                                readonly property bool hasDraft: panel.hasChanges(index)

                                objectName: "monitorDisplay" + index
                                implicitWidth: panel.isPreview && index === 0 ? 108 : 90
                                implicitHeight: panel.isPreview && index !== 0 ? 47 : 51
                                padding: 4
                                Accessible.name: qsTr("Monitor %1, %2").arg(index + 1).arg(modelData.port)
                                Accessible.description: hasDraft ? qsTr("Alterações pendentes") : ""
                                Accessible.checkable: true
                                Accessible.checked: selected
                                onClicked: panel.selectDisplay(index)
                                Keys.onLeftPressed: panel.selectDisplay(index - 1)
                                Keys.onRightPressed: panel.selectDisplay(index + 1)
                                Keys.onUpPressed: panel.selectDisplay(index - diagram.columns)
                                Keys.onDownPressed: panel.selectDisplay(index + diagram.columns)

                                Connections {
                                    target: panel
                                    function onDisplayFocusRequested(index) {
                                        if (screenTile.index === index && screenTile.visible)
                                            screenTile.forceActiveFocus()
                                    }
                                }

                                background: Rectangle {
                                    border.width: screenTile.activeFocus || panel.identifying ? 2 : 1
                                    border.color: screenTile.activeFocus ? panel.foreground
                                        : screenTile.selected || panel.identifying ? panel.accent : DesktopTheme.colors.border
                                    color: screenTile.selected || screenTile.hovered ? DesktopTheme.colors.raised : DesktopTheme.colors.tile
                                }

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 6
                                    width: 6
                                    height: 6
                                    color: panel.pendingColor
                                    visible: screenTile.hasDraft
                                }

                                contentItem: ColumnLayout {
                                    spacing: 1

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: String(screenTile.index + 1)
                                        font.family: panel.fontFamily
                                        font.weight: Font.Medium
                                        font.pixelSize: panel.identifying ? 18 : 13
                                        color: panel.foreground
                                    }
                                    StatusLabel {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: screenTile.modelData.port
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 47
                    color: DesktopTheme.colors.selected

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 9
                        anchors.rightMargin: 9
                        spacing: 9

                        Text {
                            text: "\uef5b"
                            font.family: panel.iconFamily
                            font.pixelSize: 20
                            color: panel.accent
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                Layout.fillWidth: true
                                text: panel.display?.name ?? ""
                                font.family: panel.fontFamily
                                font.weight: Font.Medium
                                font.pixelSize: 13
                                color: panel.foreground
                                elide: Text.ElideRight
                            }
                            StatusLabel {
                                Layout.fillWidth: true
                                text: {
                                    if (!panel.display)
                                        return ""
                                    const role = panel.isPreview
                                        ? (panel.selectedDisplay === 0 ? qsTr("Principal") : qsTr("Auxiliar"))
                                        : (panel.display.focused ? qsTr("Em foco") : qsTr("Ativo"))
                                    return panel.display.name === panel.display.port ? role : panel.display.port + " · " + role
                                }
                                elide: Text.ElideRight
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3
                    visible: panel.isPreview

                    StatusLabel {
                        text: qsTr("Brilho")
                        color: panel.foreground
                        font.pixelSize: 13
                    }
                    PanelLevel {
                        objectName: "monitorBrightness"
                        fontFamily: panel.fontFamily
                        Accessible.name: qsTr("Brilho")
                        square: true
                        value: panel.draft.brightness ?? 0
                        onMoved: panel.edit({ brightness: value })
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: DesktopTheme.colors.divider
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Setting {
                        label: qsTr("Resolução")
                        objectName: "monitorResolution"
                        enabled: panel.isPreview
                        model: panel.display?.resolutions ?? []
                        currentIndex: panel.draft.resolution
                        onActivated: index => panel.changeResolution(index)
                    }
                    Setting {
                        label: qsTr("Taxa de atualização")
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

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: DesktopTheme.colors.divider
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    MonitorButton {
                        id: identify
                        objectName: "monitorIdentify"
                        visible: panel.isPreview
                        Layout.fillWidth: true
                        text: panel.identifying ? qsTr("Ocultar números") : qsTr("Identificar")
                        selected: panel.identifying
                        checkable: true
                        checked: panel.identifying
                        onClicked: panel.identifying = checked
                    }

                    MonitorButton {
                        id: applyButton
                        objectName: "monitorApply"
                        Layout.fillWidth: true
                        text: qsTr("Aplicar alterações")
                        textColor: enabled ? "#21192c" : panel.secondary
                        enabled: panel.pending && (panel.isPreview || (panel.liveScaleEnabled && !panel.scaleChanging))

                        background: Rectangle {
                            color: !applyButton.enabled ? panel.tile : applyButton.hovered ? "#dfd1fa" : panel.accent
                            border.color: panel.foreground
                            border.width: applyButton.activeFocus ? 2 : 0
                        }
                        onClicked: {
                            panel.applyDraft()
                            if (panel.isPreview)
                                identify.forceActiveFocus()
                            else
                                panel.displayFocusRequested(panel.selectedDisplay)
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: panel.pending || panel.message !== "" || panel.scaleMessage !== ""
                    spacing: 6

                    StatusLabel {
                        objectName: "monitorChangeStatus"
                        Layout.fillWidth: true
                        text: panel.pending ? qsTr("Alterações pendentes neste monitor")
                            : panel.message || panel.scaleMessage
                        color: panel.pending ? panel.pendingColor : panel.accent
                        wrapMode: Text.WordWrap
                    }
                    MonitorButton {
                        objectName: "monitorRevert"
                        visible: panel.pending
                        text: qsTr("Descartar")
                        fill: "transparent"
                        onClicked: {
                            panel.revertDraft()
                            if (panel.isPreview)
                                identify.forceActiveFocus()
                            else
                                panel.displayFocusRequested(panel.selectedDisplay)
                        }
                    }
                }
            }
        }
    }

    component MonitorButton: RadioRow {
        fontFamily: panel.fontFamily
    }

    component StatusLabel: Text {
        color: panel.secondary
        font.family: panel.fontFamily
        font.pixelSize: 11
    }

    component Setting: RowLayout {
        id: setting

        required property string label
        property alias model: picker.model
        property alias currentIndex: picker.currentIndex
        signal activated(int index)

        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: setting.label
            color: panel.foreground
            font.family: panel.fontFamily
            font.pixelSize: 13
            elide: Text.ElideRight
        }
        PanelPicker {
            id: picker

            objectName: setting.objectName + "Picker"
            Layout.fillWidth: false
            Layout.preferredWidth: 150
            filled: true
            fontFamily: panel.fontFamily
            Accessible.name: setting.label
            onActivated: index => setting.activated(index)
        }
    }
}
