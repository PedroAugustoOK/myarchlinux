pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

RadioPanel {
    id: bluetooth

    objectName: "bluetoothPanel"
    radioName: "Bluetooth"
    title: selectedDevice ? qsTr("Detalhes do dispositivo") : radioName
    subtitle: selectedDevice ? selectedDevice.name : ""
    glyph: "\ue1a7"
    disabledGlyph: "\ue1a9"
    disabledTitle: bluetoothStatus && !bluetoothStatus.available ? qsTr("Bluetooth indisponível") : qsTr("Bluetooth desativado")
    disabledMessage: !bluetoothStatus ? qsTr("Ative para conectar dispositivos.")
        : bluetoothStatus.available ? qsTr("O rádio está desligado.") : qsTr("Nenhum adaptador disponível.")
    radioEnabled: bluetoothStatus ? bluetoothStatus.enabled : true
    radioWritable: !bluetoothStatus || (liveControls && !busy)
    statusMessage: bluetoothStatus?.message ?? ""
    onPowerRequested: value => {
        if (bluetoothStatus)
            bluetoothStatus.setPower(value)
        else
            radioEnabled = value
    }
    showBack: selectedDevice !== null
    preferredHeight: showBack ? 360 : Math.min(560, Math.max(190,
        132 + devices.length * 46 + (deviceGroups.length > 1 ? 36 : 0)))

    property var bluetoothStatus: null
    property string selectedName
    property string notice
    property bool confirmingForget: false
    readonly property bool liveControls: bluetoothStatus?.writable === true
    readonly property bool busy: bluetoothStatus?.busy ?? false
    readonly property string prompt: bluetoothStatus?.prompt ?? ""
    signal deviceFocusRequested(string deviceName)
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
    readonly property var deviceGroups: [
        { title: qsTr("Conhecidos"), devices: devices.filter(device => device.state !== "available") },
        { title: qsTr("Próximos"), devices: devices.filter(device => device.state === "available") }
    ].filter(group => group.devices.length > 0 ||
        (group.title === qsTr("Próximos") && bluetoothStatus?.scanning))

    onBackRequested: {
        if (bluetoothStatus?.pairingDevice)
            bluetoothStatus.cancelPairing()
        showOverview()
    }
    onClosed: {
        bluetoothStatus?.endDiscovery?.()
        bluetoothStatus?.cancelPairing?.()
    }
    onDevicesChanged: Qt.callLater(resetMissingDevice)
    onAboutToShow: {
        notice = ""
        selectedName = ""
    }
    onRadioEnabledChanged: {
        if (!radioEnabled) {
            selectedName = ""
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
            if (bluetoothStatus.pairingDevice) {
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
        spacing: 10

        ColumnLayout {
            Layout.fillWidth: true
            visible: !bluetooth.showBack
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: qsTr("Conhecidos")
                    color: bluetooth.muted
                    font.family: bluetooth.fontFamily
                    font.pixelSize: 16
                }
                PanelButton {
                    objectName: "bluetoothScan"
                    visible: !bluetooth.bluetoothStatus || bluetooth.liveControls
                    implicitHeight: 32
                    textPixelSize: 14
                    text: bluetooth.bluetoothStatus?.scanning ? qsTr("Parar") : qsTr("Buscar")
                    glyph: "\uef7a"
                    glyphColor: bluetooth.accent
                    Accessible.name: bluetooth.bluetoothStatus?.scanning ? qsTr("Parar busca") : qsTr("Buscar dispositivos")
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
                model: bluetooth.deviceGroups

                ColumnLayout {
                    id: group

                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        visible: group.modelData.title !== qsTr("Conhecidos")

                        Text {
                            Layout.fillWidth: true
                            text: group.modelData.title
                            color: bluetooth.muted
                            font.family: bluetooth.fontFamily
                            font.pixelSize: 16
                        }
                    }

                    Rectangle {
                        id: scanTrack
                        Layout.fillWidth: true
                        implicitHeight: 2
                        visible: group.modelData.title === qsTr("Próximos") && (bluetooth.bluetoothStatus?.scanning ?? false)
                        color: bluetooth.raised

                        Rectangle {
                            id: scanIndicator
                            width: parent.width / 3
                            height: parent.height
                            color: bluetooth.accent
                            SequentialAnimation on x {
                                running: scanTrack.visible
                                loops: Animation.Infinite
                                NumberAnimation { from: 0; to: scanTrack.width - scanIndicator.width; duration: 1100 }
                                NumberAnimation { from: scanTrack.width - scanIndicator.width; to: 0; duration: 1100 }
                            }
                        }
                    }

                    Repeater {
                        model: group.modelData.devices

                        RowLayout {
                            id: deviceRow
                            required property var modelData
                            readonly property bool connected: modelData.state === "connected"
                            readonly property bool hasBattery: connected && modelData.battery !== undefined

                            Layout.fillWidth: true
                            spacing: 4

                            PanelButton {
                                id: detailsButton
                                objectName: "bluetoothDevice-" + deviceRow.modelData.name
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: deviceRow.modelData.name
                                detail: ["connecting", "failed"].includes(deviceRow.modelData.state) ? bluetooth.stateLabel(deviceRow.modelData) : ""
                                detailColor: bluetooth.stateColor(deviceRow.modelData.state)
                                glyph: deviceRow.modelData.glyph
                                enabled: !bluetooth.bluetoothStatus || bluetooth.liveControls
                                trailing: deviceRow.hasBattery ? deviceRow.modelData.battery + "%" : ""
                                trailingColor: bluetooth.accent
                                selected: deviceRow.connected
                                Accessible.description: bluetooth.stateLabel(deviceRow.modelData)
                                onClicked: bluetooth.showDevice(bluetooth.deviceKey(deviceRow.modelData))

                                Connections {
                                    target: bluetooth
                                    function onDeviceFocusRequested(deviceName) {
                                        if (detailsButton.enabled && deviceName === bluetooth.deviceKey(deviceRow.modelData))
                                            detailsButton.forceActiveFocus()
                                    }
                                }
                            }

                            PanelButton {
                                objectName: "bluetoothRetry-" + deviceRow.modelData.name
                                Layout.fillHeight: true
                                visible: !bluetooth.bluetoothStatus && deviceRow.modelData.state === "failed"
                                text: qsTr("Tentar novamente")
                                Accessible.name: qsTr("Tentar novamente: %1").arg(deviceRow.modelData.name)
                                onClicked: {
                                    const name = deviceRow.modelData.name
                                    bluetooth.applyDeviceAction(deviceRow.modelData)
                                    bluetooth.restoreDeviceFocus(name)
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
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            Text {
                Layout.fillWidth: true
                visible: bluetooth.notice !== ""
                text: bluetooth.notice
                color: bluetooth.muted
                font.family: bluetooth.fontFamily
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }
        }

        ColumnLayout {
            objectName: "bluetoothDetails"
            Layout.fillWidth: true
            visible: bluetooth.showBack
            spacing: 8

            PanelButton {
                Layout.fillWidth: true
                Layout.preferredHeight: 49
                text: bluetooth.selectedDevice?.name ?? ""
                detail: bluetooth.selectedDevice?.state === "connected" ? qsTr("Conectado")
                    : bluetooth.selectedDevice ? bluetooth.stateLabel(bluetooth.selectedDevice) : ""
                detailColor: bluetooth.stateColor(bluetooth.selectedDevice?.state ?? "")
                glyph: bluetooth.selectedDevice?.glyph ?? bluetooth.glyph
                fill: bluetooth.raised
                enabled: false
            }

            RadioDetails {
                fontFamily: bluetooth.fontFamily
                entries: bluetooth.deviceFacts(bluetooth.selectedDevice)
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: bluetooth.prompt !== ""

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
                    wrapMode: Text.Wrap
                    font.family: bluetooth.fontFamily
                    color: bluetooth.foreground
                }

                TextField {
                    id: pairingPin
                    objectName: "bluetoothPairingPin"
                    Layout.fillWidth: true
                    visible: bluetooth.prompt === "pin" || bluetooth.prompt === "passkey"
                    maximumLength: bluetooth.prompt === "passkey" ? 6 : 16
                    echoMode: TextInput.Password
                    Accessible.name: qsTr("Código de pareamento")
                    onVisibleChanged: {
                        if (visible)
                            forceActiveFocus()
                        else
                            clear()
                    }
                    onAccepted: {
                        if (text)
                            bluetooth.bluetoothStatus.answer(true, text)
                    }
                }

                RowLayout {
                    visible: bluetooth.prompt !== "display"
                    PanelButton {
                        objectName: "bluetoothPairingAccept"
                        text: qsTr("Confirmar")
                        enabled: !pairingPin.visible || pairingPin.text !== ""
                        onVisibleChanged: {
                            if (visible && !pairingPin.visible)
                                forceActiveFocus()
                        }
                        onClicked: bluetooth.bluetoothStatus.answer(true, pairingPin.text)
                    }
                    PanelButton {
                        text: qsTr("Recusar")
                        onClicked: bluetooth.bluetoothStatus.answer(false, "")
                    }
                }
            }

            PanelButton {
                Layout.fillWidth: true
                visible: bluetooth.liveControls && bluetooth.selectedDevice?.known === true
                enabled: !bluetooth.busy
                text: bluetooth.selectedDevice?.trusted ? qsTr("Revogar confiança") : qsTr("Confiar no dispositivo")
                onClicked: bluetooth.bluetoothStatus.toggleTrust(bluetooth.selectedDevice.id)
            }

            RowLayout {
                Layout.fillWidth: true
                visible: (!bluetooth.bluetoothStatus || bluetooth.liveControls) && bluetooth.selectedDevice !== null

                PanelButton {
                    objectName: "bluetoothDeviceAction"
                    Layout.fillWidth: true
                    enabled: (!bluetooth.busy && !bluetooth.selectedDevice?.blocked) || !!bluetooth.bluetoothStatus?.pairingDevice
                    text: bluetooth.bluetoothStatus?.pairingDevice ? qsTr("Cancelar pareamento")
                        : bluetooth.actionLabel(bluetooth.selectedDevice?.state ?? "")
                    fill: bluetooth.raised
                    onClicked: bluetooth.applyDeviceAction(bluetooth.selectedDevice)
                }
                PanelButton {
                    visible: bluetooth.selectedDevice?.state !== "available"
                    enabled: !bluetooth.busy
                    text: bluetooth.confirmingForget ? qsTr("Confirmar remoção") : qsTr("Esquecer")
                    fill: "transparent"
                    textColor: DesktopTheme.colors.error
                    onClicked: {
                        if (bluetooth.bluetoothStatus) {
                            if (!bluetooth.confirmingForget) {
                                bluetooth.confirmingForget = true
                                return
                            }
                            bluetooth.bluetoothStatus.deviceAction(bluetooth.selectedDevice.id, "forget")
                            bluetooth.showOverview()
                            return
                        }
                        bluetooth.demoDevices = bluetooth.demoDevices.filter(device => device.name !== bluetooth.selectedName)
                        bluetooth.showOverview()
                    }
                }
            }
        }
    }

    component PanelButton: RadioRow {
        fontFamily: bluetooth.fontFamily
        iconFamily: bluetooth.iconFamily
        textPixelSize: bluetooth.width < 330 ? 15 : 18
        glyphPixelSize: 20
        glyphColor: selected ? bluetooth.accent : bluetooth.muted
        implicitHeight: detail ? 56 : 46
    }
}
