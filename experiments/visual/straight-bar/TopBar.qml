pragma ComponentBehavior: Bound
import QtQml.Models
import QtQuick
import QtQuick.Window
import "appearance"
import "ShellIcons.js" as Icons

Item {
    id: bar

    property real pixelRatio: 1
    property point surfaceOrigin: Qt.point(0, 0)
    readonly property color color: DesktopTheme.colors.bar
    readonly property color strokeColor: DesktopTheme.colors.barAccent
    readonly property int strokeWidth: DesktopTheme.windowBorder
    readonly property real radius: ShellStyle.barRadius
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
    property bool wifiNeedsLogin: false
    property int wifiStrength: -1
    property string wifiNetworkName: ""
    property string bluetoothState: "unknown"
    property string audioState: "unknown"
    property real audioLevel: -1
    property int notificationCount: -1
    property int trayCount: -1
    property bool inlineTrayEnabled: false
    property var trayItems: []
    property var trayApplications: []
    property bool trayMenuOpen: false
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
    property var quickActionAvailable: ({})
    signal panelRequested(string name)
    signal quickActionRequested(string name)
    signal workspaceRequested(int workspace)
    signal trayActivateRequested(var item)
    signal trayMenuRequested(var item, Item anchor)
    readonly property alias menuButton: archLogo
    readonly property alias calendarButton: clock
    readonly property alias resourcesButton: resourceIcon
    readonly property alias statusButtons: statusRow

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
    onVisibleWorkspacesChanged: Qt.callLater(workspaces.syncModel)
    onActiveWorkspaceChanged: Qt.callLater(workspaces.syncModel)
    readonly property real resourceCenterX: resourceIcon.x + resourceIcon.width / 2
    readonly property bool compact: width < 660
    readonly property int horizontalInset: compact ? 6 : 12
    readonly property int statusWidth: compact ? 14 : 27
    readonly property int statusIconSize: compact ? 14 : ShellStyle.iconSize
    readonly property int clockStatusGap: compact ? 4 : ShellStyle.inlineGap
    readonly property color foreground: DesktopTheme.colors.barText
    readonly property color hoverFill: Qt.tint(DesktopTheme.colors.bar,
        Qt.rgba(foreground.r, foreground.g, foreground.b, 0.06))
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
    property string textFamilyOverride
    readonly property string textFamily: textFamilyOverride || plexRegular.name
    property string barTextFamily: textFamily
    readonly property string iconFamily: materialSymbols.name
    readonly property string terminalFamily: "Symbols Nerd Font Mono"
    readonly property bool nerdFontAvailable: nerdSymbols.status === FontLoader.Ready || Qt.fontFamilies().includes(terminalFamily)

    implicitHeight: 34

    function clippedFraction(origin: real, extent: real): real {
        // At fractional scales the layer's start and end round independently.
        const start = Math.round(origin * pixelRatio)
        const end = Math.round((origin + extent) * pixelRatio)
        return Math.max(0, extent - (end - start) / pixelRatio)
    }

    Rectangle {
        id: frame

        readonly property real clippedWidth: bar.clippedFraction(bar.surfaceOrigin.x, bar.width)
        readonly property real clippedHeight: bar.clippedFraction(bar.surfaceOrigin.y, bar.height)
        readonly property real stroke: Math.round(bar.strokeWidth * bar.pixelRatio) / bar.pixelRatio

        anchors.fill: bar
        color: stroke > 0 ? bar.strokeColor : bar.color
        radius: bar.radius
        antialiasing: radius > 0 || clippedWidth > 0 || clippedHeight > 0

        Rectangle {
            anchors.fill: parent
            anchors.margins: frame.stroke
            // The fractional buffer clips the trailing edge and blends the inner edge.
            anchors.rightMargin: frame.stroke + 2 * frame.clippedWidth
            anchors.bottomMargin: frame.stroke + 2 * frame.clippedHeight
            visible: frame.stroke > 0
            color: bar.color
            radius: Math.max(0, frame.radius - frame.stroke)
            antialiasing: frame.antialiasing
        }
    }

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

    Text {
        id: archLogo

        objectName: "archLogo"
        anchors.left: parent.left
        anchors.leftMargin: bar.horizontalInset
        width: bar.compact ? 16 : 24
        height: bar.height
        text: "\uf303"
        color: bar.readable(Qt.color("#a4d5f2"), bar.activePanel === "archMenu"
            ? [DesktopTheme.colors.selected] : [DesktopTheme.colors.bar])
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: nerdSymbols.status === FontLoader.Ready ? nerdSymbols.name : bar.terminalFamily
        font.pixelSize: bar.compact ? 14 : 17
        activeFocusOnTab: bar.archMenuEnabled
        Accessible.role: bar.archMenuEnabled ? Accessible.Button : Accessible.StaticText
        Accessible.name: "Menu MyArchLinux"
        Accessible.onPressAction: {
            if (bar.archMenuEnabled)
                bar.panelRequested("archMenu")
        }
        Keys.onReturnPressed: if (bar.archMenuEnabled) bar.panelRequested("archMenu")
        Keys.onEnterPressed: if (bar.archMenuEnabled) bar.panelRequested("archMenu")
        Keys.onSpacePressed: if (bar.archMenuEnabled) bar.panelRequested("archMenu")

        BarControlHighlight {
            compact: bar.compact
            ink: bar.activeColor
            hoverFill: bar.hoverFill
            allowFocus: bar.activePanel === ""
            visible: bar.archMenuEnabled
            selected: bar.activePanel === "archMenu"
        }

        TapHandler {
            enabled: bar.archMenuEnabled
            onTapped: bar.panelRequested("archMenu")
        }
    }

    ListView {
        id: workspaces

        objectName: "workspaces"
        property list<int> displayedWorkspaces: []
        property int selectedIndex: -1
        property bool slideSelection: false
        readonly property alias selectionMarker: workspaceSelection
        readonly property int cellWidth: Math.max(bar.compact ? 13 : 24,
            Math.ceil(workspaceDigits.advanceWidth(String(displayedWorkspaces[displayedWorkspaces.length - 1] ?? 5))) + 2)
        readonly property real availableWidth: Math.max(0, (activityIndicators.visible ? activityIndicators.x : clock.x) - x - 4)
        property int focusedWorkspace: 0
        anchors.left: archLogo.right
        anchors.leftMargin: bar.compact ? 3 : 6
        height: bar.height
        width: Math.min(count * cellWidth, availableWidth < cellWidth ? availableWidth : Math.floor(availableWidth / cellWidth) * cellWidth)
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        snapMode: ListView.SnapToItem
        keyNavigationEnabled: false
        clip: true
        model: ListModel { id: workspaceModel }

        Item {
            id: workspaceSelection
            objectName: "workspaceActiveBackground"
            parent: workspaces.contentItem
            z: -1
            visible: workspaces.selectedIndex >= 0
            x: workspaces.originX + Math.max(0, workspaces.selectedIndex) * workspaces.cellWidth
            width: workspaces.cellWidth
            height: bar.height

            Behavior on x {
                enabled: workspaces.slideSelection && ShellStyle.animationsEnabled
                NumberAnimation { duration: 180 }
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                color: DesktopTheme.colors.selected
                radius: ShellStyle.controlRadius
            }

            Rectangle {
                objectName: "workspaceActiveLine"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: Math.min(3, ShellStyle.controlRadius)
                anchors.rightMargin: anchors.leftMargin
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 3
                height: 3
                radius: Math.min(height / 2, ShellStyle.controlRadius)
                color: bar.activeColor
            }
        }
        onSelectedIndexChanged: Qt.callLater(revealPreferred)
        onWidthChanged: Qt.callLater(revealPreferred)
        onCellWidthChanged: Qt.callLater(revealPreferred)
        Component.onCompleted: syncModel()

        function syncModel(): void {
            const desired = bar.visibleWorkspaces
            if (displayedWorkspaces.length !== desired.length
                    || !desired.every((workspace, index) => displayedWorkspaces[index] === workspace)) {
                // Keep delegates for surviving workspaces when the list changes.
                let index = 0
                for (const workspace of desired) {
                    while (index < workspaceModel.count && workspaceModel.get(index).workspaceId < workspace)
                        workspaceModel.remove(index)
                    if (index === workspaceModel.count || workspaceModel.get(index).workspaceId !== workspace)
                        workspaceModel.insert(index, { workspaceId: workspace })
                    index++
                }
                if (index < workspaceModel.count)
                    workspaceModel.remove(index, workspaceModel.count - index)
                displayedWorkspaces = desired
            }
            // The marker follows the committed selection even if ListView changes its cursor
            // while removing the previous row.
            const next = displayedWorkspaces.indexOf(bar.activeWorkspace)
            slideSelection = selectedIndex >= 0 && next >= 0
            selectedIndex = next
            currentIndex = selectedIndex
        }

        function reveal(index: int) {
            if (index >= 0 && index < count)
                positionViewAtIndex(index, ListView.Contain)
        }

        function revealPreferred() {
            const focused = displayedWorkspaces.indexOf(focusedWorkspace)
            reveal(focused >= 0 ? focused : selectedIndex)
        }

        function moveFocus(index: int) {
            const target = Math.max(0, Math.min(count - 1, index))
            reveal(target)
            forceLayout()
            itemAtIndex(target)?.forceActiveFocus()
        }

        FontMetrics {
            id: workspaceDigits
            font.family: bar.barTextFamily
            font.pixelSize: bar.compact ? 11 : 13
        }

        WheelHandler {
            target: null
            onWheel: event => bar.scrollWorkspaces(event.angleDelta.y)
        }

        delegate: Text {
            id: cell

            required property int index
            required property int workspaceId
            width: workspaces.cellWidth
            height: bar.height
            text: workspaceId
            color: bar.urgentWorkspaces.includes(workspaceId) && workspaceId !== bar.activeWorkspace
                ? bar.readable(Qt.color(DesktopTheme.colors.error), [DesktopTheme.colors.bar]) : workspaceId === bar.activeWorkspace ? bar.activeColor
                : bar.occupiedWorkspaces.includes(workspaceId) ? bar.occupiedColor : bar.emptyColor
            opacity: 1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: bar.barTextFamily
            font.pixelSize: bar.compact ? 11 : 13
            font.weight: workspaceId === bar.activeWorkspace ? Font.Medium : Font.Normal
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Workspace %1").arg(workspaceId)
            Accessible.checkable: true
            Accessible.checked: workspaceId === bar.activeWorkspace
            Accessible.onPressAction: bar.workspaceRequested(workspaceId)
            onActiveFocusChanged: {
                if (activeFocus) {
                    workspaces.focusedWorkspace = workspaceId
                    workspaces.reveal(index)
                } else if (workspaces.focusedWorkspace === workspaceId) {
                    workspaces.focusedWorkspace = 0
                    Qt.callLater(workspaces.revealPreferred)
                }
            }
            Keys.onLeftPressed: workspaces.moveFocus(index - 1)
            Keys.onRightPressed: workspaces.moveFocus(index + 1)
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
                    workspaces.moveFocus(event.key === Qt.Key_Home ? 0 : workspaces.count - 1)
                    event.accepted = true
                }
            }
            Keys.onReturnPressed: bar.workspaceRequested(workspaceId)
            Keys.onEnterPressed: bar.workspaceRequested(workspaceId)
            Keys.onSpacePressed: bar.workspaceRequested(workspaceId)

            TapHandler { onTapped: bar.workspaceRequested(cell.workspaceId) }
            HoverHandler { id: workspaceHover }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                z: -1
                color: bar.hoverFill
                radius: ShellStyle.controlRadius
                visible: workspaceHover.hovered && cell.workspaceId !== bar.activeWorkspace
            }
            Rectangle {
                objectName: "workspaceOccupiedLine"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: Math.min(3, ShellStyle.controlRadius)
                anchors.rightMargin: anchors.leftMargin
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 3
                height: 2
                radius: Math.min(height / 2, ShellStyle.controlRadius)
                color: bar.urgentWorkspaces.includes(cell.workspaceId) ? cell.color : bar.emptyColor
                visible: bar.occupiedWorkspaces.includes(cell.workspaceId) && cell.workspaceId !== bar.activeWorkspace
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                visible: cell.activeFocus
                color: "transparent"
                radius: ShellStyle.controlRadius
                border.color: bar.activeColor
                border.width: ShellStyle.focusStroke
            }
        }
    }

    Item {
        id: clock

        objectName: "dateTime"
        readonly property int labelInset: bar.compact ? 0 : 8
        readonly property color selectedInk: bar.readable(bar.foreground, [DesktopTheme.colors.selected])
        anchors.centerIn: parent
        // Keep the center unless the resource button would crowd the status group.
        anchors.horizontalCenterOffset: Math.min(0, statusRow.x - resourceIcon.width
            - bar.clockStatusGap - ShellStyle.rowGap - (bar.width + implicitWidth) / 2)
        height: bar.height
        implicitWidth: clockLabels.implicitWidth + 2 * labelInset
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

        BarControlHighlight {
            compact: bar.compact
            anchors.leftMargin: bar.compact ? -2 : 2
            ink: bar.activeColor
            hoverFill: bar.hoverFill
            allowFocus: bar.activePanel === ""
            outlineName: "clockFocusOutline"
            selected: bar.activePanel === "calendar"
            showSelectionMark: false
        }

        Row {
            id: clockLabels
            anchors.centerIn: parent
            height: parent.height
            spacing: bar.compact ? 4 : 9

            Text {
                objectName: "clockDate"
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    const locale = Qt.locale("pt_BR")
                    const weekday = bar.clockDate.toLocaleDateString(locale, bar.compact ? "ddd" : "dddd")
                    return weekday.charAt(0).toLocaleUpperCase() + weekday.slice(1)
                }
                color: bar.activePanel === "calendar" ? clock.selectedInk : bar.emptyColor
                font.family: bar.barTextFamily
                font.pixelSize: bar.compact ? 11 : 12
            }

            Text {
                objectName: "clockTime"
                anchors.verticalCenter: parent.verticalCenter
                text: bar.formattedTime
                color: bar.activePanel === "calendar" ? clock.selectedInk : bar.foreground
                font.family: bar.barTextFamily
                font.features: ({ tnum: 1 })
                font.pixelSize: bar.compact ? 11 : 14
                font.weight: Font.Medium
            }
        }
    }

    Text {
        id: resourceIcon
        objectName: "resources"
        anchors.left: clock.right
        anchors.leftMargin: bar.clockStatusGap
        height: bar.height
        width: bar.statusWidth
        text: Icons.resources
        color: bar.activePanel === "resources" ? bar.activeColor : bar.foreground
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: bar.iconFamily
        font.pixelSize: bar.statusIconSize
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Monitor de recursos")
        Accessible.onPressAction: bar.panelRequested("resources")
        Keys.onReturnPressed: bar.panelRequested("resources")
        Keys.onEnterPressed: bar.panelRequested("resources")
        Keys.onSpacePressed: bar.panelRequested("resources")
        TapHandler { onTapped: bar.panelRequested("resources") }
        BarControlHighlight {
            compact: bar.compact
            ink: bar.activeColor
            hoverFill: bar.hoverFill
            allowFocus: bar.activePanel === ""
            selected: bar.activePanel === "resources"
        }
    }

    Row {
        id: activityIndicators
        objectName: "activityIndicators"
        anchors.right: clock.left
        anchors.rightMargin: bar.clockStatusGap
        anchors.verticalCenter: clock.verticalCenter
        spacing: bar.clockStatusGap
        visible: bar.powerInfo.awake === true || bar.notificationsMuted || bar.recordingActive

        Canvas {
            id: awakeIndicator
            objectName: "stayAwakeIndicator"
            readonly property color indicatorColor: bar.indicatorColor
            width: bar.statusWidth
            height: bar.height
            visible: bar.powerInfo.awake === true
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Manter acordado ativo")
            onVisibleChanged: if (visible) requestPaint()
            onIndicatorColorChanged: if (visible) requestPaint()
            onWidthChanged: if (visible) requestPaint()
            onHeightChanged: if (visible) requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                const size = bar.statusIconSize
                ctx.reset()
                ctx.translate((width - size) / 2, (height - size) / 2)
                ctx.scale(size / 16, size / 16)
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

        Text {
            id: quietIndicator
            objectName: "doNotDisturbIndicator"
            readonly property string tooltipText: qsTr("Não perturbe ativo")
            width: bar.statusWidth
            height: bar.height
            visible: bar.notificationsMuted
            text: Icons.notificationsOff
            color: bar.indicatorColor
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: bar.iconFamily
            font.pixelSize: bar.statusIconSize
            Accessible.role: Accessible.StaticText
            Accessible.name: tooltipText
            HoverHandler {
                onHoveredChanged: {
                    if (hovered) bar.hoveredStatusItem = quietIndicator
                    else if (bar.hoveredStatusItem === quietIndicator) bar.hoveredStatusItem = null
                }
            }
        }

        Item {
            objectName: "recordingIndicator"
            width: bar.statusWidth
            height: bar.height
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

    Row {
        id: statusRow
        objectName: "statusItems"
        anchors.right: parent.right
        anchors.rightMargin: bar.horizontalInset
        anchors.verticalCenter: parent.verticalCenter

        InlineTray {
            id: inlineTray
            visible: bar.inlineTrayEnabled
            objectName: bar.inlineTrayEnabled ? "systemTray" : "inlineTray"
            items: bar.trayItems
            applications: bar.trayApplications
            arrowWidth: bar.statusWidth
            cellWidth: bar.compact ? 24 : 28
            height: bar.height
            maximumWidth: Math.max(arrowWidth, Math.min(180,
                bar.width - bar.horizontalInset * 2 - archLogo.width - workspaces.cellWidth * 2
                - clock.implicitWidth - resourceIcon.width - bar.clockStatusGap - 16
                - (activityIndicators.visible ? activityIndicators.width + bar.clockStatusGap : 0)
                - bar.statusWidth * (bar.hasBattery ? 7 : 6)))
            focusColor: bar.foreground
            menuOpen: bar.trayMenuOpen
            nativeHints: true
            arrowOpensPanel: true
            onArrowRequested: bar.panelRequested("systemTray")
            onActivateRequested: item => bar.trayActivateRequested(item)
            onMenuRequested: (item, anchor) => bar.trayMenuRequested(item, anchor)
            onHoverItemChanged: (item, hovered) => {
                if (hovered) bar.hoveredStatusItem = item
                else if (bar.hoveredStatusItem === item) bar.hoveredStatusItem = null
            }
        }

        Item {
            id: trayButton

            objectName: "systemTray"
            visible: !bar.inlineTrayEnabled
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

            BarControlHighlight {
                compact: bar.compact
                ink: bar.activeColor
                hoverFill: bar.hoverFill
                allowFocus: bar.activePanel === ""
                selected: bar.activePanel === "systemTray"
            }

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
                color: bar.activePanel === "systemTray" ? bar.activeColor : bar.foreground
                font.family: bar.barTextFamily
                font.pixelSize: 15
                Behavior on anchors.horizontalCenterOffset { enabled: ShellStyle.animationsEnabled; NumberAnimation { duration: 120 } }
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
            model: [
                { name: "ai", label: qsTr("IA, agente e assinatura"), glyph: Icons.ai },
                { name: "notifications", label: qsTr("Notificações"), glyph: Icons.notifications },
                { name: "wifi", label: "Wi-Fi", glyph: Icons.wifi },
                { name: "bluetooth", label: "Bluetooth", glyph: Icons.bluetooth },
                { name: "volume", label: "Volume", glyph: Icons.volume },
                { name: "monitor", label: "Monitor", glyph: Icons.monitor },
                { name: "energy", label: qsTr("Energia e bateria"), glyph: "" }
            ]

            Text {
                id: statusItem

                required property var modelData
                readonly property bool opensPanel: ["ai", "wifi", "bluetooth", "volume", "energy", "monitor", "notifications", "resources"].includes(modelData.name)
                objectName: modelData.name
                visible: modelData.name !== "energy" || bar.hasBattery
                width: modelData.name === "energy" && !bar.hasBattery ? 0 : bar.statusWidth
                height: bar.height
                text: {
                    if (modelData.name === "energy") return ""
                    if (modelData.name === "notifications" && bar.notificationsMuted)
                        return Icons.notificationsOff
                    if (modelData.name === "volume" && (bar.audioMuted || (bar.audioState === "available" && bar.volumeBars === 0)))
                        return Icons.volumeOff
                    if (modelData.name === "wifi")
                        return ""
                    if (modelData.name === "bluetooth" && bar.bluetoothState === "off")
                        return Icons.bluetoothOff
                    return modelData.glyph
                }
                color: bar.activePanel === modelData.name ? bar.activeColor : bar.foreground
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.family: bar.iconFamily
                font.pixelSize: bar.statusIconSize
                activeFocusOnTab: opensPanel
                Accessible.role: opensPanel ? Accessible.Button : Accessible.StaticText
                Accessible.name: modelData.label
                Accessible.description: {
                    if (modelData.name === "wifi") {
                        if (bar.wifiNeedsLogin) return qsTr("Wi-Fi requer login")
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
                BarControlHighlight {
                    compact: bar.compact
                    ink: bar.activeColor
                    hoverFill: bar.hoverFill
                    allowFocus: bar.activePanel === ""
                    selected: bar.activePanel === statusItem.modelData.name
                }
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
                    font.family: bar.barTextFamily; font.pixelSize: 10; font.weight: Font.DemiBold
                    color: bar.foreground
                    text: statusItem.modelData.name === "wifi" && (bar.wifiState === "disconnected" || bar.wifiNeedsLogin) ? "!" : "?"
                    visible: (statusItem.modelData.name === "wifi" && (bar.wifiNeedsLogin
                        || ["unknown", "unavailable", "disconnected"].includes(bar.wifiState)))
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
                    if (modelData.name === "wifi" && bar.wifiNeedsLogin) return Accessible.description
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
