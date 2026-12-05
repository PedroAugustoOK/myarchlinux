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
    readonly property int preferredHeight: useFixture ? 400 : 262
    readonly property color foreground: "#e9e1f1"
    readonly property color accent: "#cbb8f4"
    property bool fixtureMuted: false
    readonly property bool muted: audio?.muted ?? (useFixture && fixtureMuted)

    objectName: "volumePanel"
    width: Math.min(384, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape

    background: Rectangle {
        color: "#1d1b25"
        border.color: "#51485f"
        radius: 16
    }

    contentItem: ColumnLayout {
        spacing: 10

        RowLayout {
            spacing: 10

            Text {
                text: "\ue050"
                color: panel.accent
                font.family: panel.iconFamily
                font.pixelSize: 25
            }
            Text {
                text: "Volume"
                font.family: panel.fontFamily
                font.weight: Font.Medium
                font.pixelSize: 20
                color: panel.foreground
            }
        }

        ScrollView {
            id: scroll

            objectName: "volumeScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth
            contentHeight: sections.implicitHeight
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            ColumnLayout {
                id: sections
                width: scroll.availableWidth
                spacing: 8

                SectionLabel {
                    objectName: "volumeUnavailable"
                    visible: !panel.useFixture && !panel.audio
                    text: qsTr("PipeWire indisponível")
                }

                SectionLabel { text: "Saída" }
                PanelPicker {
                    fontFamily: panel.fontFamily
                    objectName: "volumeOutputDevice"
                    Accessible.name: "Dispositivo de saída"
                    model: panel.useFixture ? ["Fones Demo", "Alto-falantes Demo"] : panel.audio?.outputNames ?? []
                    currentIndex: panel.useFixture ? 0 : panel.audio?.outputIndex ?? -1
                    enabled: count > 0
                    displayText: enabled ? currentText || qsTr("Selecione uma saída") : qsTr("Sem saída disponível")
                    onActivated: index => panel.audio?.selectOutput(index)
                }

                RowLayout {
                    Layout.fillWidth: true

                    RadioRow {
                        objectName: "volumeMute"
                        Layout.preferredWidth: 94
                        text: panel.muted ? "Reativar som" : "Silenciar"
                        fontFamily: panel.fontFamily
                        enabled: panel.useFixture || panel.audio?.outputAvailable === true
                        opacity: enabled ? 1 : 0.5
                        onClicked: {
                            if (panel.audio)
                                panel.audio.setMuted(!panel.muted)
                            else if (panel.useFixture)
                                panel.fixtureMuted = !panel.muted
                        }
                    }
                    PanelLevel {
                        fontFamily: panel.fontFamily
                        objectName: "volumeOutput"
                        Accessible.name: "Volume da saída"
                        opacity: !enabled || panel.muted ? 0.52 : 1
                        enabled: panel.useFixture || panel.audio?.outputAvailable === true
                        value: panel.useFixture ? 68 : panel.audio?.outputVolume ?? 0
                        displayedValue: panel.audio ? panel.audio.outputVolume : value
                        onMoved: panel.audio?.setOutputVolume(value)
                    }
                }

                SectionLabel { text: "Entrada" }
                PanelPicker {
                    fontFamily: panel.fontFamily
                    objectName: "volumeInputDevice"
                    Accessible.name: "Dispositivo de entrada"
                    model: panel.useFixture ? ["Microfone Demo", "Microfone USB Demo"] : panel.audio?.inputNames ?? []
                    currentIndex: panel.useFixture ? 0 : panel.audio?.inputIndex ?? -1
                    enabled: count > 0
                    displayText: enabled ? currentText || qsTr("Selecione uma entrada") : qsTr("Sem entrada disponível")
                    onActivated: index => panel.audio?.selectInput(index)
                }
                PanelLevel {
                    fontFamily: panel.fontFamily
                    objectName: "volumeInput"
                    Accessible.name: "Volume do microfone"
                    enabled: panel.useFixture || panel.audio?.inputAvailable === true
                    opacity: enabled ? 1 : 0.52
                    value: panel.useFixture ? 80 : panel.audio?.inputVolume ?? 0
                    displayedValue: panel.audio ? panel.audio.inputVolume : value
                    onMoved: panel.audio?.setInputVolume(value)
                }

                SectionLabel {
                    visible: panel.useFixture
                    text: "Aplicativos"
                }
                Repeater {
                    model: panel.useFixture ? [
                        { name: "Navegador Demo", level: 80 },
                        { name: "Música Demo", level: 45 },
                        { name: "Conversa Demo", level: 100 }
                    ] : []

                    RowLayout {
                        id: app

                        required property var modelData
                        Layout.fillWidth: true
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
                            value: app.modelData.level
                        }
                    }
                }
            }
        }
    }

    component SectionLabel: Text {
        font.family: panel.fontFamily
        font.weight: Font.Medium
        font.pixelSize: 13
        color: panel.foreground
    }
}
