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
    readonly property var names: ({"power-saver": qsTr("Economia"), "balanced": qsTr("Equilibrado"), "performance": qsTr("Desempenho")})
    readonly property string statusText: {
        const states = ["", qsTr("Carregando"), qsTr("Em uso"), qsTr("Vazia"), qsTr("Carga completa"), qsTr("Carga pausada"), qsTr("Em espera")]
        const minutes = Math.ceil((info.seconds || 0) / 60)
        const time = minutes ? Math.floor(minutes / 60) + " h " + minutes % 60 + " min" : ""
        return [states[info.state], time, info.watts > 0 ? info.watts + " W" : ""].filter(Boolean).join("  ·  ")
    }
    padding: 16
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
            spacing: 8
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    objectName: "powerPercentage"
                    text: panel.battery ? panel.info.percent + "%" : panel.info.source ? qsTr("Alimentação CA") : qsTr("Energia indisponível")
                    font.family: panel.fontFamily
                    font.pixelSize: panel.battery ? 30 : 18
                    font.bold: true
                    color: DesktopTheme.colors.foreground
                }
                Text {
                    visible: panel.info.state === 1
                    text: "ϟ"
                    font.family: panel.fontFamily
                    font.pixelSize: 22
                    color: DesktopTheme.colors.accent
                }
                Item { Layout.fillWidth: true }
            }
            Text {
                objectName: "powerStatus"
                Layout.fillWidth: true
                visible: text !== ""
                text: panel.statusText
                elide: Text.ElideRight
                font.family: panel.fontFamily
                font.pixelSize: 12
                color: DesktopTheme.colors.muted
            }
            Rectangle {
                objectName: "powerChargeTrack"
                visible: panel.battery
                Layout.fillWidth: true
                Layout.preferredHeight: 5
                color: DesktopTheme.colors.divider
                Rectangle {
                    height: parent.height
                    width: parent.width * Math.max(0, Math.min(100, panel.info.percent ?? 0)) / 100
                    color: DesktopTheme.colors.accent
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                Text { text: qsTr("Modo"); color: DesktopTheme.colors.muted; font.family: panel.fontFamily; font.pixelSize: 13 }
                Item { Layout.fillWidth: true }
                Text {
                    text: panel.names[panel.info.profile] || qsTr("Indisponível")
                    color: DesktopTheme.colors.accent
                    font.family: panel.fontFamily
                    font.pixelSize: 12
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 0
                Repeater {
                    model: panel.info.profiles || []
                    ActionRow {
                        required property string modelData
                        objectName: "powerProfile-" + modelData
                        text: ({"power-saver": "\uf06c", "balanced": "\uf24e", "performance": "\uf135"})[modelData] || ""
                        fontFamily: "Symbols Nerd Font Mono"
                        textAlignment: Text.AlignHCenter
                        textPixelSize: 17
                        Accessible.name: panel.names[modelData] || modelData
                        selected: panel.info.profile === modelData
                        onClicked: panel.requested(modelData)
                    }
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                visible: panel.info.limit !== undefined
                spacing: 2
                ActionRow {
                    objectName: "powerChargeLimit"
                    text: qsTr("Limite de carga")
                    trailing: panel.info.once ? qsTr("Carga completa única") : panel.info.limit ? panel.info.end + "%" : qsTr("Desativado")
                    Accessible.description: qsTr("Ativar ou desativar o limite suportado")
                    onClicked: panel.requested("limit")
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 5
                    color: DesktopTheme.colors.divider
                    Rectangle {
                        height: parent.height
                        width: panel.info.limit ? parent.width * Math.max(0, Math.min(100, panel.info.end ?? 0)) / 100 : 0
                        color: DesktopTheme.colors.accent
                    }
                }
            }
            ActionRow {
                visible: !!panel.info.limit && panel.info.source === "ac" && panel.info.percent < 100
                text: qsTr("Carregar até 100% uma vez")
                onClicked: panel.requested("once")
            }
            ActionRow {
                id: awake
                objectName: "powerStayAwake"
                text: qsTr("Manter acordado")
                trailing: panel.info.awake ? qsTr("Ativado") : panel.info.inhibited ? qsTr("Aplicativo") : qsTr("Desativado")
                onClicked: panel.requested("awake")
            }
            Text {
                visible: panel.battery
                text: qsTr("Últimas 24 h") + (panel.info.health > 0 ? qsTr("   ·   Saúde %1%").arg(panel.info.health) : "")
                font.family: panel.fontFamily
                font.pixelSize: 12
                color: DesktopTheme.colors.muted
            }
            Canvas {
                id: chart
                visible: panel.battery
                Layout.fillWidth: true
                Layout.preferredHeight: 25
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
