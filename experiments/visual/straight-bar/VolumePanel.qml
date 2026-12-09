pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    property var audio: null
    property bool fixtureEnabled: true
    readonly property bool useFixture: fixtureEnabled && !audio
    readonly property bool audioUnavailable: !useFixture && !audio
    readonly property bool muted: audio?.muted ?? (useFixture && fixtureMuted)
    readonly property int preferredHeight: Math.ceil(padding * 2 + header.implicitHeight + 12 + scroll.bodyHeight)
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
    readonly property var sampleApps: [
        { name: "Navegador Demo", level: 80, glyph: "\ue80b" },
        { name: "Música Demo", level: 45, glyph: "\ue405" },
        { name: "Conversa Demo", level: 100, glyph: "\ue0c9" }
    ]
    readonly property var applications: useFixture ? sampleApps : audio?.playbackStreams ?? []

    signal initialFocusRequested()

    objectName: "volumePanel"
    width: Math.min(384, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: width < 330 ? 14 : 22
    focus: true
    closePolicy: Popup.CloseOnEscape

    onOpened: {
        scroll.resetScroll()
        initialFocusRequested()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 12

        RowLayout {
            id: header
            spacing: 10

            ColumnLayout {
                spacing: 1

                Text {
                    text: qsTr("Volume")
                    font.family: panel.fontFamily
                    font.weight: Font.Medium
                    font.pixelSize: 20
                    color: panel.foreground
                }
            }
        }

        PanelScroll {
            id: scroll

            objectName: "volumeScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealFocus: panel.opened

            body: ColumnLayout {
                spacing: 14

                Connections {
                    target: panel
                    function onInitialFocusRequested() {
                        if (output.available)
                            output.focusLevel()
                        else if (input.available)
                            input.focusLevel()
                    }
                }

                Rectangle {
                    objectName: "volumeUnavailable"
                    Layout.fillWidth: true
                    implicitHeight: notice.implicitHeight + 20
                    color: panel.tile
                    visible: panel.audioUnavailable

                    Text {
                        id: notice
                        anchors.fill: parent
                        anchors.margins: 10
                        text: qsTr("PipeWire indisponível")
                        font.family: panel.fontFamily
                        font.pixelSize: 13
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
                    showMute: true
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
                    showMute: true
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

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    visible: !panel.audioUnavailable
                    color: DesktopTheme.colors.divider
                }

                AudioButton {
                    objectName: "volumeApps"
                    Layout.fillWidth: true
                    visible: !panel.audioUnavailable
                    text: qsTr("Aplicativos")
                    textPixelSize: 17
                    implicitHeight: 40
                    leftPadding: 0
                    rightPadding: 0
                    trailing: panel.showApps ? "▴" : "▾"
                    checkable: true
                    checked: panel.showApps
                    onClicked: panel.showApps = checked
                }

                ColumnLayout {
                    visible: !panel.audioUnavailable && panel.showApps
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        visible: panel.applications.length === 0
                        text: qsTr("Nenhum aplicativo reproduzindo áudio")
                        font.family: panel.fontFamily
                        font.pixelSize: 12
                        color: panel.mutedText
                    }

                    Repeater {
                        model: panel.applications

                        Rectangle {
                            id: app

                            required property var modelData
                            readonly property string appName: panel.useFixture ? modelData.name
                                : modelData.properties?.["application.name"] || modelData.description || modelData.name
                            readonly property bool muted: modelData.audio?.muted ?? false
                            readonly property real level: panel.useFixture ? modelData.level : (modelData.audio?.volume ?? 0) * 100
                            Layout.fillWidth: true
                            implicitHeight: 34
                            color: "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                spacing: 7

                                AudioButton {
                                    objectName: "volumeAppMute-" + app.appName
                                    visible: !panel.useFixture
                                    enabled: app.modelData.ready === true
                                    Layout.preferredWidth: 34
                                    glyph: app.muted ? "\ue04f" : "\ue050"
                                    Accessible.name: (app.muted ? qsTr("Reativar %1") : qsTr("Silenciar %1")).arg(app.appName)
                                    checkable: true
                                    checked: app.muted
                                    selected: app.muted
                                    onClicked: panel.audio?.setPlaybackMuted(app.modelData.id, !app.muted)
                                }
                                Text {
                                    visible: panel.useFixture
                                    text: app.modelData.glyph ?? ""
                                    color: panel.accent
                                    font.family: panel.iconFamily
                                    font.pixelSize: 15
                                }
                                Text {
                                    Layout.preferredWidth: 105
                                    text: app.appName
                                    color: panel.foreground
                                    font.family: panel.fontFamily
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                                PanelLevel {
                                    fontFamily: panel.fontFamily
                                    objectName: "volumeApp-" + app.appName
                                    Accessible.name: app.appName
                                    square: true
                                    enabled: panel.useFixture || app.modelData.ready === true
                                    muted: app.muted
                                    value: app.level
                                    displayedValue: panel.useFixture ? value : app.level
                                    onMoved: {
                                        if (!panel.useFixture)
                                            panel.audio?.setPlaybackVolume(app.modelData.id, value)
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
        required property bool showMute
        required property var devices
        required property int deviceIndex
        required property real level

        signal deviceSelected(int index)
        signal levelMoved(real value)
        signal muteRequested()

        Layout.fillWidth: true
        spacing: 6

        function focusLevel() {
            volumeLevel.focusSlider()
        }

        Text {
            text: section.muted ? qsTr("%1 · Mudo").arg(section.title) : section.title
            font.family: panel.fontFamily
            font.pixelSize: 16
            color: panel.mutedText
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            AudioButton {
                objectName: section.muteObjectName
                visible: section.showMute
                enabled: section.available
                Layout.preferredWidth: 34
                leftPadding: 8
                rightPadding: 8
                glyph: section.glyph
                glyphColor: section.muted ? panel.mutedText : DesktopTheme.colors.muted
                glyphPixelSize: 20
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
                enabled: section.available
                opacity: enabled ? 1 : 0.52
                value: section.level
                displayedValue: section.level
                onMoved: section.levelMoved(value)
            }
        }

        PanelPicker {
            Layout.leftMargin: 42
            fontFamily: panel.fontFamily
            font.pixelSize: 16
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
