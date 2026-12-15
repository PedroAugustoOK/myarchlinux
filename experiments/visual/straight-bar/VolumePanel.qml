pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import "appearance"
import "ShellIcons.js" as Icons

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    property var audio: null
    property bool fixtureEnabled: true
    readonly property bool useFixture: fixtureEnabled && !audio
    readonly property bool audioUnavailable: !useFixture && !audio
    readonly property bool muted: audio?.muted ?? (useFixture && fixtureMuted)
    readonly property int preferredWidth: 320
    readonly property bool compact: width < preferredWidth
    readonly property int muteButtonWidth: 36
    readonly property int sectionSpacing: compact ? ShellStyle.inlineGap : ShellStyle.sectionGap
    readonly property int preferredHeight: Math.ceil(padding * 2 + header.implicitHeight + ShellStyle.sectionGap + scroll.bodyHeight)
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color mutedText: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property color tile: DesktopTheme.colors.tile

    property bool fixtureMuted: false
    property bool fixtureMicMuted: false
    property real fixtureOutputLevel: 68
    property real fixtureInputLevel: 80
    property int fixtureOutputIndex: 0
    property int fixtureInputIndex: 0
    property bool showApps: false
    property var sampleApps: [
        { id: 1, name: "Navegador Demo", ready: true, audio: { volume: 0.8, muted: false } },
        { id: 2, name: "Música Demo", ready: true, audio: { volume: 0.45, muted: false } },
        { id: 3, name: "Conversa Demo", ready: true, audio: { volume: 1, muted: false } }
    ]
    readonly property var applications: useFixture ? sampleApps : audio?.playbackStreams ?? []

    signal initialFocusRequested()
    signal applicationsFocusRequested()

    ListModel { id: applicationRows }
    Component.onCompleted: syncApplicationRows()
    onApplicationsChanged: syncApplicationRows()

    objectName: "volumePanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: compact ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    closePolicy: Popup.CloseOnEscape

    onOpened: {
        scroll.resetScroll()
        initialFocusRequested()
    }

    function syncApplicationRows(): void {
        let focused = contentItem?.Window.window?.activeFocusItem
        while (focused && focused.volumeStreamId === undefined && focused !== contentItem)
            focused = focused.parent
        const activeStream = focused?.volumeStreamId
        const keys = applications.map(stream => stream.id)
        for (let index = 0; index < keys.length; ++index) {
            let previous = index
            while (previous < applicationRows.count && applicationRows.get(previous).streamId !== keys[index])
                previous++
            if (previous === applicationRows.count)
                applicationRows.insert(index, { streamId: keys[index] })
            else if (previous !== index)
                applicationRows.move(previous, index, 1)
        }
        if (applicationRows.count > keys.length)
            applicationRows.remove(keys.length, applicationRows.count - keys.length)
        if (activeStream !== undefined && !keys.includes(activeStream))
            applicationsFocusRequested()
    }

    function updateSample(id: int, changes: var): void {
        sampleApps = sampleApps.map(stream => stream.id === id
            ? Object.assign({}, stream, { audio: Object.assign({}, stream.audio, changes) }) : stream)
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: ShellStyle.sectionGap

        PanelTitle {
            id: header
            Layout.fillWidth: true
            title: qsTr("Volume")
            glyph: panel.muted ? Icons.volumeOff : Icons.volume
            fontFamily: panel.fontFamily
            iconFamily: panel.iconFamily
        }

        PanelScroll {
            id: scroll

            objectName: "volumeScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealFocus: panel.opened && availableHeight > 0

            body: ColumnLayout {
                spacing: panel.sectionSpacing

                Connections {
                    target: panel
                    function onInitialFocusRequested() {
                        if (output.available)
                            output.focusLevel()
                        else if (input.available)
                            input.focusLevel()
                        else if (output.canSelectDevice)
                            output.focusDevice()
                        else if (input.canSelectDevice)
                            input.focusDevice()
                        else if (appsButton.visible)
                            appsButton.forceActiveFocus()
                    }
                    function onApplicationsFocusRequested() {
                        if (panel.opened && appsButton.visible)
                            appsButton.forceActiveFocus()
                    }
                }

                Rectangle {
                    objectName: "volumeUnavailable"
                    Layout.fillWidth: true
                    implicitHeight: notice.implicitHeight + 2 * ShellStyle.rowInset
                    color: panel.tile
                    visible: panel.audioUnavailable

                    Text {
                        id: notice
                        anchors.fill: parent
                        anchors.margins: ShellStyle.rowInset
                        text: qsTr("PipeWire indisponível")
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        font.family: panel.fontFamily
                        font.pixelSize: ShellStyle.captionSize
                        color: panel.mutedText
                    }
                }

                AudioSection {
                    id: output

                    visible: !panel.audioUnavailable
                    title: qsTr("Saída")
                    direction: "Output"
                    deviceLabel: qsTr("Dispositivo de saída")
                    levelLabel: qsTr("Volume da saída")
                    emptyLabel: qsTr("Sem saída disponível")
                    selectLabel: qsTr("Selecione uma saída")
                    muteLabel: muted ? qsTr("Reativar som") : qsTr("Silenciar saída")
                    glyph: muted ? "\ue04f" : "\ue050"
                    muteObjectName: "volumeMute"
                    available: panel.useFixture || panel.audio?.outputAvailable === true
                    muted: panel.muted
                    devices: panel.useFixture ? ["Fones Demo", "Alto-falantes Demo"] : panel.audio?.outputNames ?? []
                    deviceIndex: panel.useFixture ? panel.fixtureOutputIndex : panel.audio?.outputIndex ?? -1
                    level: panel.useFixture ? panel.fixtureOutputLevel : panel.audio?.outputVolume ?? 0
                    onDeviceSelected: index => {
                        if (panel.useFixture)
                            panel.fixtureOutputIndex = index
                        else
                            panel.audio?.selectOutput(index)
                    }
                    onLevelMoved: value => {
                        if (panel.useFixture)
                            panel.fixtureOutputLevel = value
                        else
                            panel.audio?.setOutputVolume(value)
                    }
                    onMuteRequested: {
                        if (panel.useFixture)
                            panel.fixtureMuted = !muted
                        else
                            panel.audio?.setMuted(!muted)
                    }
                }

                PanelDivider { visible: !panel.audioUnavailable }

                AudioSection {
                    id: input

                    visible: !panel.audioUnavailable
                    title: qsTr("Microfone")
                    direction: "Input"
                    deviceLabel: qsTr("Dispositivo de entrada")
                    levelLabel: qsTr("Volume do microfone")
                    emptyLabel: qsTr("Sem entrada disponível")
                    selectLabel: qsTr("Selecione uma entrada")
                    muteLabel: muted ? qsTr("Reativar microfone") : qsTr("Silenciar microfone")
                    glyph: muted ? "\ue02b" : "\ue31d"
                    muteObjectName: "volumeInputMute"
                    available: panel.useFixture || panel.audio?.inputAvailable === true
                    muted: panel.useFixture ? panel.fixtureMicMuted : panel.audio?.inputMuted ?? false
                    devices: panel.useFixture ? ["Microfone Demo", "Microfone USB Demo"] : panel.audio?.inputNames ?? []
                    deviceIndex: panel.useFixture ? panel.fixtureInputIndex : panel.audio?.inputIndex ?? -1
                    level: panel.useFixture ? panel.fixtureInputLevel : panel.audio?.inputVolume ?? 0
                    onDeviceSelected: index => {
                        if (panel.useFixture)
                            panel.fixtureInputIndex = index
                        else
                            panel.audio?.selectInput(index)
                    }
                    onLevelMoved: value => {
                        if (panel.useFixture)
                            panel.fixtureInputLevel = value
                        else
                            panel.audio?.setInputVolume(value)
                    }
                    onMuteRequested: {
                        if (panel.useFixture)
                            panel.fixtureMicMuted = !muted
                        else
                            panel.audio?.setInputMuted(!muted)
                    }
                }

                PanelDivider { visible: !panel.audioUnavailable }

                AudioButton {
                    id: appsButton
                    objectName: "volumeApps"
                    Layout.fillWidth: true
                    visible: !panel.audioUnavailable
                    text: qsTr("Aplicativos")
                    implicitHeight: panel.compact ? ShellStyle.compactResultRowHeight : ShellStyle.resultRowHeight
                    trailing: panel.showApps ? "▴" : "▾"
                    checkable: true
                    checked: panel.showApps
                    selected: checked
                    emphasizeSelection: true
                    Accessible.description: checked ? qsTr("Recolher níveis por aplicativo") : qsTr("Mostrar níveis por aplicativo")
                    onClicked: panel.showApps = checked
                }

                ColumnLayout {
                    visible: !panel.audioUnavailable && panel.showApps
                    Layout.fillWidth: true
                    spacing: ShellStyle.inlineGap

                    Text {
                        Layout.fillWidth: true
                        visible: panel.applications.length === 0
                        text: qsTr("Nenhum aplicativo reproduzindo áudio")
                        font.family: panel.fontFamily
                        font.pixelSize: ShellStyle.captionSize
                        color: panel.mutedText
                        wrapMode: Text.Wrap
                    }

                    Repeater {
                        model: applicationRows

                        ColumnLayout {
                            id: app

                            required property int streamId
                            readonly property int volumeStreamId: streamId
                            readonly property var stream: panel.applications.find(item => item.id === streamId)
                            readonly property string appName: stream?.properties?.["application.name"]
                                || stream?.description || stream?.name || qsTr("Aplicativo de áudio")
                            readonly property bool muted: stream?.audio?.muted ?? false
                            readonly property real level: (stream?.audio?.volume ?? 0) * 100
                            Layout.fillWidth: true
                            spacing: ShellStyle.rowGap

                            Text {
                                objectName: "volumeAppName"
                                Layout.fillWidth: true
                                Layout.leftMargin: panel.muteButtonWidth + ShellStyle.inlineGap
                                text: app.appName
                                textFormat: Text.PlainText
                                color: panel.foreground
                                font.family: panel.fontFamily
                                font.pixelSize: ShellStyle.captionSize
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: ShellStyle.inlineGap
                                AudioButton {
                                    objectName: "volumeAppMute-" + app.appName
                                    enabled: app.stream?.ready === true
                                    Layout.preferredWidth: panel.muteButtonWidth
                                    Layout.preferredHeight: panel.muteButtonWidth
                                    glyph: app.muted ? "\ue04f" : "\ue050"
                                    Accessible.name: (app.muted ? qsTr("Reativar %1") : qsTr("Silenciar %1")).arg(app.appName)
                                    checkable: true
                                    checked: app.muted
                                    selected: app.muted
                                    onClicked: {
                                        if (panel.useFixture)
                                            panel.updateSample(app.streamId, { muted: !app.muted })
                                        else
                                            panel.audio?.setPlaybackMuted(app.streamId, !app.muted)
                                    }
                                }
                                PanelLevel {
                                    fontFamily: panel.fontFamily
                                    objectName: "volumeApp-" + app.appName
                                    Accessible.name: app.appName
                                    square: true
                                    enabled: app.stream?.ready === true
                                    muted: app.muted
                                    value: app.level
                                    displayedValue: app.level
                                    onMoved: {
                                        if (panel.useFixture)
                                            panel.updateSample(app.streamId, { volume: value / 100 })
                                        else
                                            panel.audio?.setPlaybackVolume(app.streamId, value)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component AudioButton: RadioRow {
        fontFamily: panel.fontFamily
        iconFamily: panel.iconFamily
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
    }

    component AudioSection: ColumnLayout {
        id: section

        required property string title
        required property string direction
        required property string glyph
        required property string deviceLabel
        required property string levelLabel
        required property string emptyLabel
        required property string selectLabel
        required property string muteLabel
        required property string muteObjectName
        required property bool available
        required property bool muted
        required property var devices
        required property int deviceIndex
        required property real level

        signal deviceSelected(int index)
        signal levelMoved(real value)
        signal muteRequested()

        Layout.fillWidth: true
        spacing: ShellStyle.rowGap
        readonly property bool canSelectDevice: devicePicker.enabled

        function focusLevel() {
            volumeLevel.focusSlider()
        }

        function focusDevice() {
            devicePicker.forceActiveFocus()
        }

        Text {
            Layout.fillWidth: true
            text: section.muted ? qsTr("%1 · Mudo").arg(section.title) : section.title
            font.family: panel.fontFamily
            font.pixelSize: ShellStyle.captionSize
            font.weight: Font.DemiBold
            color: panel.mutedText
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: ShellStyle.inlineGap

            AudioButton {
                objectName: section.muteObjectName
                enabled: section.available
                Layout.preferredWidth: panel.muteButtonWidth
                Layout.preferredHeight: panel.muteButtonWidth
                leftPadding: ShellStyle.inlineGap
                rightPadding: ShellStyle.inlineGap
                glyph: section.glyph
                glyphColor: section.muted ? panel.mutedText : DesktopTheme.colors.muted
                glyphPixelSize: 19
                Accessible.name: section.muteLabel
                checkable: true
                checked: section.muted
                selected: section.muted
                ToolTip.visible: hovered
                ToolTip.delay: 600
                ToolTip.text: section.muteLabel
                onClicked: section.muteRequested()
            }

            PanelLevel {
                id: volumeLevel

                fontFamily: panel.fontFamily
                objectName: "volume" + section.direction
                Accessible.name: section.levelLabel
                square: true
                muted: section.muted
                showLevelWhenMuted: true
                enabled: section.available
                opacity: enabled ? 1 : 0.52
                value: section.level
                displayedValue: section.level
                onMoved: section.levelMoved(value)
            }
        }

        PanelPicker {
            id: devicePicker
            Layout.leftMargin: panel.muteButtonWidth + ShellStyle.inlineGap
            filled: enabled
            markSelection: true
            fontFamily: panel.fontFamily
            objectName: "volume" + section.direction + "Device"
            Accessible.name: section.deviceLabel
            model: section.devices
            currentIndex: section.deviceIndex
            enabled: count > 0
            displayText: enabled ? currentText || section.selectLabel : section.emptyLabel
            onActivated: index => section.deviceSelected(index)
        }
    }
}
