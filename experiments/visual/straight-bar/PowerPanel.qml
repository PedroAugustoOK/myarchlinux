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
    readonly property bool adjustable: info.chargeMinimum !== undefined
    readonly property bool battery: info.percent !== undefined
    readonly property var names: ({"power-saver": qsTr("economia"), "balanced": qsTr("equilibrado"), "performance": qsTr("desempenho")})
    readonly property string statusText: {
        if (info.atLimit) return qsTr("limite de carga atingido")
        const states = ["", qsTr("carregando"), qsTr("em uso"), qsTr("vazia"), qsTr("carga completa"), qsTr("carga pausada"), qsTr("em espera")]
        const minutes = Math.ceil((info.seconds || 0) / 60)
        const duration = minutes ? Math.floor(minutes / 60) + "h" + String(minutes % 60).padStart(2, "0") : ""
        return [states[info.state], duration ? (info.state === 1 ? qsTr("cheia em %1").arg(duration) : qsTr("%1 restantes").arg(duration)) : "", info.watts > 0 ? info.watts + " W" : ""].filter(Boolean).join(" · ")
    }
    padding: 20
    focus: true
    closePolicy: Popup.CloseOnEscape
    background: PanelFrame {}
    function focusProfile() {
        for (let i = 0; i < profiles.count; ++i) {
            const button = profiles.itemAt(i)
            if (button?.visible && button.modelData === info.profile) {
                button.forceActiveFocus()
                return
            }
        }
        more.forceActiveFocus()
    }
    onOpened: focusProfile()
    onAboutToHide: extraMenu.close()
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: extraMenu.open() }

    component ActionButton: Button {
        id: actionButton
        Layout.fillWidth: true
        implicitHeight: Math.max(36, implicitContentHeight + 12)
        background: Rectangle {
            color: actionButton.hovered || actionButton.activeFocus ? DesktopTheme.colors.selected : DesktopTheme.colors.tile
        }
        contentItem: Text {
            text: actionButton.text
            font.family: panel.fontFamily
            font.pixelSize: 14
            color: DesktopTheme.colors.foreground
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.Wrap
        }
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
    }

    Popup {
        id: extraMenu
        objectName: "powerExtraMenu"
        parent: panel.contentItem
        width: parent.width
        height: Math.min(parent.height, details.implicitHeight + 2 * padding)
        y: (parent.height - height) / 2
        padding: 12
        focus: true
        modal: true
        background: PanelFrame {}
        onOpened: {
            detailView.contentItem.contentY = 0
            awake.forceActiveFocus()
        }
        contentItem: ScrollView {
            id: detailView
            clip: true
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            ColumnLayout {
                id: details
                width: detailView.availableWidth
                spacing: 6
                ActionButton {
                    id: awake
                    objectName: "powerStayAwake"
                    text: panel.info.awake ? qsTr("Desativar manter acordado") : qsTr("Manter acordado")
                    onClicked: { extraMenu.close(); panel.requested("awake") }
                    KeyNavigation.down: once.visible ? once : awake
                }
                ActionButton {
                    id: once
                    objectName: "powerOnce"
                    visible: panel.info.once || (!!panel.info.limit && panel.info.source === "ac" && panel.info.percent < 100)
                    text: panel.info.once ? qsTr("Restaurar limite de carga") : qsTr("Carregar até 100% uma vez")
                    onClicked: { extraMenu.close(); panel.requested(panel.info.once ? "limit" : "once") }
                    KeyNavigation.up: awake
                }
                Text {
                    objectName: "powerHistory"
                    Layout.fillWidth: true
                    visible: panel.battery
                    font.family: panel.fontFamily
                    font.pixelSize: 13
                    color: DesktopTheme.colors.muted
                    wrapMode: Text.Wrap
                    text: qsTr("Saúde da bateria: %1%").arg(panel.info.health ?? "—")
                        + "\n" + qsTr("Últimas leituras: %1").arg(
                            (panel.info.history || []).slice(-8).map(sample => sample.value + "%").join(" · ") || "—")
                }
            }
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
                    visible: panel.info.state === 1 && !panel.info.atLimit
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
                ToolButton {
                    id: more
                    onActiveFocusChanged: if (activeFocus) view.contentItem.contentY = 0
                    objectName: "powerMore"
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    Accessible.name: qsTr("Mais opções de energia")
                    onClicked: extraMenu.open()
                    Keys.onReturnPressed: click()
                    Keys.onEnterPressed: click()
                    background: Rectangle {
                        color: more.hovered || more.activeFocus ? DesktopTheme.colors.tile : "transparent"
                    }
                    contentItem: Text {
                        text: "•••"
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        color: DesktopTheme.colors.muted
                    }
                }
            }
            Text {
                objectName: "powerStatus"
                Layout.fillWidth: true
                Layout.topMargin: 3
                visible: text !== ""
                text: panel.statusText
                wrapMode: Text.Wrap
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
                    visible: panel.info.limit === true && !!panel.info.end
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
                visible: (panel.info.profiles || []).length > 0
                Accessible.role: Accessible.Grouping
                Accessible.name: qsTr("Modo de energia")
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 0
                    Repeater {
                        id: profiles
                        // Keep focus when the adapter refreshes its JSON snapshot.
                        model: ["power-saver", "balanced", "performance"]
                        Button {
                            required property string modelData
                            required property int index
                            visible: (panel.info.profiles || []).includes(modelData)
                            onActiveFocusChanged: if (activeFocus) view.contentItem.contentY = Math.max(0, profileGroup.y + profileGroup.height - view.availableHeight)
                            function move(step) {
                                for (let n = 1; n <= profiles.count; ++n) {
                                    const next = profiles.itemAt((index + step * n + profiles.count) % profiles.count)
                                    if (next.visible) { next.forceActiveFocus(); return }
                                }
                            }
                            Keys.onLeftPressed: move(-1)
                            Keys.onRightPressed: move(1)
                            Keys.onReturnPressed: click()
                            Keys.onEnterPressed: click()
                            Accessible.checkable: true
                            Accessible.checked: modelData === panel.info.profile
                            objectName: "powerProfile-" + modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Accessible.name: panel.names[modelData] || modelData
                            onClicked: panel.requested(modelData)
                            background: Rectangle {
                                color: parent.modelData === panel.info.profile ? DesktopTheme.colors.frame : "transparent"
                                border.color: parent.visualFocus ? DesktopTheme.colors.accent : DesktopTheme.colors.border
                                border.width: parent.modelData === panel.info.profile || parent.visualFocus || parent.hovered ? 1 : 0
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
                Layout.preferredHeight: limitLabels.implicitHeight + 33
                activeFocusOnTab: !panel.adjustable
                onActiveFocusChanged: if (activeFocus && view.contentItem)
                    view.contentItem.contentY = Math.max(0, y + height - view.availableHeight)
                Accessible.ignored: panel.adjustable
                Accessible.role: Accessible.CheckBox
                Accessible.name: qsTr("Limite de carga")
                Accessible.description: qsTr("Ativar ou desativar o limite suportado")
                Accessible.checked: panel.info.limit === true
                Accessible.onPressAction: panel.requested("limit")
                Keys.enabled: !panel.adjustable
                Keys.onSpacePressed: panel.requested("limit")
                Keys.onReturnPressed: panel.requested("limit")
                Keys.onEnterPressed: panel.requested("limit")
                MouseArea {
                    anchors.fill: parent
                    enabled: !panel.adjustable
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    ToolTip.visible: containsMouse && !extraMenu.visible
                    ToolTip.delay: 450
                    ToolTip.text: panel.info.limit ? qsTr("Desativar limite") : qsTr("Ativar limite")
                    acceptedButtons: Qt.LeftButton
                    onClicked: panel.requested("limit")
                }
                RowLayout {
                    id: limitLabels
                    anchors.left: parent.left
                    anchors.right: parent.right
                    Text {
                        text: qsTr("Limite de carga")
                        color: DesktopTheme.colors.muted
                        font.family: panel.fontFamily
                        font.pixelSize: 13
                    }
                    Text {
                        objectName: "powerLimitValue"
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignRight
                        wrapMode: Text.Wrap
                        text: panel.adjustable && (threshold.pressed || applyDelay.running) ? Math.round(threshold.value) + "%" :
                            panel.info.once ? qsTr("Carga única") : panel.adjustable ? Math.round(threshold.value) + "%" : panel.info.limit ?
                            (panel.info.end ? panel.info.end + "%" : qsTr("Ativado")) : qsTr("Desativado")
                        color: DesktopTheme.colors.accent
                        font.family: "monospace"
                        font.pixelSize: 13
                    }
                }
                Slider {
                    id: threshold
                    objectName: "powerThreshold"
                    visible: panel.adjustable
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: -9
                    height: 24
                    padding: 0
                    from: panel.info.chargeMinimum ?? 30
                    to: 100
                    stepSize: 1
                    snapMode: Slider.SnapAlways
                    value: panel.info.end ?? 100
                    Connections {
                        target: panel
                        function onDataSourceChanged() {
                            if (!threshold.pressed && !applyDelay.running)
                                threshold.value = panel.dataSource.end ?? 100
                        }
                    }
                    Accessible.name: qsTr("Limite de carga em porcentagem")
                    hoverEnabled: true
                    ToolTip.visible: hovered && !pressed && !extraMenu.visible
                    ToolTip.delay: 500
                    ToolTip.text: qsTr("%1% a 100% · 100% desativa o limite").arg(from)
                    onActiveFocusChanged: if (activeFocus)
                        view.contentItem.contentY = Math.max(0, limitSection.y + limitSection.height + 10 - view.availableHeight)
                    onMoved: applyDelay.restart()
                    onPressedChanged: if (!pressed && applyDelay.running) applyDelay.restart()
                    Timer {
                        id: applyDelay
                        interval: 200
                        onTriggered: {
                            if (threshold.pressed) { restart(); return }
                            const target = Math.round(threshold.value)
                            if (panel.adjustable && target !== panel.info.end)
                                panel.requested("charge:" + target)
                        }
                    }
                    background: Rectangle {
                        x: 0
                        y: (threshold.height - height) / 2
                        width: threshold.width
                        height: 5
                        color: DesktopTheme.colors.divider
                        Rectangle {
                            width: threshold.handle.x + threshold.handle.width / 2
                            height: parent.height
                            color: DesktopTheme.colors.accent
                        }
                    }
                    handle: Rectangle {
                        width: 12
                        height: 12
                        x: threshold.visualPosition * (threshold.availableWidth - width)
                        y: (threshold.height - height) / 2
                        color: threshold.pressed ? DesktopTheme.colors.accent : DesktopTheme.colors.frame
                        border.width: 2
                        border.color: DesktopTheme.colors.accent
                    }
                }
                Rectangle {
                    visible: !panel.adjustable
                    anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                    height: 5; color: DesktopTheme.colors.divider
                    Rectangle { height: parent.height; width: panel.info.limit ? parent.width * Math.max(0, Math.min(100, panel.info.end ?? 0)) / 100 : 0; color: DesktopTheme.colors.accent }
                    Rectangle {
                        visible: panel.info.limit === true && !!panel.info.end
                        width: 12; height: 12; y: -3.5
                        x: Math.max(0, Math.min(parent.width - width, parent.width * (panel.info.end ?? 0) / 100 - width / 2))
                        color: DesktopTheme.colors.frame; border.width: 2; border.color: DesktopTheme.colors.accent
                    }
                }
                Rectangle { anchors.fill: parent; color: "transparent"; visible: limitSection.activeFocus || threshold.visualFocus; border.color: DesktopTheme.colors.accent; border.width: 1 }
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
