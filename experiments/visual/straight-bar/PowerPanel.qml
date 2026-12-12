pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel
    required property var dataSource
    required property string fontFamily
    required property string iconFamily
    signal requested(string action)
    readonly property var info: dataSource
    readonly property bool battery: info.percent !== undefined
    readonly property string statusText: {
        const states = ["", "Carregando", "Em uso", "Vazia", "Carga completa", "Carga pausada", "Em espera"]
        const minutes = Math.ceil((info.seconds || 0) / 60)
        return [states[info.state], minutes ? Math.floor(minutes / 60) + " h " + minutes % 60 + " min" : "",
                info.watts > 0 ? info.watts + " W" : ""].filter(Boolean).join("  ·  ")
    }
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape
    background: PanelFrame {}
    onOpened: awake.forceActiveFocus()

    contentItem: ScrollView {
        id: view
        clip: true
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        ColumnLayout {
            width: view.availableWidth
            spacing: 6
            RowLayout {
                Layout.fillWidth: true
                spacing: 14
                BatteryIcon {
                    visible: panel.battery
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 40
                    percent: panel.info.percent ?? 0
                    charging: panel.info.state === 1
                    ink: DesktopTheme.colors.accent
                }
                ColumnLayout {
                    spacing: 1
                    Text {
                        text: panel.battery ? panel.info.percent + "%" : panel.info.source ? "Alimentação CA" : "Energia indisponível"
                        font.family: panel.fontFamily
                        font.pixelSize: 23
                        font.bold: true
                        color: DesktopTheme.colors.foreground
                    }
                    Text {
                        visible: text !== ""
                        text: panel.statusText
                        font.family: panel.fontFamily
                        font.pixelSize: 13
                        color: DesktopTheme.colors.muted
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: panel.info.source === "battery" ? "Na bateria" : "Na tomada"
                    visible: !!panel.info.source
                    font.family: panel.fontFamily
                    font.pixelSize: 13
                    color: DesktopTheme.colors.foreground
                }
                Repeater {
                    model: panel.info.profiles || []
                    ActionRow {
                        required property string modelData
                        text: ({"power-saver":"Economia", balanced:"Equilibrado", performance:"Desempenho"})[modelData]
                        textAlignment: Text.AlignHCenter
                        textPixelSize: 12
                        Accessible.name: text
                        selected: panel.info.profile === modelData
                        Layout.preferredWidth: 86
                        onClicked: panel.requested(modelData)
                    }
                }
            }
            ActionRow {
                visible: panel.info.limit !== undefined
                text: "Limite de carga"
                trailing: panel.info.once ? "Carga completa única" : panel.info.limit ? panel.info.end + "%" : "Desativado"
                onClicked: panel.requested("limit")
            }
            ActionRow {
                visible: !!panel.info.limit && panel.info.source === "ac" && panel.info.percent < 100
                text: "Carregar até 100% uma vez"
                onClicked: panel.requested("once")
            }
            ActionRow {
                id: awake
                text: "Manter acordado"
                trailing: panel.info.awake ? "Ativado" : panel.info.inhibited ? "Aplicativo" : "Desativado"
                onClicked: panel.requested("awake")
            }
            Text {
                visible: panel.battery
                text: "Últimas 24 h" + (panel.info.health > 0 ? "   ·   Saúde " + panel.info.health + "%" : "")
                font.family: panel.fontFamily
                font.pixelSize: 12
                color: DesktopTheme.colors.muted
            }
            Canvas {
                id: chart
                visible: panel.battery
                Layout.fillWidth: true
                Layout.preferredHeight: 32
                property var samples: panel.info.history || []
                property color ink: DesktopTheme.colors.accent
                onSamplesChanged: requestPaint()
                onInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()
                    ctx.fillStyle = ink
                    for (let i = 0; i < samples.length; ++i) {
                        const h = Math.max(1, height * samples[i].value / 100)
                        ctx.fillRect(width - (samples[i].age + 1) * width / 288, height - h, Math.ceil(width / 288), h)
                    }
                }
            }
            Text {
                Layout.fillWidth: true
                text: panel.info.error || ""
                visible: text !== ""
                wrapMode: Text.Wrap
                font.family: panel.fontFamily
                font.pixelSize: 12
                color: DesktopTheme.colors.accent
            }
        }
    }

    component ActionRow: RadioRow {
        Layout.fillWidth: true
        fontFamily: panel.fontFamily
        iconFamily: panel.iconFamily
        trailingFamily: fontFamily
        trailingPixelSize: 12
        fill: "transparent"
    }
}
