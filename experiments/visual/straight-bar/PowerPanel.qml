pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

Popup {
    id: panel
    required property var dataSource
    required property string fontFamily
    required property string iconFamily
    property bool allowExample: false
    signal requested(string action)
    readonly property bool compact: width < 360
    readonly property int preferredWidth: 384
    readonly property int preferredHeight: Math.ceil(powerLayout.implicitHeight + 2 * padding)
    readonly property var info: dataSource
    readonly property bool adjustable: info.chargeMinimum !== undefined
    readonly property bool battery: info.percent !== undefined
    readonly property bool hasProfiles: (info.profiles || []).length > 0
    readonly property var names: ({"power-saver": qsTr("Economia"), "balanced": qsTr("Equilibrado"), "performance": qsTr("Desempenho")})
    readonly property string statusText: {
        if (info.atLimit) return qsTr("limite de carga atingido")
        const states = ["", qsTr("carregando"), qsTr("em uso"), qsTr("vazia"), qsTr("carga completa"), qsTr("carga pausada"), qsTr("em espera")]
        const minutes = Math.ceil((info.seconds || 0) / 60)
        const duration = minutes ? Math.floor(minutes / 60) + "h" + String(minutes % 60).padStart(2, "0") : ""
        return [states[info.state], duration ? (info.state === 1 ? qsTr("cheia em %1").arg(duration) : qsTr("%1 restantes").arg(duration)) : "", info.watts > 0 ? info.watts + " W" : ""].filter(Boolean).join(" · ")
    }
    objectName: "energyPanel"
    width: Math.min(preferredWidth, (parent?.width ?? preferredWidth + 16) - 16)
    height: Math.min(preferredHeight, (parent?.height ?? preferredHeight + 16) - 16)
    padding: compact ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    closePolicy: Popup.CloseOnEscape
    background: PanelFrame {}
    onAboutToHide: extraMenu.close()
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: extraMenu.open() }

    component ActionButton: Button {
        id: actionButton
        Layout.fillWidth: true
        implicitHeight: Math.max(36, implicitContentHeight + 12)
        background: Rectangle {
            radius: ShellStyle.controlRadius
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
        height: Math.min(parent.height, detailView.bodyHeight + 2 * padding)
        y: (parent.height - height) / 2
        padding: 12
        focus: true
        modal: true
        background: PanelFrame {}
        contentItem: PanelScroll {
            id: detailView

            body: ColumnLayout {
                spacing: 6
                Connections {
                    target: extraMenu
                    function onOpened() {
                        detailView.resetScroll()
                        awake.forceActiveFocus()
                    }
                }
                ActionButton {
                    id: awake
                    objectName: "powerStayAwake"
                    text: panel.info.awake ? qsTr("Desativar manter acordado") : qsTr("Manter acordado")
                    onClicked: { extraMenu.close(); panel.requested("awake") }
                    KeyNavigation.down: once.visible ? once : example.visible ? example : awake
                }
                ActionButton {
                    id: once
                    objectName: "powerOnce"
                    visible: panel.info.once || (!!panel.info.limit && panel.info.source === "ac" && panel.info.percent < 100)
                    text: panel.info.once ? qsTr("Restaurar limite de carga") : qsTr("Carregar até 100% uma vez")
                    onClicked: { extraMenu.close(); panel.requested(panel.info.once ? "limit" : "once") }
                    KeyNavigation.up: awake
                    KeyNavigation.down: example.visible ? example : once
                }
                Text {
                    objectName: "powerHistory"
                    Layout.fillWidth: true
                    visible: panel.battery
                    font.family: panel.fontFamily
                    font.pixelSize: 13
                    color: DesktopTheme.colors.muted
                    wrapMode: Text.Wrap
                    text: qsTr("Saúde da bateria · %1").arg(panel.info.health === undefined ? "—" : panel.info.health + "%")
                        + "\n" + qsTr("Últimas leituras: %1").arg(
                            (panel.info.history || []).slice(-8).map(sample => sample.value + "%").join(" · ") || "—")
                }
                ActionButton {
                    id: example
                    objectName: "powerDesktopExample"
                    visible: panel.allowExample
                    text: panel.battery ? qsTr("Exemplo sem bateria") : qsTr("Exemplo com bateria")
                    KeyNavigation.up: once.visible ? once : awake
                    onClicked: {
                        extraMenu.close()
                        panel.requested("example")
                    }
                }
            }
        }
    }

    contentItem: ColumnLayout {
        id: powerLayout
        spacing: ShellStyle.inlineGap
        Keys.onMenuPressed: extraMenu.open()
        Keys.onPressed: event => {
            if ((event.modifiers & Qt.ShiftModifier) && event.key === Qt.Key_F10) {
                extraMenu.open()
                event.accepted = true
            }
        }

        RowLayout {
            Layout.fillWidth: true

            PanelTitle {
                Layout.fillWidth: true
                title: qsTr("Energia e bateria")
                glyph: Icons.battery
                iconFamily: panel.iconFamily
                fontFamily: panel.fontFamily
            }

            ToolButton {
                id: more
                objectName: "powerMore"
                Layout.preferredWidth: 32
                Layout.preferredHeight: 30
                Accessible.name: qsTr("Mais opções de energia")
                onActiveFocusChanged: if (activeFocus) view.resetScroll()
                onClicked: extraMenu.open()
                Keys.onReturnPressed: click()
                Keys.onEnterPressed: click()

                background: Rectangle {
                    radius: ShellStyle.controlRadius
                    color: more.hovered || more.activeFocus ? DesktopTheme.colors.tile : "transparent"
                    border.color: DesktopTheme.colors.accent
                    border.width: more.activeFocus ? ShellStyle.focusStroke : 0
                }

                contentItem: Text {
                    text: "•••"
                    font.pixelSize: ShellStyle.captionSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: DesktopTheme.colors.muted
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: ShellStyle.inlineGap

            Text {
                objectName: "powerPercentage"
                Layout.fillWidth: !panel.battery
                text: panel.battery ? panel.info.percent + "%"
                    : panel.info.source ? qsTr("Alimentação CA") : qsTr("Energia indisponível")
                color: DesktopTheme.colors.foreground
                font.family: panel.fontFamily
                font.pixelSize: panel.battery ? (panel.compact ? 26 : 34) : ShellStyle.textSize
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: panel.battery
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    visible: Boolean(text)
                    text: panel.info.source === "ac" ? qsTr("Na tomada")
                        : panel.info.source === "battery" ? qsTr("Na bateria") : ""
                    color: DesktopTheme.colors.foreground
                    font.family: panel.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                    wrapMode: Text.Wrap
                }

                Text {
                    objectName: "powerStatus"
                    Layout.fillWidth: true
                    visible: Boolean(text)
                    text: panel.statusText
                    color: DesktopTheme.colors.muted
                    font.family: panel.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                    wrapMode: Text.Wrap
                }
            }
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
            Rectangle {
                visible: panel.info.limit === true && !!panel.info.end
                x: Math.max(0, Math.min(parent.width - width, parent.width * (panel.info.end ?? 0) / 100))
                y: -3
                width: 1
                height: 11
                color: DesktopTheme.colors.muted
            }
        }

        PanelScroll {
            id: view
            objectName: "powerScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            Layout.preferredHeight: view.bodyHeight
            body: ColumnLayout {
                spacing: ShellStyle.inlineGap

                Connections {
                    target: panel
                    function onOpened() {
                        for (let i = 0; i < profiles.count; ++i) {
                            const button = profiles.itemAt(i) as Button
                            if (button?.visible && profiles.model[i] === panel.info.profile) {
                                button.forceActiveFocus()
                                return
                            }
                        }
                        more.forceActiveFocus()
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: qsTr("Modo de energia")
                    color: DesktopTheme.colors.muted
                    font.family: panel.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                }
                Text {
                    Layout.fillWidth: true
                    visible: !panel.hasProfiles
                    text: qsTr("Perfis indisponíveis")
                    color: DesktopTheme.colors.muted
                    font.family: panel.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                }
                Rectangle {
                    id: profileGroup
                    objectName: "powerProfileGroup"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    color: DesktopTheme.colors.tile
                    radius: ShellStyle.controlRadius
                    visible: panel.hasProfiles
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
                                id: modeButton
                                required property string modelData
                                required property int index
                                visible: (panel.info.profiles || []).includes(modelData)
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
                                    radius: Math.max(0, ShellStyle.controlRadius - 2)
                                    color: modeButton.modelData === panel.info.profile ? DesktopTheme.colors.selected
                                        : modeButton.hovered ? DesktopTheme.colors.frame : "transparent"
                                    border.color: ShellStyle.menuFocusInk
                                    border.width: modeButton.activeFocus ? ShellStyle.focusStroke : 0

                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 3
                                        width: parent.width - 2 * ShellStyle.rowInset
                                        height: ShellStyle.focusStroke
                                        color: DesktopTheme.colors.accent
                                        visible: modeButton.modelData === panel.info.profile
                                    }
                                }
                                contentItem: Text {
                                    text: panel.names[modeButton.modelData]
                                    font.family: panel.fontFamily
                                    font.pixelSize: ShellStyle.captionSize
                                    font.weight: modeButton.modelData === panel.info.profile ? Font.DemiBold : Font.Normal
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    color: DesktopTheme.colors.foreground
                                }
                            }
                        }
                    }
                }
                Item {
                    id: limitSection
                    readonly property bool showThreshold: panel.adjustable || panel.info.limit === true
                    objectName: "powerChargeLimit"
                    visible: panel.info.limit !== undefined
                    Layout.fillWidth: true
                    Layout.preferredHeight: showThreshold ? limitLabels.implicitHeight + 33
                        : Math.max(28, limitLabels.implicitHeight)
                    activeFocusOnTab: !panel.adjustable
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
                            font.family: panel.fontFamily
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
                        visible: !panel.adjustable && limitSection.showThreshold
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
                IdleSettings {
                    Layout.fillWidth: true
                    visible: panel.info.saver !== undefined
                    info: panel.info
                    fontFamily: panel.fontFamily
                    iconFamily: panel.iconFamily
                    onRequested: action => panel.requested(action)
                }
                Text {
                    Layout.fillWidth: true
                    text: panel.info.error || ""
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    font.family: panel.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                    color: DesktopTheme.colors.warning
                    textFormat: Text.PlainText
                }
            }
        }
    }
}
