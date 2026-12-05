pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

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
    readonly property color foreground: "#e9e1f1"
    readonly property color mutedText: "#b2a8bf"
    readonly property color accent: "#cbb8f4"
    readonly property color tile: "#292633"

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

    signal initialFocusRequested()

    objectName: "volumePanel"
    width: Math.min(384, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape

    onOpened: {
        scroll.resetScroll()
        initialFocusRequested()
    }

    background: Rectangle {
        color: "#1d1b25"
        border.color: "#51485f"
    }

    contentItem: ColumnLayout {
        spacing: 12

        RowLayout {
            id: header
            spacing: 10

            Rectangle {
                implicitWidth: 34
                implicitHeight: 34
                color: "#383045"

                Text {
                    anchors.centerIn: parent
                    text: panel.muted ? "\ue04f" : "\ue050"
                    color: panel.accent
                    font.family: panel.iconFamily
                    font.pixelSize: 22
                }
            }

            ColumnLayout {
                spacing: 1

                Text {
                    text: qsTr("Volume")
                    font.family: panel.fontFamily
                    font.weight: Font.Medium
                    font.pixelSize: 20
                    color: panel.foreground
                }
                Text {
                    text: qsTr("Dispositivos de áudio")
                    font.family: panel.fontFamily
                    font.pixelSize: 12
                    color: panel.mutedText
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
                spacing: 10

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
                    muted: panel.useFixture && panel.fixtureMicMuted
                    showMute: panel.useFixture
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
                    onMuteRequested: panel.fixtureMicMuted = !muted
                }

                AudioButton {
                    objectName: "volumeApps"
                    Layout.fillWidth: true
                    visible: panel.useFixture
                    text: qsTr("Aplicativos")
                    trailing: panel.showApps ? "▴" : "▾"
                    checkable: true
                    checked: panel.showApps
                    onClicked: panel.showApps = checked
                }

                ColumnLayout {
                    visible: panel.useFixture && panel.showApps
                    Layout.fillWidth: true
                    spacing: 4

                    Repeater {
                        model: panel.useFixture ? panel.sampleApps : []

                        Rectangle {
                            id: app

                            required property var modelData
                            Layout.fillWidth: true
                            implicitHeight: 34
                            color: panel.tile

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                spacing: 7

                                Text {
                                    text: app.modelData.glyph
                                    color: panel.accent
                                    font.family: panel.iconFamily
                                    font.pixelSize: 15
                                }
                                Text {
                                    Layout.preferredWidth: 105
                                    text: app.modelData.name
                                    color: panel.foreground
                                    font.family: panel.fontFamily
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                                PanelLevel {
                                    fontFamily: panel.fontFamily
                                    objectName: "volumeApp-" + app.modelData.name
                                    Accessible.name: app.modelData.name
                                    square: true
                                    value: app.modelData.level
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
        cornerRadius: 0
        focusBorderWidth: 2
    }

    component DevicePicker: PanelPicker {
        id: picker

        fontFamily: panel.fontFamily
        square: true

        delegate: ItemDelegate {
            id: option

            required property int index
            required property string modelData

            width: picker.popup.availableWidth
            implicitHeight: 30
            text: modelData
            font: picker.font
            highlighted: picker.highlightedIndex === index

            contentItem: Text {
                text: option.text
                font: option.font
                color: panel.foreground
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                color: option.highlighted || option.hovered ? "#514262" : panel.tile
            }
        }

        popup: Popup {
            y: picker.height + 2
            width: picker.width
            implicitHeight: Math.min(list.contentHeight + 2, 152)
            margins: 4
            padding: 1

            contentItem: ListView {
                id: list

                clip: true
                model: picker.delegateModel
                currentIndex: picker.highlightedIndex
                ScrollBar.vertical: ScrollBar {}
            }

            background: Rectangle {
                color: panel.tile
                border.color: "#51485f"
            }
        }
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
            font.weight: Font.Medium
            font.pixelSize: 13
            color: section.muted ? "#efacbe" : panel.foreground
        }

        DevicePicker {
            objectName: "volume" + section.direction + "Device"
            Accessible.name: section.deviceLabel
            model: section.devices
            currentIndex: section.deviceIndex
            enabled: count > 0
            displayText: enabled ? currentText || section.selectLabel : section.emptyLabel
            onActivated: index => section.deviceSelected(index)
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
    }
}
