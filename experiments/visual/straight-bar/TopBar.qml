pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import "appearance"

Rectangle {
    id: bar

    property var powerInfo: ({})
    readonly property bool hasBattery: powerInfo.percent !== undefined
    property int activeWorkspace: 2
    property list<int> occupiedWorkspaces: [2, 4, 7]
    property list<int> urgentWorkspaces: []
    property date clockDate: new Date(2026, 11, 3, 23, 27)
    property bool twelveHourClock: false
    property bool notificationsMuted: false
    property bool recordingActive: false
    property bool audioMuted: false
    property var hoveredStatusItem: null
    readonly property string hoveredStatusText: hoveredStatusItem?.tooltipText ?? ""
    readonly property real hoveredStatusX: hoveredStatusItem
        ? hoveredStatusItem.mapToItem(bar, hoveredStatusItem.width / 2, 0).x : 0
    readonly property bool statusTooltipReady: statusHoverDelay.ready
    // Unknown means that the optional live adapter has not supplied data.
    property string wifiState: "unknown"
    property int wifiStrength: -1
    property string wifiNetworkName: ""
    property string bluetoothState: "unknown"
    property string audioState: "unknown"
    property real audioLevel: -1
    property int notificationCount: -1
    property int trayCount: -1
    readonly property int wifiBars: wifiStrength < 0 ? -1 : wifiStrength <= 25 ? 1 : wifiStrength <= 50 ? 2 : wifiStrength <= 75 ? 3 : 4
    readonly property int volumeBars: audioLevel < 0 ? -1 : audioLevel <= 0 ? 0 : audioLevel <= 33 ? 1 : audioLevel <= 66 ? 2 : 3
    readonly property string weekdayName: {
        const weekday = clockDate.toLocaleDateString(Qt.locale("pt_BR"), "dddd")
        return weekday.charAt(0).toLocaleUpperCase() + weekday.slice(1)
    }
    readonly property string formattedTime: clockDate.toLocaleTimeString(Qt.locale("en_US"),
        twelveHourClock ? "h:mm AP" : "HH:mm")
    property string activePanel
    property bool archMenuEnabled: false
    property bool centeredControls: false
    property bool workspacesRevealed: false
    property bool statusRevealed: false
    property var quickActionAvailable: ({})
    signal panelRequested(string name)
    signal quickActionRequested(string name)
    signal workspaceRequested(int workspace)
    readonly property alias menuButton: archLogo
    readonly property alias calendarButton: clock
    readonly property alias resourcesButton: resourceIcon
    readonly property alias statusButtons: statusRow
    readonly property alias workspaceButtons: workspaces
    readonly property alias extraStatusButtons: extraStatus
    readonly property alias menuSurface: menuPlate
    readonly property alias calendarSurface: clockPlate
    readonly property real wifiCenterX: statusRow.x + implicitHeight / 2
    readonly property int capsuleGap: 12
    readonly property bool canExpandStatus: width - (clock.x + clock.width + capsuleGap + implicitHeight)
        >= 9 * (statusWidth + 4) + horizontalInset
    readonly property bool workspaceHover: menuHover.hovered || workspaceHoverHandler.hovered
    readonly property bool expandedStatusHover: statusRailHover.hovered || extraHover.hovered || resourceHover.hovered

    onWorkspaceHoverChanged: if (centeredControls) workspaceReveal.restart()
    onExpandedStatusHoverChanged: if (centeredControls) statusReveal.restart()

    Timer {
        id: workspaceReveal
        interval: bar.workspaceHover ? 160 : 300
        onTriggered: bar.workspacesRevealed = bar.workspaceHover
    }
    Timer {
        id: statusReveal
        interval: bar.expandedStatusHover ? 160 : 300
        onTriggered: bar.statusRevealed = bar.expandedStatusHover
    }

    Timer {
        id: statusHoverDelay
        property bool ready: false
        interval: 600
        onTriggered: ready = bar.hoveredStatusItem !== null
    }
    onHoveredStatusItemChanged: {
        statusHoverDelay.ready = false
        if (hoveredStatusItem) statusHoverDelay.restart()
        else statusHoverDelay.stop()
    }

    function scrollWorkspaces(delta: real): void {
        if (!delta) return
        const current = visibleWorkspaces.indexOf(activeWorkspace)
        if (current < 0) return
        const next = Math.max(0, Math.min(visibleWorkspaces.length - 1, current + (delta < 0 ? 1 : -1)))
        if (next !== current) workspaceRequested(visibleWorkspaces[next])
    }
    readonly property list<int> visibleWorkspaces: {
        const numbers = new Set([1, 2, 3, 4, 5])
        for (const workspace of occupiedWorkspaces) {
            if (workspace > 5)
                numbers.add(workspace)
        }
        if (activeWorkspace > 5)
            numbers.add(activeWorkspace)
        return Array.from(numbers).sort((a, b) => a - b)
    }
    readonly property real resourceCenterX: resourceIcon.x + resourceIcon.width / 2
    readonly property bool compact: width < 560
    readonly property int horizontalInset: compact ? 6 : 12
    readonly property int statusWidth: compact ? 13 : 27
    readonly property color foreground: DesktopTheme.colors.barText
    // Keep theme hues while making small bar text readable on its actual surfaces.
    function luminance(color: color): real {
        const linear = value => value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4)
        return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b)
    }
    function contrast(first: color, second: color): real {
        const a = luminance(first), b = luminance(second)
        return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05)
    }
    function readable(candidate: color, backgrounds: var): color {
        const ink = Qt.color(DesktopTheme.colors.barText)
        for (let step = 0; step <= 20; step++) {
            const amount = step / 20
            const result = Qt.rgba(candidate.r * (1 - amount) + ink.r * amount,
                                   candidate.g * (1 - amount) + ink.g * amount,
                                   candidate.b * (1 - amount) + ink.b * amount, 1)
            if (backgrounds.every(background => contrast(result, Qt.color(background)) >= 4.5))
                return result
        }
        return ink
    }
    readonly property color activeColor: readable(Qt.color(DesktopTheme.colors.barAccent),
                                                   [DesktopTheme.colors.bar, DesktopTheme.colors.selected])
    readonly property color occupiedColor: DesktopTheme.colors.barText
    readonly property color emptyColor: readable(Qt.color(DesktopTheme.colors.muted), [DesktopTheme.colors.bar])
    readonly property color indicatorColor: contrast(Qt.color("#e4e3e8"), Qt.color(DesktopTheme.colors.bar)) >= 4.5
        ? Qt.color("#e4e3e8") : foreground
    readonly property string textFamily: plexRegular.name
    readonly property string iconFamily: materialSymbols.name
    readonly property string terminalFamily: "Symbols Nerd Font Mono"
    readonly property bool nerdFontAvailable: nerdSymbols.status === FontLoader.Ready || Qt.fontFamilies().includes(terminalFamily)

    implicitHeight: 34
    color: centeredControls ? "transparent" : DesktopTheme.colors.bar
    radius: DesktopTheme.windowRadius
    border.width: centeredControls ? 0 : DesktopTheme.windowBorder
    border.color: DesktopTheme.colors.barAccent

    FontLoader {
        id: plexRegular
        source: "fonts/IBMPlexSans-Regular.ttf"
    }
    FontLoader { source: "fonts/IBMPlexSans-Medium.ttf" }
    FontLoader {
        id: nerdSymbols
        source: "file:///usr/share/fonts/TTF/SymbolsNerdFontMono-Regular.ttf"
    }
    FontLoader {
        id: materialSymbols
        source: "fonts/MaterialSymbolsRounded-Bar.ttf"
    }

    Rectangle {
        id: menuPlate
        objectName: "archCapsule"
        visible: bar.centeredControls
        anchors.centerIn: archLogo
        width: height
        height: bar.height
        radius: height / 2
        color: DesktopTheme.colors.bar
    }

    Rectangle {
        id: clockPlate
        objectName: "clockCapsule"
        visible: bar.centeredControls
        anchors.centerIn: clock
        width: clock.width
        height: bar.height
        radius: height / 2
        color: DesktopTheme.colors.bar
    }

    Rectangle {
        objectName: "wifiCapsule"
        visible: bar.centeredControls
        x: statusRow.x
        width: height
        height: bar.height
        radius: height / 2
        color: DesktopTheme.colors.bar
    }

    Rectangle {
        visible: bar.centeredControls && workspaces.visible
        anchors.fill: workspaces
        radius: height / 2
        color: DesktopTheme.colors.bar
    }

    Rectangle {
        visible: extraStatus.visible
        x: statusRow.x + bar.height + 2
        width: extraStatus.x + extraStatus.width - x
        height: bar.height
        radius: height / 2
        color: DesktopTheme.colors.bar
    }

    Text {
        id: archLogo

        objectName: "archLogo"
        anchors.left: bar.centeredControls ? undefined : parent.left
        anchors.leftMargin: bar.horizontalInset
        anchors.right: bar.centeredControls ? clock.left : undefined
        anchors.rightMargin: bar.capsuleGap + (bar.height - width) / 2
        width: bar.compact ? 16 : 24
        height: bar.height
        text: "\uf303"
        color: bar.readable(Qt.color("#a4d5f2"), [DesktopTheme.colors.bar])
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: nerdSymbols.status === FontLoader.Ready ? nerdSymbols.name : bar.terminalFamily
        font.pixelSize: bar.compact ? 14 : 17
        Accessible.role: bar.archMenuEnabled ? Accessible.Button : Accessible.StaticText
        Accessible.name: "Menu MyArchLinux"
        Accessible.onPressAction: {
            if (bar.archMenuEnabled)
                bar.panelRequested("archMenu")
        }

        TapHandler {
            enabled: bar.archMenuEnabled
            onTapped: bar.panelRequested("archMenu")
        }

        HoverHandler { id: menuHover; enabled: bar.centeredControls }
    }

    ListView {
        id: workspaces

        objectName: "workspaces"
        readonly property int cellWidth: bar.compact ? 13 : 24
        anchors.left: bar.centeredControls ? undefined : archLogo.right
        anchors.leftMargin: bar.compact ? 3 : 6
        anchors.right: bar.centeredControls ? menuPlate.left : undefined
        anchors.rightMargin: bar.capsuleGap
        height: bar.height
        width: Math.min(count * cellWidth, Math.max(0, bar.centeredControls
            ? menuPlate.x - anchors.rightMargin - bar.horizontalInset
            : (activityIndicators.visible ? activityIndicators.x : clock.x) - x - 4))
        visible: !bar.centeredControls || (bar.workspacesRevealed && width >= cellWidth)
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        model: bar.visibleWorkspaces
        currentIndex: bar.visibleWorkspaces.indexOf(bar.activeWorkspace)
        highlightMoveDuration: 180
        highlightMoveVelocity: -1
        highlightResizeDuration: 0
        highlight: Item {
            objectName: "workspaceActiveBackground"
            width: workspaces.cellWidth
            height: bar.height

            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                color: DesktopTheme.colors.selected
            }

            Rectangle {
                objectName: "workspaceActiveLine"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 3
                height: 3
                color: bar.activeColor
            }
        }
        onCurrentIndexChanged: {
            if (currentIndex >= 0)
                positionViewAtIndex(currentIndex, ListView.Contain)
        }

        HoverHandler { id: workspaceHoverHandler; enabled: bar.centeredControls }

        WheelHandler {
            target: null
            onWheel: event => bar.scrollWorkspaces(event.angleDelta.y)
        }

        delegate: Text {
            id: cell

            required property int modelData
            width: workspaces.cellWidth
            height: bar.height
            text: modelData
            color: bar.urgentWorkspaces.includes(modelData) && modelData !== bar.activeWorkspace
                ? bar.readable(Qt.color(DesktopTheme.colors.error), [DesktopTheme.colors.bar]) : modelData === bar.activeWorkspace ? bar.activeColor
                : bar.occupiedWorkspaces.includes(modelData) ? bar.occupiedColor : bar.emptyColor
            opacity: 1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: bar.textFamily
            font.pixelSize: bar.compact ? 11 : 13
            font.weight: modelData === bar.activeWorkspace ? Font.Medium : Font.Normal
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Workspace %1").arg(modelData)
            Accessible.checkable: true
            Accessible.checked: modelData === bar.activeWorkspace
            Accessible.onPressAction: bar.workspaceRequested(modelData)
            Keys.onReturnPressed: bar.workspaceRequested(modelData)
            Keys.onEnterPressed: bar.workspaceRequested(modelData)
            Keys.onSpacePressed: bar.workspaceRequested(modelData)

            TapHandler { onTapped: bar.workspaceRequested(cell.modelData) }
            Rectangle {
                objectName: "workspaceOccupiedLine"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 3
                height: 2
                color: bar.urgentWorkspaces.includes(cell.modelData) ? cell.color : bar.emptyColor
                visible: bar.occupiedWorkspaces.includes(cell.modelData) && cell.modelData !== bar.activeWorkspace
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                visible: cell.activeFocus
                color: "transparent"
                border.color: bar.activeColor
            }
        }
    }

    Row {
        id: clock

        objectName: "dateTime"
        anchors.centerIn: parent
        width: bar.centeredControls ? Math.max(bar.compact ? 76 : 96,
            timeText.implicitWidth + 2 * (activityIndicators.visible ? activityIndicators.width + 12 : 10))
            : implicitWidth
        height: bar.height
        spacing: bar.compact ? 4 : 9
        leftPadding: bar.centeredControls ? (width - timeText.implicitWidth) / 2 : 0
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Calendário, %1, %2").arg(bar.weekdayName).arg(bar.formattedTime)
        Accessible.onPressAction: requestCalendar()

        function requestCalendar() {
            forceActiveFocus()
            bar.panelRequested("calendar")
        }

        TapHandler { onTapped: clock.requestCalendar() }
        Keys.onReturnPressed: requestCalendar()
        Keys.onEnterPressed: requestCalendar()
        Keys.onSpacePressed: requestCalendar()

        Text {
            id: dateText
            visible: !bar.centeredControls
            objectName: "clockDate"
            anchors.verticalCenter: parent.verticalCenter
            text: {
                const locale = Qt.locale("pt_BR")
                const weekday = bar.clockDate.toLocaleDateString(locale, bar.compact ? "ddd" : "dddd")
                return weekday.charAt(0).toLocaleUpperCase() + weekday.slice(1)
            }
            color: bar.activePanel === "calendar" ? bar.activeColor : bar.emptyColor
            font.family: bar.textFamily
            font.pixelSize: bar.compact ? 11 : 12
        }

        Text {
            id: timeText
            objectName: "clockTime"
            anchors.verticalCenter: parent.verticalCenter
            text: bar.formattedTime
            color: bar.activePanel === "calendar" ? bar.activeColor : bar.foreground
            font.family: bar.textFamily
            font.features: ({ tnum: 1 })
            font.pixelSize: bar.compact ? 11 : 14
            font.weight: Font.Medium
        }
    }

    Text {
        id: resourceIcon
        objectName: "resources"
        x: (bar.centeredControls ? extraStatus.x + trayButton.width : clock.x + clock.width) + (bar.compact ? 4 : 8)
        visible: !bar.centeredControls || extraStatus.visible
        height: bar.height
        width: bar.statusWidth
        text: "\uf2db"
        color: activeFocus || bar.activePanel === "resources" ? bar.activeColor : bar.foreground
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: bar.terminalFamily
        font.pixelSize: bar.compact ? 14 : 17
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Monitor de recursos")
        Accessible.onPressAction: bar.panelRequested("resources")
        Keys.onReturnPressed: bar.panelRequested("resources")
        Keys.onEnterPressed: bar.panelRequested("resources")
        Keys.onSpacePressed: bar.panelRequested("resources")
        HoverHandler { id: resourceHover; enabled: bar.centeredControls }
        TapHandler { onTapped: bar.panelRequested("resources") }
    }

    Row {
        id: activityIndicators
        objectName: "activityIndicators"
        anchors.left: bar.centeredControls ? clock.left : undefined
        anchors.leftMargin: 8
        anchors.right: bar.centeredControls ? undefined : clock.left
        anchors.rightMargin: bar.compact ? 5 : 8
        anchors.verticalCenter: clock.verticalCenter
        spacing: 5
        visible: bar.powerInfo.awake === true || bar.recordingActive

        Canvas {
            id: awakeIndicator
            objectName: "stayAwakeIndicator"
            readonly property color indicatorColor: bar.indicatorColor
            width: 16
            height: 16
            visible: bar.powerInfo.awake === true
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Manter acordado ativo")
            onVisibleChanged: if (visible) requestPaint()
            onIndicatorColorChanged: if (visible) requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = awakeIndicator.indicatorColor
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(3, 6); ctx.lineTo(3, 10); ctx.quadraticCurveTo(3, 12, 5, 12)
                ctx.lineTo(10, 12); ctx.quadraticCurveTo(12, 12, 12, 10); ctx.lineTo(12, 6)
                ctx.closePath(); ctx.moveTo(12, 7); ctx.quadraticCurveTo(15, 7, 14, 10); ctx.lineTo(12, 10)
                ctx.moveTo(2, 14); ctx.lineTo(13, 14)
                ctx.moveTo(6, 4); ctx.lineTo(6, 2); ctx.moveTo(9, 4); ctx.lineTo(9, 2)
                ctx.stroke()
            }
        }

        Item {
            objectName: "recordingIndicator"
            width: 16
            height: 16
            visible: bar.recordingActive
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Gravação de tela ativa")
            Rectangle {
                objectName: "recordingIndicatorDot"
                anchors.centerIn: parent
                width: 9
                height: 9
                radius: width / 2
                color: bar.indicatorColor
            }
        }
    }

    Rectangle {
        objectName: "clockFocusOutline"
        anchors.fill: clock
        anchors.margins: 2
        color: "transparent"
        radius: bar.centeredControls ? height / 2 : 0
        border.color: bar.activeColor
        visible: clock.activeFocus && (clock.Window.window?.active ?? false) && bar.activePanel !== "calendar"
    }

    Item {
        id: extraStatus
        objectName: "extraStatus"
        anchors.left: statusRow.right
        width: trayButton.width + resourceIcon.width + 8
        height: bar.height
        visible: bar.centeredControls && bar.canExpandStatus && bar.statusRevealed
        HoverHandler { id: extraHover; enabled: bar.centeredControls }
    }

    Row {
        id: statusRow
        objectName: "statusItems"
        anchors.left: bar.centeredControls ? clock.right : undefined
        anchors.leftMargin: bar.capsuleGap
        anchors.right: bar.centeredControls ? undefined : parent.right
        anchors.rightMargin: bar.horizontalInset
        anchors.verticalCenter: parent.verticalCenter
        spacing: bar.centeredControls ? 4 : 0
        HoverHandler { id: statusRailHover; enabled: bar.centeredControls }

        Item {
            id: trayButton

            objectName: "systemTray"
            parent: bar.centeredControls ? extraStatus : statusRow
            width: bar.statusWidth
            height: bar.height
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Bandeja do sistema")
            Accessible.description: bar.trayCount < 0 ? qsTr("Estado da bandeja desconhecido")
                : qsTr("%1 itens na bandeja").arg(bar.trayCount)
            readonly property string tooltipText: Accessible.description
            Accessible.onPressAction: bar.panelRequested("systemTray")
            Keys.onReturnPressed: bar.panelRequested("systemTray")
            Keys.onEnterPressed: bar.panelRequested("systemTray")
            Keys.onSpacePressed: bar.panelRequested("systemTray")

            HoverHandler {
                id: trayHover
                onHoveredChanged: {
                    if (hovered) bar.hoveredStatusItem = trayButton
                    else if (bar.hoveredStatusItem === trayButton) bar.hoveredStatusItem = null
                }
            }
            TapHandler { onTapped: bar.panelRequested("systemTray") }

            Text {
                objectName: "trayGlyph"
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: trayHover.hovered ? -3 : 0
                text: "<"
                color: trayButton.activeFocus || bar.activePanel === "systemTray" ? bar.activeColor : bar.foreground
                font.family: bar.textFamily
                font.pixelSize: 15
                Behavior on anchors.horizontalCenterOffset { NumberAnimation { duration: 120 } }
            }
            Rectangle {
                objectName: "trayStateDot"
                width: 4; height: 4; radius: 2
                anchors.right: parent.right; anchors.rightMargin: 3
                anchors.bottom: parent.bottom; anchors.bottomMargin: 6
                color: bar.activeColor
                visible: bar.trayCount > 0
            }
        }

        Repeater {
            model: {
                const wifi = { name: "wifi", label: "Wi-Fi", glyph: "\ue63e" }
                const items = [
                    { name: "ai", label: qsTr("IA, agente e assinatura"), glyph: "\ue65f" },
                    { name: "notifications", label: qsTr("Notificações"), glyph: "\ue7f5" },
                    wifi,
                    { name: "bluetooth", label: "Bluetooth", glyph: "\ue1a7" },
                    { name: "volume", label: "Volume", glyph: "\ue050" },
                    { name: "monitor", label: "Monitor", glyph: "\uef5b" },
                    { name: "energy", label: qsTr("Energia e bateria"), glyph: "" }
                ]
                return bar.centeredControls ? [wifi].concat(items.filter(item => item !== wifi)) : items
            }

            Text {
                id: statusItem

                required property var modelData
                readonly property bool opensPanel: ["ai", "wifi", "bluetooth", "volume", "energy", "monitor", "notifications", "resources"].includes(modelData.name)
                objectName: modelData.name
                visible: (modelData.name !== "energy" || bar.hasBattery)
                    && (!bar.centeredControls || modelData.name === "wifi" || extraStatus.visible)
                width: bar.centeredControls && modelData.name === "wifi" ? bar.height
                    : modelData.name === "energy" && !bar.hasBattery ? 0 : bar.statusWidth
                height: bar.height
                text: {
                    if (modelData.name === "energy") return ""
                    if (modelData.name === "notifications" && bar.notificationsMuted)
                        return "\ue7f6"
                    if (modelData.name === "volume" && (bar.audioMuted || (bar.audioState === "available" && bar.volumeBars === 0)))
                        return "\ue04f"
                    if (modelData.name === "wifi")
                        return ""
                    if (modelData.name === "bluetooth" && bar.bluetoothState === "off")
                        return "\ue1a9"
                    return modelData.glyph
                }
                color: activeFocus || bar.activePanel === modelData.name ? bar.activeColor : bar.foreground
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.family: modelData.name === "resources" ? bar.terminalFamily : materialSymbols.name
                font.pixelSize: bar.compact ? 14 : 17
                activeFocusOnTab: opensPanel
                Accessible.role: opensPanel ? Accessible.Button : Accessible.StaticText
                Accessible.name: modelData.label
                Accessible.description: {
                    if (modelData.name === "wifi") {
                        if (bar.wifiState === "off") return qsTr("Wi-Fi desligado")
                        if (bar.wifiState === "unavailable") return qsTr("Wi-Fi indisponível")
                        if (bar.wifiState === "disconnected") return qsTr("Wi-Fi desconectado")
                        if (bar.wifiState === "connected") return bar.wifiStrength >= 0
                            ? qsTr("Wi-Fi conectado, sinal %1%").arg(bar.wifiStrength) : qsTr("Wi-Fi conectado, sinal desconhecido")
                        return qsTr("Estado do Wi-Fi desconhecido")
                    }
                    if (modelData.name === "bluetooth") {
                        if (bar.bluetoothState === "off") return qsTr("Bluetooth desligado")
                        if (bar.bluetoothState === "unavailable") return qsTr("Bluetooth indisponível")
                        if (bar.bluetoothState === "connected") return qsTr("Bluetooth conectado")
                        if (bar.bluetoothState === "disconnected") return qsTr("Bluetooth ligado, sem dispositivo conectado")
                        return qsTr("Estado do Bluetooth desconhecido")
                    }
                    if (modelData.name === "volume") {
                        if (bar.audioState === "unavailable") return qsTr("Saída de áudio indisponível")
                        if (bar.audioState === "unknown") return qsTr("Estado de áudio desconhecido")
                        if (bar.audioMuted) return qsTr("Saída de áudio silenciada")
                        return qsTr("Volume da saída %1%").arg(Math.round(bar.audioLevel))
                    }
                    if (modelData.name === "notifications") {
                        const state = bar.notificationsMuted ? qsTr("Não perturbe ativo") : qsTr("Não perturbe desativado")
                        return bar.notificationCount < 0 ? state + "; " + qsTr("estado das notificações desconhecido")
                            : state + "; " + qsTr("%1 notificações ativas").arg(bar.notificationCount)
                    }
                    return ""
                }
                Accessible.onPressAction: {
                    if (opensPanel)
                        bar.panelRequested(modelData.name)
                }
                Keys.onReturnPressed: bar.panelRequested(modelData.name)
                Keys.onEnterPressed: bar.panelRequested(modelData.name)
                Keys.onSpacePressed: bar.panelRequested(modelData.name)
                BatteryIcon {
                    anchors.centerIn: parent
                    width: bar.compact ? 15 : 19
                    height: width
                    visible: statusItem.modelData.name === "energy"
                    percent: bar.powerInfo.percent ?? 0
                    charging: bar.powerInfo.state === 1 && !bar.powerInfo.atLimit
                    ink: statusItem.color
                }
                // One rounded icon family keeps all Wi-Fi states visually consistent.
                Canvas {
                    id: wifiSignal
                    objectName: "wifiSignal"
                    anchors.centerIn: parent
                    width: bar.compact ? 13 : 18; height: width
                    visible: statusItem.modelData.name === "wifi"
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset()
                        const x = width / 2, y = height * 0.79
                        const connected = bar.wifiState === "connected"
                        const levels = connected && bar.wifiBars >= 0 ? bar.wifiBars : connected ? 4 : 0
                        ctx.lineCap = "round"
                        ctx.lineWidth = width * 0.105
                        for (let i = 0; i < 3; ++i) {
                            ctx.strokeStyle = statusItem.color
                            ctx.globalAlpha = i < levels - 1 ? 1 : 0.28
                            ctx.beginPath(); ctx.arc(x, y, width * (0.21 + i * 0.15), Math.PI * 1.23, Math.PI * 1.77); ctx.stroke()
                        }
                        ctx.globalAlpha = levels > 0 ? 1 : 0.42
                        ctx.fillStyle = statusItem.color
                        ctx.beginPath(); ctx.arc(x, y, width * 0.075, 0, Math.PI * 2); ctx.fill()
                        if (bar.wifiState === "off") {
                            ctx.globalAlpha = 1
                            ctx.strokeStyle = statusItem.color
                            ctx.lineWidth = width * 0.105
                            ctx.beginPath(); ctx.moveTo(width * 0.21, height * 0.19); ctx.lineTo(width * 0.79, height * 0.82); ctx.stroke()
                        }
                    }
                    Connections { target: bar; function onWifiBarsChanged() { wifiSignal.requestPaint() } }
                    Connections { target: bar; function onWifiStateChanged() { wifiSignal.requestPaint() } }
                    Connections { target: statusItem; function onColorChanged() { wifiSignal.requestPaint() } }
                }
                Rectangle {
                    objectName: "statusDot"
                    width: 4; height: 4; radius: 2
                    anchors.right: parent.right; anchors.rightMargin: 2
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 6
                    color: bar.activeColor
                    visible: (statusItem.modelData.name === "bluetooth" && bar.bluetoothState === "connected")
                        || (statusItem.modelData.name === "notifications" && bar.notificationCount > 0)
                }
                Text {
                    objectName: "statusMarker"
                    anchors.right: parent.right; anchors.rightMargin: 1
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 5
                    font.family: bar.textFamily; font.pixelSize: 10; font.weight: Font.DemiBold
                    color: bar.foreground
                    text: statusItem.modelData.name === "wifi" && bar.wifiState === "disconnected" ? "!" : "?"
                    visible: (statusItem.modelData.name === "wifi" && ["unknown", "unavailable", "disconnected"].includes(bar.wifiState))
                        || (statusItem.modelData.name === "bluetooth" && ["unknown", "unavailable"].includes(bar.bluetoothState))
                        || (statusItem.modelData.name === "volume" && ["unknown", "unavailable"].includes(bar.audioState))
                        || (statusItem.modelData.name === "notifications" && bar.notificationCount < 0)
                }
                Row {
                    objectName: "volumeLevels"
                    anchors.right: parent.right; anchors.rightMargin: 1
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 6
                    spacing: 1
                    visible: statusItem.modelData.name === "volume" && bar.audioState === "available"
                        && !bar.audioMuted && bar.volumeBars > 0
                    Repeater {
                        model: 3
                        Rectangle {
                            required property int index
                            width: 2; height: 3 + index * 2
                            anchors.bottom: parent ? parent.bottom : undefined
                            color: index < bar.volumeBars ? bar.activeColor : DesktopTheme.colors.muted
                            opacity: index < bar.volumeBars ? 1 : 0.35
                        }
                    }
                }
                readonly property string tooltipText: {
                    if (modelData.name === "energy") return bar.powerInfo.percent + "%"
                    if (modelData.name === "wifi" && bar.wifiState === "connected" && bar.wifiNetworkName !== "")
                        return bar.wifiNetworkName
                    if (modelData.name === "volume" && bar.audioState === "available"
                            && Number.isFinite(bar.audioLevel) && bar.audioLevel >= 0)
                        return qsTr("%1%").arg(Math.round(bar.audioLevel))
                    return Accessible.description
                }
                HoverHandler {
                    id: statusHover
                    enabled: ["wifi", "bluetooth", "volume", "energy"].includes(statusItem.modelData.name)
                    onHoveredChanged: {
                        if (hovered) bar.hoveredStatusItem = statusItem
                        else if (bar.hoveredStatusItem === statusItem) bar.hoveredStatusItem = null
                    }
                }
                TapHandler {
                    enabled: statusItem.opensPanel
                    acceptedButtons: Qt.LeftButton
                    onTapped: bar.panelRequested(statusItem.modelData.name)
                }
                TapHandler {
                    enabled: bar.quickActionAvailable[statusItem.modelData.name] === true
                    acceptedButtons: Qt.RightButton
                    onTapped: bar.quickActionRequested(statusItem.modelData.name)
                }
            }
        }
    }
}
