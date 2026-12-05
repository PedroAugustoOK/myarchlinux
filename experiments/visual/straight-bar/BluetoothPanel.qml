pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

RadioPanel {
    id: bluetooth

    objectName: "bluetoothPanel"
    radioName: "Bluetooth"
    title: selectedDevice ? qsTr("Detalhes do dispositivo") : radioName
    subtitle: selectedDevice ? selectedDevice.name : radioEnabled
        ? qsTr("Dispositivos conectados: %1").arg(connectedCount) : qsTr("Conexões sem fio")
    glyph: "\ue1a7"
    disabledGlyph: "\ue1a9"
    disabledTitle: bluetoothStatus && !bluetoothStatus.available ? qsTr("Bluetooth indisponível") : qsTr("Bluetooth desativado")
    disabledMessage: !bluetoothStatus ? qsTr("Ative para conectar dispositivos.")
        : bluetoothStatus.available ? qsTr("O rádio está desligado.") : qsTr("Nenhum adaptador disponível.")
    radioEnabled: bluetoothStatus ? bluetoothStatus.enabled : true
    radioWritable: bluetoothStatus === null
    showBack: selectedDevice !== null
    preferredHeight: bluetoothStatus ? 360 : showBack ? 280 : 505

    property var bluetoothStatus: null
    property string selectedName
    property string notice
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
            name: entry.name, state: entry.connected ? "connected" : "known", glyph: bluetooth.glyph
        }))
        : demoDevices
    readonly property var selectedDevice: devices.find(device => device.name === selectedName) ?? null
    readonly property int connectedCount: devices.filter(device => device.state === "connected").length
    readonly property var deviceGroups: [
        { title: qsTr("Conectados"), devices: devices.filter(device => device.state === "connected") },
        { title: bluetoothStatus ? qsTr("Conhecidos") : qsTr("Pareados"),
          devices: devices.filter(device => device.state !== "connected" && device.state !== "available") },
        { title: qsTr("Disponíveis"), devices: devices.filter(device => device.state === "available") }
    ].filter(group => group.devices.length > 0)

    onBackRequested: showOverview()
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
        resetScroll()
        restoreDeviceFocus(previousDevice)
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

    function showDevice(name: string) {
        selectedName = name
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
        default: return device.kind
        }
    }

    function stateColor(state: string): color {
        switch (state) {
        case "connected": return "#b5dfbd"
        case "failed": return "#efacbe"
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
        if (bluetoothStatus || !device)
            return

        // The preview moves a device between groups by changing its fixture state.
        const nextState = ["connected", "connecting", "available"].includes(device.state) ? "paired" : "connected"
        demoDevices = demoDevices.map(entry => entry.name === device.name
            ? Object.assign({}, entry, { state: nextState }) : entry)
    }

    function deviceFacts(device: var): var {
        if (!device)
            return []
        const status = device.state === "connected" ? qsTr("Conectado") : stateLabel(device)
        const facts = [[qsTr("Estado"), status]]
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

            Repeater {
                model: bluetooth.deviceGroups

                ColumnLayout {
                    id: group

                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            Layout.fillWidth: true
                            text: group.modelData.title
                            color: bluetooth.foreground
                            font.family: bluetooth.fontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }
                        Text {
                            text: group.modelData.devices.length
                            color: bluetooth.muted
                            font.family: bluetooth.fontFamily
                            font.pixelSize: 11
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
                                detail: deviceRow.connected ? qsTr("Conectado") : bluetooth.stateLabel(deviceRow.modelData)
                                detailColor: bluetooth.stateColor(deviceRow.modelData.state)
                                glyph: deviceRow.modelData.glyph
                                iconTile: deviceRow.connected
                                fill: deviceRow.connected ? bluetooth.raised : bluetooth.tile
                                enabled: !bluetooth.bluetoothStatus
                                trailing: deviceRow.hasBattery ? deviceRow.modelData.battery + "%" : "›"
                                trailingColor: deviceRow.hasBattery ? "#b5dfbd" : bluetooth.accent
                                Accessible.description: bluetooth.stateLabel(deviceRow.modelData)
                                onClicked: bluetooth.showDevice(deviceRow.modelData.name)

                                Connections {
                                    target: bluetooth
                                    function onDeviceFocusRequested(deviceName) {
                                        if (detailsButton.enabled && deviceName === deviceRow.modelData.name)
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

            PanelButton {
                objectName: "bluetoothScan"
                Layout.fillWidth: true
                visible: !bluetooth.bluetoothStatus
                text: qsTr("Buscar dispositivos")
                glyph: "\ue627"
                fill: bluetooth.raised
                onClicked: {
                    const count = bluetooth.devices.filter(device => device.state === "available").length
                    bluetooth.notice = qsTr("Busca na prévia · disponíveis: %1").arg(count)
                }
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
                iconTile: true
                fill: bluetooth.raised
                enabled: false
            }

            RadioDetails {
                fontFamily: bluetooth.fontFamily
                entries: bluetooth.deviceFacts(bluetooth.selectedDevice)
            }

            RowLayout {
                Layout.fillWidth: true
                visible: !bluetooth.bluetoothStatus && bluetooth.selectedDevice !== null

                PanelButton {
                    objectName: "bluetoothDeviceAction"
                    Layout.fillWidth: true
                    text: bluetooth.actionLabel(bluetooth.selectedDevice?.state ?? "")
                    fill: bluetooth.raised
                    onClicked: bluetooth.applyDeviceAction(bluetooth.selectedDevice)
                }
                PanelButton {
                    visible: bluetooth.selectedDevice?.state !== "available"
                    text: qsTr("Esquecer")
                    fill: "transparent"
                    textColor: "#efacbe"
                    onClicked: {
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
        cornerRadius: 0
        focusBorderWidth: 2
    }
}
