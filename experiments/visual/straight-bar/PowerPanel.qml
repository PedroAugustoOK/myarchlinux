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
    readonly property var names: ({"power-saver": qsTr("economia"), "balanced": qsTr("equilibrado"), "performance": qsTr("desempenho")})
    readonly property string statusText: {
        const states = ["", qsTr("carregando"), qsTr("em uso"), qsTr("vazia"), qsTr("carga completa"), qsTr("carga pausada"), qsTr("em espera")]
        const minutes = Math.ceil((info.seconds || 0) / 60)
        const duration = minutes ? Math.floor(minutes / 60) + "h" + String(minutes % 60).padStart(2, "0") : ""
        return [states[info.state], duration ? (info.state === 1 ? qsTr("cheia em %1").arg(duration) : qsTr("%1 restantes").arg(duration)) : "", info.watts > 0 ? info.watts + " W" : ""].filter(Boolean).join(" · ")
    }
    padding: 20
    focus: true
    closePolicy: Popup.CloseOnEscape
    background: PanelFrame {}
    onOpened: profileGroup.forceActiveFocus()
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: extraMenu.open() }
    Menu {
        id: extraMenu
        objectName: "powerExtraMenu"
        MenuItem {
            objectName: "powerStayAwake"
            text: panel.info.awake ? qsTr("Desativar manter acordado") : qsTr("Manter acordado")
            onTriggered: panel.requested("awake")
        }
        MenuItem {
            visible: !!panel.info.limit && panel.info.source === "ac" && panel.info.percent < 100
            text: qsTr("Carregar até 100% uma vez")
            onTriggered: panel.requested("once")
        }
        MenuItem {
            enabled: false
            visible: panel.battery
            text: qsTr("Saúde da bateria: %1%").arg(panel.info.health ?? "—")
        }
        MenuItem {
            enabled: false
            visible: panel.battery
            text: qsTr("Histórico de carga (até 24 h): %1").arg(
                (panel.info.history || []).slice(-8).map(sample => sample.value + "%").join(" · ") || "—")
        }
    }

    contentItem: ScrollView {
        id: view
        Keys.onMenuPressed: extraMenu.open()
        Keys.onPressed: event => {
            if (event.modifiers & Qt.ShiftModifier && event.key === Qt.Key_F10) {
                extraMenu.open()
                event.accepted = true
            }
        }
        clip: true
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        ColumnLayout {
            width: view.availableWidth
            spacing: 0
            RowLayout {
                Layout.fillWidth: true
                spacing: 7
                Text {
                    objectName: "powerPercentage"
                    text: panel.battery ? panel.info.percent + "%" : panel.info.source ? qsTr("Alimentação CA") : qsTr("Energia indisponível")
                    font.family: panel.fontFamily
                    font.pixelSize: panel.battery ? 43 : 18
                    font.weight: Font.DemiBold
                    color: DesktopTheme.colors.foreground
                }
                Canvas {
                    visible: panel.info.state === 1
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 22
                    property color ink: DesktopTheme.colors.accent
                    onInkChanged: requestPaint()
                    onVisibleChanged: if (visible) requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset(); ctx.strokeStyle = ink; ctx.lineWidth = 1.5
                        ctx.beginPath(); ctx.moveTo(11, 1); ctx.lineTo(3, 12)
                        ctx.lineTo(9, 12); ctx.lineTo(7, 21); ctx.lineTo(16, 9)
                        ctx.lineTo(10, 9); ctx.closePath(); ctx.stroke()
                    }
                }
                Item { Layout.fillWidth: true }
            }
            Text {
                objectName: "powerStatus"
                Layout.fillWidth: true
                Layout.topMargin: 3
                visible: text !== ""
                text: panel.statusText
                elide: Text.ElideRight
                font.family: "monospace"
                font.pixelSize: 13
                color: DesktopTheme.colors.muted
            }
            Rectangle {
                objectName: "powerChargeTrack"
                visible: panel.battery
                Layout.fillWidth: true
                Layout.topMargin: 19
                Layout.preferredHeight: 5
                color: DesktopTheme.colors.divider
                Rectangle { height: parent.height; width: parent.width * Math.max(0, Math.min(100, panel.info.percent ?? 0)) / 100; color: DesktopTheme.colors.accent }
                Rectangle {
                    visible: panel.info.limit === true
                    x: Math.max(0, Math.min(parent.width - width, parent.width * (panel.info.end ?? 0) / 100))
                    y: -4; width: 1; height: 13; color: DesktopTheme.colors.muted
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 25
                Text { text: qsTr("Modo"); color: DesktopTheme.colors.muted; font.family: panel.fontFamily; font.pixelSize: 13 }
                Item { Layout.fillWidth: true }
                Text { text: panel.names[panel.info.profile] || qsTr("indisponível"); color: DesktopTheme.colors.accent; font.family: "monospace"; font.pixelSize: 13 }
            }
            Rectangle {
                id: profileGroup
                objectName: "powerProfileGroup"
                Layout.fillWidth: true
                Layout.topMargin: 10
                Layout.preferredHeight: 48
                color: DesktopTheme.colors.tile
                focus: true
                Accessible.role: Accessible.Grouping
                Accessible.name: qsTr("Modo de energia")
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 0
                    Repeater {
                        model: panel.info.profiles || []
                        Button {
                            required property string modelData
                            objectName: "powerProfile-" + modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Accessible.name: panel.names[modelData] || modelData
                            onClicked: panel.requested(modelData)
                            background: Rectangle {
                                color: parent.modelData === panel.info.profile ? DesktopTheme.colors.frame : "transparent"
                                border.color: parent.activeFocus ? DesktopTheme.colors.accent : DesktopTheme.colors.border
                                border.width: parent.modelData === panel.info.profile || parent.activeFocus ? 1 : 0
                            }
                            contentItem: Text {
                                text: ({"power-saver": "\uf06c", "balanced": "\uf24e", "performance": "\uf135"})[parent.modelData] || ""
                                font.family: "Symbols Nerd Font Mono"
                                font.pixelSize: 17
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                color: parent.modelData === panel.info.profile ? DesktopTheme.colors.accent : DesktopTheme.colors.muted
                            }
                        }
                    }
                }
            }
            Item {
                id: limitSection
                objectName: "powerChargeLimit"
                visible: panel.info.limit !== undefined
                Layout.fillWidth: true
                Layout.topMargin: 25
                Layout.preferredHeight: 50
                activeFocusOnTab: true
                onActiveFocusChanged: if (activeFocus && view.contentItem)
                    view.contentItem.contentY = Math.max(0, y + height - view.availableHeight)
                Accessible.role: Accessible.CheckBox
                Accessible.name: qsTr("Limite de carga")
                Accessible.description: qsTr("Ativar ou desativar o limite suportado")
                Accessible.checked: panel.info.limit === true
                Accessible.onPressAction: panel.requested("limit")
                Keys.onSpacePressed: panel.requested("limit")
                Keys.onReturnPressed: panel.requested("limit")
                Keys.onEnterPressed: panel.requested("limit")
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton
                    onClicked: panel.requested("limit")
                }
                Text { anchors.left: parent.left; anchors.top: parent.top; text: qsTr("Limite de carga"); color: DesktopTheme.colors.muted; font.family: panel.fontFamily; font.pixelSize: 13 }
                Text { anchors.right: parent.right; anchors.top: parent.top; text: panel.info.once ? qsTr("Carga completa única") : panel.info.limit ? panel.info.end + "%" : qsTr("Desativado"); color: DesktopTheme.colors.accent; font.family: "monospace"; font.pixelSize: 13 }
                Rectangle {
                    anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                    height: 5; color: DesktopTheme.colors.divider
                    Rectangle { height: parent.height; width: panel.info.limit ? parent.width * Math.max(0, Math.min(100, panel.info.end ?? 0)) / 100 : 0; color: DesktopTheme.colors.accent }
                    Rectangle {
                        visible: panel.info.limit === true
                        width: 12; height: 12; y: -3.5
                        x: Math.max(0, Math.min(parent.width - width, parent.width * (panel.info.end ?? 0) / 100 - width / 2))
                        color: DesktopTheme.colors.frame; border.width: 2; border.color: DesktopTheme.colors.accent
                    }
                }
                Rectangle { anchors.fill: parent; color: "transparent"; visible: limitSection.activeFocus; border.color: DesktopTheme.colors.accent; border.width: 1 }
            }
            Text {
                Layout.fillWidth: true
                Layout.topMargin: visible ? 8 : 0
                text: panel.info.error || ""
                visible: text !== ""
                wrapMode: Text.Wrap
                font.family: panel.fontFamily
                font.pixelSize: 12
                color: DesktopTheme.colors.accent
            }
        }
    }
}
