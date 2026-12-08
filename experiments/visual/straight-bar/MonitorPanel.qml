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
    readonly property int observedHeight: observedOutputs.count > 0
        ? observedOutputs.count * observedOutputs.rowHeight + (observedOutputs.count - 1) * observedOutputs.spacing
        : emptyState.implicitHeight
    readonly property int preferredHeight: Math.ceil(padding * 2 + header.implicitHeight + 12
        + (isPreview ? scroll.bodyHeight : observedHeight)
        + (!isPreview && scaleFeedback.visible ? scaleFeedback.implicitHeight + 12 : 0))
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property color tile: DesktopTheme.colors.tile
    readonly property color pendingColor: "#e5c89d"
    readonly property var displays: [
        { name: "Monitor principal Demo", port: "DP-1", resolutions: ["2560 × 1440", "1920 × 1080"],
            rates: [["165 Hz", "120 Hz", "60 Hz"], ["120 Hz", "60 Hz"]] },
        { name: "Monitor auxiliar Demo", port: "HDMI-A-1", resolutions: ["1920 × 1080", "1280 × 720"],
            rates: [["75 Hz", "60 Hz"], ["60 Hz"]] }
    ]

    property int selectedDisplay: 0
    property var applied: [
        { brightness: 75, resolution: 0, refresh: 0, scale: 0, orientation: 0 },
        { brightness: 65, resolution: 0, refresh: 0, scale: 0, orientation: 0 }
    ]
    property var drafts: applied.map(settings => Object.assign({}, settings))
    readonly property var display: displays[selectedDisplay]
    readonly property var draft: drafts[selectedDisplay]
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
        if (isPreview) {
            scroll.resetScroll()
            displayFocusRequested(selectedDisplay)
        } else if (observedOutputs.count > 0) {
            observedOutputs.forceActiveFocus()
        }
    }
    onClosed: {
        identifying = false
        message = ""
    }

    function selectDisplay(index: int) {
        if (index < 0 || index >= displays.length)
            return
        selectedDisplay = index
        message = ""
        displayFocusRequested(index)
    }

    function hasChanges(index: int): bool {
        const settings = drafts[index]
        return Object.keys(settings).some(key => settings[key] !== applied[index][key])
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
        const updated = applied.slice()
        updated[selectedDisplay] = Object.assign({}, draft)
        applied = updated
        message = qsTr("Alterações aplicadas à prévia")
    }

    function revertDraft() {
        edit(applied[selectedDisplay])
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

            Item {
                implicitWidth: 26
                implicitHeight: 34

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
            visible: !panel.isPreview && observedOutputs.count === 0

            StatusLabel {
                anchors.centerIn: parent
                text: qsTr("Nenhuma saída disponível.")
            }
        }

        ListView {
            id: observedOutputs

            objectName: "monitorObservedOutputs"
            readonly property int rowHeight: panel.liveScaleEnabled ? 76 : 44
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !panel.isPreview && count > 0
            model: panel.monitorStatus ?? []
            spacing: 4
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            activeFocusOnTab: true
            keyNavigationEnabled: false
            Accessible.name: qsTr("Saídas ativas")
            ScrollBar.vertical: ScrollBar {}
            Keys.onUpPressed: contentY = Math.max(0, contentY - rowHeight - spacing)
            Keys.onDownPressed: contentY = Math.max(0, Math.min(contentHeight - height, contentY + rowHeight + spacing))

            delegate: Rectangle {
                id: output

                required property var modelData
                width: observedOutputs.width - 8
                height: observedOutputs.rowHeight
                color: output.modelData.focused ? DesktopTheme.colors.selected : "transparent"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 9
                    anchors.rightMargin: 9
                    spacing: 0

                    Text {
                        objectName: "monitorObservedName"
                        Layout.fillWidth: true
                        text: output.modelData.focused ? qsTr("%1 · Em foco").arg(output.modelData.name) : output.modelData.name
                        color: panel.foreground
                        font.family: panel.fontFamily
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }
                    StatusLabel {
                        objectName: "monitorObservedMode"
                        Layout.fillWidth: true
                        text: qsTr("%1 × %2 px · %3%").arg(output.modelData.width).arg(output.modelData.height)
                            .arg(Math.round(output.modelData.scale * 100))
                        elide: Text.ElideRight
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        visible: panel.liveScaleEnabled
                        spacing: 4

                        Repeater {
                            model: panel.liveScaleEnabled ? panel.scaleChoices(output.modelData) : []

                            MonitorButton {
                                required property real modelData
                                objectName: "monitorLiveScale" + Math.round(modelData * 100)
                                Layout.fillWidth: true
                                text: qsTr("%1%").arg(Math.round(modelData * 100))
                                selected: Math.abs(output.modelData.scale - modelData) < 0.001
                                enabled: !panel.scaleChanging
                                Accessible.name: qsTr("Escala de %1: %2").arg(output.modelData.name).arg(text)
                                onClicked: {
                                    if (!selected)
                                        panel.scaleRequested(output.modelData.name, modelData)
                                }
                            }
                        }
                    }
                }
            }
        }

        StatusLabel {
            id: scaleFeedback
            objectName: "monitorLiveScaleStatus"
            Layout.fillWidth: true
            visible: panel.liveScaleEnabled && text !== ""
            text: panel.scaleMessage
            wrapMode: Text.WordWrap
        }

        PanelScroll {
            id: scroll

            objectName: "monitorScroll"
            visible: panel.isPreview
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealFocus: panel.opened

            body: ColumnLayout {
                spacing: 9

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 78
                    color: "transparent"

                    RowLayout {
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
                                implicitWidth: index === 0 ? 108 : 90
                                implicitHeight: index === 0 ? 51 : 47
                                Layout.alignment: Qt.AlignBottom
                                padding: 4
                                Accessible.name: qsTr("Monitor %1, %2").arg(index + 1).arg(modelData.port)
                                Accessible.description: hasDraft ? qsTr("Alterações pendentes") : ""
                                Accessible.checkable: true
                                Accessible.checked: selected
                                onClicked: panel.selectDisplay(index)
                                Keys.onLeftPressed: panel.selectDisplay(index - 1)
                                Keys.onRightPressed: panel.selectDisplay(index + 1)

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
                                        : screenTile.selected || panel.identifying ? panel.accent : "#665d74"
                                    color: screenTile.selected ? DesktopTheme.colors.selected : screenTile.hovered ? DesktopTheme.colors.tile : "transparent"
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
                                text: panel.display.name
                                font.family: panel.fontFamily
                                font.weight: Font.Medium
                                font.pixelSize: 13
                                color: panel.foreground
                                elide: Text.ElideRight
                            }
                            StatusLabel {
                                Layout.fillWidth: true
                                text: panel.display.port + " · "
                                    + (panel.selectedDisplay === 0 ? qsTr("Principal") : qsTr("Auxiliar"))
                                elide: Text.ElideRight
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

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
                        value: panel.draft.brightness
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
                        model: panel.display.resolutions
                        currentIndex: panel.draft.resolution
                        onActivated: index => panel.changeResolution(index)
                    }
                    Setting {
                        label: qsTr("Taxa de atualização")
                        objectName: "monitorRefresh"
                        model: panel.display.rates[panel.draft.resolution]
                        currentIndex: panel.draft.refresh
                        onActivated: index => panel.edit({ refresh: index })
                    }
                    Setting {
                        label: qsTr("Escala")
                        objectName: "monitorScale"
                        model: ["100%", "125%", "150%", "200%"]
                        currentIndex: panel.draft.scale
                        onActivated: index => panel.edit({ scale: index })
                    }
                    Setting {
                        label: qsTr("Orientação")
                        objectName: "monitorOrientation"
                        model: [qsTr("Paisagem"), qsTr("Retrato"), qsTr("Paisagem invertida"), qsTr("Retrato invertido")]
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
                        enabled: panel.pending

                        background: Rectangle {
                            color: !applyButton.enabled ? panel.tile : applyButton.hovered ? "#dfd1fa" : panel.accent
                            border.color: panel.foreground
                            border.width: applyButton.activeFocus ? 2 : 0
                        }
                        onClicked: {
                            panel.applyDraft()
                            identify.forceActiveFocus()
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: panel.pending || panel.message !== ""
                    spacing: 6

                    StatusLabel {
                        objectName: "monitorChangeStatus"
                        Layout.fillWidth: true
                        text: panel.pending ? qsTr("Alterações pendentes neste monitor") : panel.message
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
                            identify.forceActiveFocus()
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
            fontFamily: panel.fontFamily
            Accessible.name: setting.label
            onActivated: index => setting.activated(index)
        }
    }
}
