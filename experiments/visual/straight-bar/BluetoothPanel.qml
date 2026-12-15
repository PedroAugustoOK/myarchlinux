pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import "appearance"
import "ShellIcons.js" as Icons

RadioPanel {
    id: bluetooth

    objectName: "bluetoothPanel"
    radioName: "Bluetooth"
    title: selectedDevice?.name ?? radioName
    glyph: Icons.bluetooth
    disabledGlyph: "\ue1a9"
    disabledTitle: bluetoothStatus && !bluetoothStatus.available ? qsTr("Bluetooth indisponível") : qsTr("Bluetooth desativado")
    disabledMessage: !bluetoothStatus ? qsTr("Ative para conectar dispositivos.")
        : bluetoothStatus.available ? qsTr("O rádio está desligado.") : qsTr("Nenhum adaptador disponível.")
    radioEnabled: bluetoothStatus ? bluetoothStatus.enabled : true
    radioWritable: !bluetoothStatus || (liveControls && !busy)
    statusMessage: bluetoothStatus?.message || notice
    titleLineLimit: showBack ? 2 : 1
    onPowerRequested: value => {
        if (bluetoothStatus)
            bluetoothStatus.setPower(value)
        else
            radioEnabled = value
    }
    showBack: selectedDevice !== null
    padding: width < preferredWidth ? ShellStyle.compactInset : ShellStyle.panelInset
    closePolicy: confirmingForget ? Popup.NoAutoClose : Popup.CloseOnEscape

    property var bluetoothStatus: null
    property string selectedName
    property string notice
    property bool confirmingForget: false
    readonly property bool liveControls: bluetoothStatus?.writable === true
    readonly property bool busy: bluetoothStatus?.busy ?? false
    readonly property bool pairingSelectedDevice: showBack && bluetoothStatus?.pairingDevice === selectedName
    readonly property string prompt: pairingSelectedDevice ? bluetoothStatus.prompt : ""
    readonly property bool canAnswerPrompt: prompt !== "" && prompt !== "display"
    readonly property int deviceRowHeight: width < preferredWidth
        ? ShellStyle.compactResultRowHeight : ShellStyle.resultRowHeight
    signal deviceFocusRequested(string deviceName)
    signal forgetFocusRequested(bool confirming)
    property var demoDevices: [
        { name: "Fones Aurora", kind: "Fones de ouvido", state: "connected", glyph: "\uf01f", battery: 82 },
        { name: "Fones Mini", kind: "Fones de ouvido", state: "connected", glyph: "\uf003", battery: 64 },
        { name: "Controle Demo", kind: "Controle", state: "paired", glyph: "\uea28" },
        { name: "Mouse Demo", kind: "Mouse", state: "connecting", glyph: "\ue323" },
        { name: "Teclado Demo", kind: "Teclado", state: "failed", glyph: "\ue312" },
        { name: "Telefone Demo", kind: "Smartphone", state: "available", glyph: "\ue7ba" },
        { name: "Controle sem fio", kind: "Controle", state: "available", glyph: "\uea28" }
    ]

    readonly property var devices: bluetoothStatus
        ? bluetoothStatus.entries.map(entry => ({
            id: entry.id ?? entry.name,
            name: entry.name,
            state: entry.connected ? "connected" : entry.known === false ? "available" : "known",
            glyph: entry.icon === "input-mouse" ? "\ue323"
                : entry.icon === "input-keyboard" ? "\ue312" : bluetooth.glyph,
            blocked: entry.blocked ?? false,
            trusted: entry.trusted,
            known: entry.known,
            battery: entry.battery
        }))
        : demoDevices
    readonly property var selectedDevice: devices.find(device => deviceKey(device) === selectedName) ?? null
    readonly property int connectedCount: devices.filter(device => device.state === "connected").length
    readonly property var knownDevices: devices.filter(device => device.state !== "available")
    readonly property var nearbyDevices: devices.filter(device => device.state === "available")
    readonly property var deviceGroups: [
        { title: qsTr("Conhecidos"), devices: knownDevices },
        { title: qsTr("Próximos"), devices: nearbyDevices }
    ].filter(group => group.devices.length > 0 ||
        (group.title === qsTr("Próximos") && bluetoothStatus?.scanning))

    onBackRequested: {
        if (pairingSelectedDevice)
            bluetoothStatus.cancelPairing()
        if (confirmingForget)
            cancelForget()
        else
            showOverview()
    }
    onClosed: {
        bluetoothStatus?.endDiscovery?.()
        bluetoothStatus?.cancelPairing?.()
    }
    ListModel { id: knownRows }
    ListModel { id: nearbyRows }
    Component.onCompleted: syncDevices()
    onDevicesChanged: syncDevices()
    onAboutToShow: {
        notice = ""
        selectedName = ""
        confirmingForget = false
    }
    onRadioEnabledChanged: {
        if (!radioEnabled) {
            selectedName = ""
            confirmingForget = false
            notice = ""
        }
    }

    function showOverview() {
        const previousDevice = selectedName
        selectedName = ""
        confirmingForget = false
        resetScroll()
        restoreDeviceFocus(previousDevice)
    }

    function resetMissingDevice(): void {
        if (selectedName && !selectedDevice)
            showOverview()
    }

    function syncDeviceRows(model: ListModel, entries: var): void {
        const keys = entries.map(device => deviceKey(device))
        for (let index = 0; index < keys.length; ++index) {
            let previous = index
            while (previous < model.count && model.get(previous).deviceId !== keys[index])
                previous++
            if (previous === model.count)
                model.insert(index, { deviceId: keys[index] })
            else if (previous !== index)
                model.move(previous, index, 1)
        }
        if (model.count > keys.length)
            model.remove(keys.length, model.count - keys.length)
    }

    function syncDevices(): void {
        const focused = contentItem?.Window.window?.activeFocusItem
        const key = focused?.bluetoothDeviceKey
        syncDeviceRows(knownRows, devices.filter(device => device.state !== "available"))
        syncDeviceRows(nearbyRows, devices.filter(device => device.state === "available"))
        if (key && contentItem?.Window.window?.activeFocusItem !== focused)
            restoreDeviceFocus(key)
        Qt.callLater(resetMissingDevice)
    }

    function focusAdjacentDevice(key: string, offset: int): bool {
        const keys = knownDevices.concat(nearbyDevices).map(device => deviceKey(device))
        const current = keys.indexOf(key)
        const next = key === "" ? 0 : current + offset
        if ((key !== "" && current < 0) || next < 0 || next >= keys.length)
            return false
        deviceFocusRequested(keys[next])
        return true
    }

    function restoreDeviceFocus(name: string) {
        // A device can move to a different group and get a new row.
        Qt.callLater(() => {
            if (!bluetooth.visible || bluetooth.showBack)
                return
            bluetooth.focusHeader()
            bluetooth.deviceFocusRequested(name)
        })
    }

    function deviceKey(device: var): string {
        return device.id ?? device.name
    }

    function showDevice(name: string) {
        selectedName = name
        confirmingForget = false
        notice = ""
        resetScroll()
        focusHeader()
    }

    function cancelForget(): void {
        confirmingForget = false
        Qt.callLater(() => { if (showBack && !confirmingForget) forgetFocusRequested(false) })
    }

    function requestForget(): void {
        confirmingForget = true
        Qt.callLater(() => { if (showBack && confirmingForget) forgetFocusRequested(true) })
    }

    function forgetSelectedDevice(): void {
        if (!confirmingForget || !selectedDevice || busy || (bluetoothStatus && !liveControls))
            return
        if (bluetoothStatus)
            bluetoothStatus.deviceAction(deviceKey(selectedDevice), "forget")
        else
            demoDevices = demoDevices.filter(device => deviceKey(device) !== selectedName)
        showOverview()
    }

    function stateLabel(device: var): string {
        switch (device.state) {
        case "connected":
            return device.battery === undefined ? qsTr("Conectado") : qsTr("Conectado · %1%").arg(device.battery)
        case "connecting": return qsTr("Conectando…")
        case "failed": return qsTr("Falha na conexão")
        case "paired": return qsTr("Pareado")
        case "known": return qsTr("Desconectado")
        default: return device.kind || qsTr("Disponível")
        }
    }

    function stateColor(state: string): color {
        switch (state) {
        case "connected": return DesktopTheme.colors.success
        case "failed": return DesktopTheme.colors.error
        case "connecting": return accent
        default: return muted
        }
    }

    function actionLabel(state: string): string {
        switch (state) {
        case "connected": return qsTr("Desconectar")
        case "connecting": return qsTr("Cancelar")
        case "failed": return qsTr("Tentar novamente")
        case "available": return qsTr("Parear")
        default: return qsTr("Conectar")
        }
    }

    function applyDeviceAction(device: var) {
        if (!device)
            return
        if (bluetoothStatus) {
            if (pairingSelectedDevice) {
                bluetoothStatus.cancelPairing()
                return
            }
            const action = device.state === "connected" ? "disconnect" : device.state === "available" ? "pair" : "connect"
            bluetoothStatus.deviceAction(device.id, action)
            return
        }

        // The preview moves a device between groups by changing its fixture state.
        const nextState = ["connected", "connecting", "available"].includes(device.state) ? "paired" : "connected"
        demoDevices = demoDevices.map(entry => entry.name === device.name
            ? Object.assign({}, entry, { state: nextState }) : entry)
    }

    function deviceFacts(device: var): var {
        if (!device)
            return []
        const status = device.state === "connected" ? qsTr("Conectado") : stateLabel(device)
        const facts = [[qsTr("Estado"), device.blocked ? qsTr("Bloqueado pelo BlueZ") : status]]
        if (device.kind)
            facts.push([qsTr("Tipo"), device.kind])
        if (device.state === "connected" && device.battery !== undefined)
            facts.push([qsTr("Bateria"), device.battery + "%"])
        return facts
    }

    body: ColumnLayout {
        spacing: ShellStyle.inlineGap

        Keys.onEscapePressed: event => {
            if (bluetooth.confirmingForget)
                bluetooth.cancelForget()
            else
                event.accepted = false
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: !bluetooth.showBack
            spacing: ShellStyle.rowGap

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: bluetooth.knownDevices.length ? qsTr("Conhecidos") : qsTr("Dispositivos")
                    color: bluetooth.muted
                    font.family: bluetooth.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                    font.weight: Font.DemiBold
                }
                PanelButton {
                    objectName: "bluetoothScan"
                    visible: !bluetooth.bluetoothStatus || bluetooth.liveControls
                    implicitHeight: 34
                    text: bluetooth.bluetoothStatus?.scanning ? qsTr("Parar busca") : qsTr("Buscar")
                    glyph: Icons.update
                    glyphColor: bluetooth.accent
                    Accessible.name: bluetooth.bluetoothStatus?.scanning ? qsTr("Parar busca") : qsTr("Buscar dispositivos")
                    Keys.onDownPressed: event => event.accepted = bluetooth.focusAdjacentDevice("", 1)
                    onClicked: {
                        if (bluetooth.bluetoothStatus) {
                            bluetooth.bluetoothStatus.toggleDiscovery()
                            return
                        }
                        const count = bluetooth.devices.filter(device => device.state === "available").length
                        bluetooth.notice = qsTr("Busca na prévia · disponíveis: %1").arg(count)
                    }
                }
            }

            Repeater {
                model: 2

                ColumnLayout {
                    id: group

                    required property int index
                    readonly property bool nearby: index === 1
                    readonly property ListModel rows: nearby ? nearbyRows : knownRows
                    Layout.fillWidth: true
                    visible: rows.count > 0 || nearby && bluetooth.bluetoothStatus?.scanning === true
                    spacing: ShellStyle.rowGap

                    PanelDivider { visible: group.nearby && knownRows.count > 0 }

                    RowLayout {
                        Layout.fillWidth: true
                        visible: group.nearby

                        Text {
                            Layout.fillWidth: true
                            text: bluetooth.bluetoothStatus?.scanning ? qsTr("Buscando dispositivos…") : qsTr("Próximos")
                            color: bluetooth.muted
                            font.family: bluetooth.fontFamily
                            font.pixelSize: ShellStyle.captionSize
                            font.weight: Font.DemiBold
                        }
                    }

                    Repeater {
                        model: group.rows

                        RowLayout {
                            id: deviceRow
                            required property string deviceId
                            readonly property var device: bluetooth.devices.find(item => bluetooth.deviceKey(item) === deviceId)
                            readonly property bool connected: device?.state === "connected"
                            readonly property bool hasBattery: connected && device?.battery !== undefined

                            Layout.fillWidth: true
                            visible: !!device
                            spacing: ShellStyle.rowGap

                            PanelButton {
                                id: detailsButton
                                readonly property string bluetoothDeviceKey: deviceRow.deviceId
                                objectName: "bluetoothDevice-" + (deviceRow.device?.name ?? "")
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: bluetooth.deviceRowHeight
                                text: deviceRow.device?.name ?? ""
                                detail: deviceRow.connected ? qsTr("Conectado")
                                    : deviceRow.device ? bluetooth.stateLabel(deviceRow.device) : ""
                                detailColor: selected ? bluetooth.foreground : bluetooth.stateColor(deviceRow.device?.state ?? "")
                                glyph: deviceRow.device?.glyph ?? ""
                                enabled: !bluetooth.bluetoothStatus || bluetooth.liveControls
                                trailing: deviceRow.hasBattery ? deviceRow.device.battery + "%" : ""
                                trailingColor: bluetooth.foreground
                                trailingPixelSize: ShellStyle.captionSize
                                selected: deviceRow.connected
                                emphasizeSelection: true
                                Accessible.description: deviceRow.device ? bluetooth.stateLabel(deviceRow.device) : ""
                                Keys.onUpPressed: event => event.accepted = bluetooth.focusAdjacentDevice(deviceRow.deviceId, -1)
                                Keys.onDownPressed: event => event.accepted = bluetooth.focusAdjacentDevice(deviceRow.deviceId, 1)
                                onClicked: bluetooth.showDevice(deviceRow.deviceId)

                                Connections {
                                    target: bluetooth
                                    function onDeviceFocusRequested(deviceName) {
                                        if (detailsButton.enabled && deviceName === deviceRow.deviceId)
                                            detailsButton.forceActiveFocus()
                                    }
                                }
                            }

                            PanelButton {
                                objectName: "bluetoothRetry-" + (deviceRow.device?.name ?? "")
                                Layout.fillHeight: true
                                visible: !bluetooth.bluetoothStatus && deviceRow.device?.state === "failed"
                                text: qsTr("Repetir")
                                Accessible.name: qsTr("Tentar novamente: %1").arg(deviceRow.device?.name ?? "")
                                onClicked: {
                                    bluetooth.applyDeviceAction(deviceRow.device)
                                    bluetooth.restoreDeviceFocus(deviceRow.deviceId)
                                }
                            }
                        }
                    }
                }
            }

            Text {
                objectName: "bluetoothEmpty"
                Layout.fillWidth: true
                visible: bluetooth.deviceGroups.length === 0
                text: bluetooth.bluetoothStatus
                    ? qsTr("Nenhum dispositivo conhecido ou conectado.") : qsTr("Nenhum dispositivo na prévia.")
                color: bluetooth.muted
                font.family: bluetooth.fontFamily
                font.pixelSize: ShellStyle.captionSize
                wrapMode: Text.WordWrap
            }

        }

        ColumnLayout {
            id: deviceDetails
            objectName: "bluetoothDetails"
            Layout.fillWidth: true
            visible: bluetooth.showBack
            spacing: ShellStyle.inlineGap
            property string promptedDevice

            Connections {
                target: bluetooth
                function onPromptChanged() {
                    const device = bluetooth.prompt ? bluetooth.selectedName : deviceDetails.promptedDevice
                    deviceDetails.promptedDevice = bluetooth.prompt ? device : ""
                    if (!device)
                        return
                    Qt.callLater(() => {
                        if (!bluetooth.opened || bluetooth.selectedName !== device || bluetooth.confirmingForget)
                            return
                        if (pairingPin.visible)
                            pairingPin.forceActiveFocus()
                        else if (declinePairing.visible)
                            declinePairing.forceActiveFocus()
                        else if (deviceAction.visible && deviceAction.enabled)
                            deviceAction.forceActiveFocus()
                        else
                            bluetooth.focusHeader()
                    })
                }
            }

            RadioDetails {
                visible: !bluetooth.confirmingForget
                fontFamily: bluetooth.fontFamily
                entries: bluetooth.deviceFacts(bluetooth.selectedDevice)
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: !bluetooth.confirmingForget && bluetooth.prompt !== ""
                spacing: ShellStyle.inlineGap

                Text {
                    Layout.fillWidth: true
                    text: {
                        const code = bluetooth.bluetoothStatus?.code ?? ""
                        switch (bluetooth.prompt) {
                        case "confirm": return qsTr("Confirme se o código %1 aparece no dispositivo.").arg(code)
                        case "display": return qsTr("Digite %1 no outro dispositivo.").arg(code)
                        case "pin":
                        case "passkey": return qsTr("Informe o código exibido no dispositivo.")
                        default: return qsTr("Autorizar este pedido de pareamento?")
                        }
                    }
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    font.family: bluetooth.fontFamily
                    font.pixelSize: ShellStyle.textSize
                    color: bluetooth.foreground
                }

                TextField {
                    id: pairingPin
                    objectName: "bluetoothPairingPin"
                    Layout.fillWidth: true
                    visible: bluetooth.prompt === "pin" || bluetooth.prompt === "passkey"
                    maximumLength: bluetooth.prompt === "passkey" ? 6 : 16
                    implicitHeight: bluetooth.deviceRowHeight
                    echoMode: TextInput.Password
                    font.family: bluetooth.fontFamily
                    font.pixelSize: ShellStyle.textSize
                    validator: RegularExpressionValidator {
                        regularExpression: bluetooth.prompt === "passkey" ? /^[0-9]{1,6}$/ : /^.{1,16}$/
                    }
                    background: Rectangle {
                        color: DesktopTheme.colors.tile
                        border.color: pairingPin.activeFocus ? bluetooth.accent : DesktopTheme.colors.border
                        border.width: pairingPin.activeFocus ? ShellStyle.focusStroke : 1
                    }
                    Accessible.name: qsTr("Código de pareamento")
                    onVisibleChanged: if (!visible) clear()
                    onAccepted: {
                        if (acceptableInput)
                            bluetooth.bluetoothStatus.answer(true, text)
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: bluetooth.canAnswerPrompt
                    PanelButton {
                        id: declinePairing
                        objectName: "bluetoothPairingDecline"
                        Layout.fillWidth: true
                        text: qsTr("Recusar")
                        Keys.onRightPressed: if (acceptPairing.enabled) acceptPairing.forceActiveFocus()
                        onClicked: bluetooth.bluetoothStatus.answer(false, "")
                    }
                    PanelButton {
                        id: acceptPairing
                        objectName: "bluetoothPairingAccept"
                        Layout.fillWidth: true
                        text: qsTr("Confirmar")
                        enabled: !pairingPin.visible || pairingPin.acceptableInput
                        Keys.onLeftPressed: declinePairing.forceActiveFocus()
                        onClicked: bluetooth.bluetoothStatus.answer(true, pairingPin.text)
                    }
                }
            }

            PanelButton {
                Layout.fillWidth: true
                visible: !bluetooth.confirmingForget && bluetooth.liveControls && bluetooth.selectedDevice?.known === true
                enabled: !bluetooth.busy
                text: bluetooth.selectedDevice?.trusted ? qsTr("Revogar confiança") : qsTr("Confiar no dispositivo")
                onClicked: bluetooth.bluetoothStatus.toggleTrust(bluetooth.selectedDevice.id)
            }

            RowLayout {
                Layout.fillWidth: true
                visible: !bluetooth.confirmingForget && (!bluetooth.bluetoothStatus || bluetooth.liveControls)
                    && bluetooth.selectedDevice !== null && !bluetooth.canAnswerPrompt

                PanelButton {
                    id: deviceAction
                    objectName: "bluetoothDeviceAction"
                    Layout.fillWidth: true
                    enabled: (!bluetooth.busy && !bluetooth.selectedDevice?.blocked) || bluetooth.pairingSelectedDevice
                    text: bluetooth.pairingSelectedDevice ? qsTr("Cancelar pareamento")
                        : bluetooth.actionLabel(bluetooth.selectedDevice?.state ?? "")
                    fill: bluetooth.raised
                    onClicked: bluetooth.applyDeviceAction(bluetooth.selectedDevice)
                }
                PanelButton {
                    id: forgetButton
                    objectName: "bluetoothForget"
                    visible: bluetooth.selectedDevice?.state !== "available"
                    enabled: !bluetooth.busy
                    text: qsTr("Esquecer")
                    textColor: DesktopTheme.colors.error
                    onClicked: bluetooth.requestForget()
                    Connections {
                        target: bluetooth
                        function onForgetFocusRequested(confirming) {
                            if (!confirming && forgetButton.visible && forgetButton.enabled)
                                forgetButton.forceActiveFocus()
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: bluetooth.confirmingForget
                spacing: ShellStyle.inlineGap

                Text {
                    Layout.fillWidth: true
                    text: qsTr("Esquecer este dispositivo?")
                    font.family: bluetooth.fontFamily
                    font.pixelSize: ShellStyle.textSize
                    color: bluetooth.foreground
                    wrapMode: Text.Wrap
                }
                RowLayout {
                    Layout.fillWidth: true
                    PanelButton {
                        id: keepDevice
                        objectName: "bluetoothKeep"
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        text: qsTr("Manter")
                        onClicked: bluetooth.cancelForget()
                        Keys.onRightPressed: if (removeDevice.enabled) removeDevice.forceActiveFocus()
                        Connections {
                            target: bluetooth
                            function onForgetFocusRequested(confirming) {
                                if (confirming && keepDevice.visible)
                                    keepDevice.forceActiveFocus()
                            }
                        }
                    }
                    PanelButton {
                        id: removeDevice
                        objectName: "bluetoothConfirmForget"
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        text: qsTr("Esquecer")
                        enabled: !bluetooth.busy && (!bluetooth.bluetoothStatus || bluetooth.liveControls)
                        textColor: enabled ? DesktopTheme.colors.error : bluetooth.muted
                        Keys.onLeftPressed: keepDevice.forceActiveFocus()
                        onClicked: bluetooth.forgetSelectedDevice()
                    }
                }
            }
        }
    }

    component PanelButton: RadioRow {
        fontFamily: bluetooth.fontFamily
        iconFamily: bluetooth.iconFamily
        textPixelSize: ShellStyle.textSize
        glyphPixelSize: ShellStyle.iconSize
        glyphColor: selected ? bluetooth.accent : bluetooth.muted
        implicitHeight: 34
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
    }
}
