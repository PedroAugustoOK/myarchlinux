//@ pragma IconTheme Colloid
//@ pragma UseQApplication
pragma ComponentBehavior: Bound
import QtQuick
import QtCore as QtCore
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "appearance"

ShellRoot {
    id: shell

    readonly property ShellScreen barScreen: Quickshell.screens[0] ?? null
    readonly property var currentBar: Array.from(outputs.instances).find(window => window.modelData === shell.barScreen)
    readonly property bool desktopAppearance: Quickshell.env("MYARCH_LAUNCHER") === "session"
    // Quickshell intercepts relative URLs that leave its configuration directory.
    readonly property string appearanceArtwork: "file://" + Quickshell.shellDir
        .split("/").slice(0, -1).map(encodeURIComponent).join("/") + "/preview/wallpapers/"
    property url selectedWallpaper: ""
    readonly property url desktopWallpaper: String(selectedWallpaper).startsWith("file:") ? selectedWallpaper : ""

    property bool designRefreshPending: false

    function refreshWindowDesign(): void {
        if (designProcess.running) {
            designRefreshPending = true
            return
        }
        designProcess.running = true
    }

    Component.onCompleted: refreshWindowDesign()

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded")
                shell.refreshWindowDesign()
        }
    }

    Process {
        id: designProcess
        command: ["/usr/bin/python3", Quickshell.shellDir + "/window_design.py"]
        stdout: StdioCollector { id: designReply }
        onExited: (code, status) => {
            if (code === 0 && status === 0) {
                try {
                    const result = JSON.parse(designReply.text)
                    if (Number.isInteger(result.border) && result.border >= 0 && result.border <= 20
                            && Number.isInteger(result.radius) && result.radius >= 0 && result.radius <= 100) {
                        DesktopTheme.windowBorder = result.border
                        DesktopTheme.windowRadius = result.radius
                    }
                } catch (error) {
                    console.warn("Cannot read Hyprland window design")
                }
            } else {
                console.warn("Hyprland window design unavailable")
            }
            if (shell.designRefreshPending) {
                shell.designRefreshPending = false
                shell.refreshWindowDesign()
            }
        }
    }

    // Keep separate listeners for the two supported clipboard types.
    Process {
        id: clipboardTextWatcher
        command: ["wl-paste", "--type", "text", "--watch", "/usr/bin/python3",
                  Quickshell.shellDir + "/clipboard_history.py", "store"]
        running: shell.desktopAppearance
    }
    Process {
        id: clipboardImageWatcher
        command: ["wl-paste", "--type", "image/png", "--watch", "/usr/bin/python3",
                  Quickshell.shellDir + "/clipboard_history.py", "store"]
        running: shell.desktopAppearance
    }
    Timer {
        interval: 5000
        repeat: true
        running: shell.desktopAppearance
        onTriggered: {
            if (!clipboardTextWatcher.running) clipboardTextWatcher.running = true
            if (!clipboardImageWatcher.running) clipboardImageWatcher.running = true
        }
    }

    property string recordingMessage: ""
    Timer {
        id: recordingNoticeTimer
        interval: 5000
        onTriggered: shell.recordingMessage = ""
    }

    property string requestedTheme: ""
    property string applyingTheme: ""
    property string persistedTheme: ""
    property bool themeUnavailable: false
    property string themeApplyError: ""
    property string themeCatalogError: ""
    property var themeAdapterStatus: ({})

    function applyTheme(name: string): void {
        if (!desktopAppearance || !DesktopTheme.palettes[name])
            return
        requestedTheme = name
        if (themeProcess.running)
            return
        themeApplyError = ""
        applyingTheme = name
        themeProcess.command = ["/usr/bin/python3", Quickshell.shellDir + "/apply_theme.py",
            JSON.stringify(DesktopTheme.palettes[name])]
        themeProcess.running = true
    }

    function finishTheme(code: int, status: int): void {
        const finished = applyingTheme
        let reply = ({})
        try {
            reply = JSON.parse(themeReply.text)
            themeAdapterStatus = reply.adapters ?? ({})
        } catch (error) {
            themeAdapterStatus = ({})
        }
        if (code === 0 && status === 0) {
            if (finished !== persistedTheme) {
                const settings = desktopSettings.item
                if (/^[a-z0-9-]{1,64}$/.test(persistedTheme))
                    settings.setValue("wallpapers/" + persistedTheme, String(selectedWallpaper))
                DesktopTheme.current = finished
                selectedWallpaper = settings.value("wallpapers/" + finished, "")
                settings.setValue("theme", finished)
                settings.setValue("wallpaper", String(selectedWallpaper))
                settings.sync()
                persistedTheme = finished
            }
            if (themeUnavailable)
                themeCatalogError = ""
            themeUnavailable = false
            themeApplyError = ""
        } else if (requestedTheme === finished) {
            let stage = ""
            let rollbackFailed = false
            try {
                const labels = {"Validation": qsTr("validação"), "Desktop": qsTr("aparência do sistema"),
                    "Nautilus": "Nautilus", "Palette": qsTr("paleta"), "Neovim": "Neovim", "Foot": "Foot",
                    "Greeter": qsTr("tela de login"), "Foot configuration": qsTr("configuração do Foot"),
                    "Hyprland": "Hyprland"}
                stage = labels[reply.stage] ?? ""
                rollbackFailed = (reply.rollback_errors ?? []).length > 0
            } catch (error) {}
            themeApplyError = stage ? qsTr("Falha ao aplicar: %1.").arg(stage)
                                    : qsTr("Não foi possível aplicar o tema ao sistema.")
            if (rollbackFailed)
                themeApplyError += " " + qsTr("Não foi possível restaurar tudo.")
        }
        applyingTheme = ""
        if (requestedTheme !== finished)
            applyTheme(requestedTheme)
    }

    Process {
        id: themeProcess
        stdout: StdioCollector { id: themeReply }
        onExited: (code, status) => shell.finishTheme(code, status)
    }

    FileView {
        id: customThemeFile
        path: shell.desktopAppearance ? String(QtCore.StandardPaths.writableLocation(QtCore.StandardPaths.GenericConfigLocation))
            + "/myarchlinux/themes.json" : ""
        blockLoading: true
        printErrors: false
    }

    Loader {
        id: desktopSettings
        active: shell.desktopAppearance

        sourceComponent: QtCore.Settings {
            location: String(QtCore.StandardPaths.writableLocation(QtCore.StandardPaths.GenericConfigLocation))
                + "/myarchlinux/desktop.ini"
            Component.onCompleted: {
                const userCatalog = customThemeFile.text()
                if (userCatalog && !DesktopTheme.loadCustom(userCatalog))
                    shell.themeCatalogError = qsTr("Não foi possível carregar os temas personalizados.")
                const storedTheme = value("theme", "lavender")
                shell.persistedTheme = storedTheme
                const validTheme = !!DesktopTheme.palettes[storedTheme]
                DesktopTheme.current = validTheme ? storedTheme : "lavender"
                if (!validTheme) {
                    shell.themeUnavailable = true
                    shell.themeCatalogError = qsTr("O tema salvo não está disponível. Escolha outro tema.")
                }
                shell.selectedWallpaper = value("wallpaper", "")
                if (validTheme)
                    Qt.callLater(() => shell.applyTheme(DesktopTheme.current))
            }
        }
    }

    Variants {
        model: shell.desktopAppearance ? Quickshell.screens : []

        PanelWindow {
            id: backgroundWindow

            required property ShellScreen modelData

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: DesktopTheme.colors.desktop
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "myarch-wallpaper"
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}

            Image {
                anchors.fill: parent
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: Math.ceil(parent.width * backgroundWindow.devicePixelRatio)
                sourceSize.height: Math.ceil(parent.height * backgroundWindow.devicePixelRatio)
                source: shell.desktopWallpaper
            }
        }
    }

    Process {
        id: monitorScale

        property string outputName: ""
        property real requestedScale: 1
        property string message: ""
        property int scaleChecks: 0

        command: ["/usr/bin/hyprctl", "eval",
            `hl.monitor({ output = "${outputName}", scale = ${requestedScale} })`]
        stdout: StdioCollector { id: scaleReply }

        onExited: (code, status) => {
            if (code === 0 && status === 0 && scaleReply.text.trim() === "ok") {
                scaleChecks = 0
                verifyScale.restart()
            } else {
                finish(false)
            }
        }

        function apply(output: string, scale: real): void {
            const monitor = Hyprland.monitors.values.find(entry => entry.name === output)
            if (outputName || !monitor || !/^[A-Za-z0-9_.-]+$/.test(output)
                    || ![1, 1.25, 1.5, 2].includes(scale))
                return
            message = ""
            outputName = output
            requestedScale = scale
            running = true
        }

        function finish(success: bool): void {
            verifyScale.stop()
            message = success ? "" : qsTr("O Hyprland não aplicou a escala solicitada.")
            outputName = ""
        }
    }

    Timer {
        id: verifyScale

        interval: 250
        repeat: true
        onTriggered: {
            const monitor = Hyprland.monitors.values.find(entry => entry.name === monitorScale.outputName)
            if (monitor && Math.abs(monitor.scale - monitorScale.requestedScale) < 0.001)
                monitorScale.finish(true)
            else if (++monitorScale.scaleChecks >= 8)
                monitorScale.finish(false)
            else
                Hyprland.refreshMonitors()
        }
    }

    Loader {
        id: notificationBackend
        active: Quickshell.env("MYARCH_NOTIFICATIONS") === "native"
        source: "LiveNotifications.qml"
    }

    Loader {
        id: backlightBackend
        active: Quickshell.env("MYARCH_BACKLIGHT") === "brightnessctl" || shell.desktopAppearance
        sourceComponent: Backlight {
            onLevelRead: percent => shell.currentBar?.levelDisplay.showBrightness(percent)
            onFailed: reason => shell.currentBar?.levelDisplay.showBrightnessError(reason)
        }
    }

    SystemClock {
        id: systemClock
        precision: SystemClock.Minutes
    }

    Process {
        id: recordingToggle
        command: ["/usr/bin/python3", Quickshell.shellDir + "/screenrecord.py", "toggle"]
        stdout: StdioCollector { id: recordingResult }
        onExited: (code, status) => {
            if (code === 0 && recordingResult.text.trim() === "idle")
                shell.currentBar?.togglePanel("record", true)
        }
    }

    IpcHandler {
        target: "theme"

        function apply(name: string): bool {
            if (!shell.desktopAppearance || !DesktopTheme.palettes[name])
                return false
            shell.applyTheme(name)
            return true
        }

        function status(): string {
            return JSON.stringify({ current: DesktopTheme.current, requested: shell.requestedTheme,
                applying: shell.applyingTheme, error: shell.themeApplyError,
                adapters: shell.themeAdapterStatus })
        }
    }

    IpcHandler {
        target: "recording"
        function feedback(message: string): void {
            shell.recordingMessage = message
            recordingNoticeTimer.restart()
        }
        function toggle(): void {
            if (!recordingToggle.running)
                recordingToggle.running = true
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            shell.currentBar?.toggleLauncher()
        }
    }

    IpcHandler {
        target: "panel"

        function toggle(name: string): bool {
            return shell.currentBar?.togglePanel(name, true) ?? false
        }
    }

    IpcHandler {
        target: "osd"

        function volume(value: int, muted: bool): void {
            shell.currentBar?.levelDisplay.showVolume(value, muted)
        }

        function brightness(value: int): void {
            shell.currentBar?.levelDisplay.showBrightness(value)
        }
    }

    IpcHandler {
        target: "audio"

        function adjustOutput(step: int): bool {
            return shell.currentBar?.adjustOutput(step) ?? false
        }

        function toggleOutputMute(): bool {
            return shell.currentBar?.toggleOutputMute() ?? false
        }

        function toggleInputMute(): bool {
            const audio = shell.currentBar?.audio
            if (!audio?.inputAvailable)
                return false
            audio.setInputMuted(!audio.inputMuted)
            return true
        }
    }

    IpcHandler {
        target: "brightness"

        function adjust(step: int): bool { return backlightBackend.item?.request(step) ?? false }
        function report(): bool { return adjust(0) }
    }

    Variants {
        id: outputs

        model: shell.barScreen ? [shell.barScreen] : []

        PanelWindow {
            id: barWindow

            required property ShellScreen modelData
            readonly property alias levelDisplay: levelOsd
            readonly property var audio: audioBackend.item
            readonly property var panels: Object.assign(
                { archMenu, capture, record, calendar, clipboard, wifi, bluetooth, volume, monitor, resources, shortcuts,
                    notifications, ai: agent, systemTray: tray },
                shell.desktopAppearance ? { themes, wallpapers } : {})
            screen: modelData
            anchors {
                top: true
                left: true
                right: true
            }
            margins.top: 10
            margins.left: 10
            margins.right: 10
            implicitHeight: bar.implicitHeight
            exclusiveZone: bar.implicitHeight
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.namespace: "myarch-straight-bar"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            function toggleLauncher(): void {
                launcherSurface.toggle()
            }

            function adjustOutput(step: int): bool {
                if (!audio?.outputAvailable) {
                    levelOsd.showVolumeError()
                    return true
                }
                const level = Math.max(0, Math.min(100, audio.outputVolume + step))
                audio.setOutputVolume(level)
                levelOsd.showVolume(level, audio.muted)
                return true
            }

            function toggleOutputMute(): bool {
                if (!audio?.outputAvailable) {
                    levelOsd.showVolumeError()
                    return true
                }
                const muted = !audio.muted
                audio.setMuted(muted)
                levelOsd.showVolume(audio.outputVolume, muted)
                return true
            }

            function togglePanel(name: string, fromKeyboard: bool): bool {
                if (!Object.keys(panels).includes(name))
                    return false
                if (launcherSurface.visible)
                    launcherSurface.toggle()

                const target = panels[name]
                for (const surface of Object.values(panels)) {
                    if (surface !== target)
                        surface.closePanel()
                }
                if (target.visible)
                    target.closePanel()
                else
                    target.openPanel(fromKeyboard)
                return true
            }

            TopBar {
                id: bar
                anchors.fill: parent
                clockDate: systemClock.date
                activePanel: Object.keys(barWindow.panels).find(name => barWindow.panels[name].visible) ?? ""
                archMenuEnabled: true
                notificationsMuted: notificationsPanel.doNotDisturb
                audioMuted: barWindow.audio?.muted ?? false
                audioState: !audioBackend.item ? "unknown" : barWindow.audio.outputAvailable ? "available" : "unavailable"
                audioLevel: barWindow.audio?.outputAvailable ? barWindow.audio.outputVolume : -1
                wifiState: !wifiBackend.item ? "unknown" : !wifiBackend.item.available ? "unavailable"
                    : !wifiBackend.item.enabled ? "off" : wifiBackend.item.device?.connected ? "connected" : "disconnected"
                wifiStrength: {
                    if (wifiState !== "connected") return -1
                    const signal = wifiBackend.item.entries.find(entry => entry.connected)?.signal
                    return Number.isFinite(signal) ? Math.max(0, Math.min(100, signal)) : -1
                }
                bluetoothState: !bluetoothBackend.item ? "unknown" : !bluetoothBackend.item.available ? "unavailable"
                    : !bluetoothBackend.item.enabled ? "off"
                    : bluetoothBackend.item.entries.some(entry => entry.connected) ? "connected" : "disconnected"
                notificationCount: notificationBackend.item ? notificationBackend.item.recentEntries.length : -1
                trayCount: trayBackend.item ? trayBackend.item.items.length : -1
                activeWorkspace: Hyprland.focusedWorkspace?.id ?? 0
                urgentWorkspaces: Hyprland.workspaces.values
                    .filter(workspace => workspace.id > 0 && workspace.urgent)
                    .map(workspace => workspace.id)
                occupiedWorkspaces: Hyprland.workspaces.values
                    .filter(workspace => workspace.id > 0 && workspace.toplevels.values.length > 0)
                    .map(workspace => workspace.id)
                onWorkspaceRequested: workspace => {
                    if (workspace === activeWorkspace)
                        return
                    if (Hyprland.usingLua)
                        Hyprland.dispatch(`hl.dsp.focus({ workspace = "${workspace}" })`)
                    else
                        Hyprland.dispatch(`workspace ${workspace}`)
                }
                onPanelRequested: name => barWindow.togglePanel(name,
                    ["archMenu", "capture", "calendar", "notifications", "ai", "resources"].includes(name))
            }

            PanelWindow {
                id: statusTooltipWindow
                screen: barWindow.screen
                visible: bar.statusTooltipReady && bar.hoveredStatusText !== "" && bar.activePanel === ""
                color: "transparent"
                anchors.top: true
                anchors.left: true
                margins.top: barWindow.margins.top + bar.height + 8
                margins.left: Math.max(8, Math.min(screen.width - implicitWidth - 8,
                              Math.round(barWindow.margins.left + bar.hoveredStatusX - implicitWidth / 2)))
                implicitWidth: statusTooltip.implicitWidth
                implicitHeight: Math.min(statusTooltip.implicitHeight, Math.max(1, screen.height - margins.top - 8))
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "myarch-status-tooltip"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region {}

                StatusTooltip {
                    id: statusTooltip
                    anchors.fill: parent
                    maximumWidth: Math.max(1, Math.min(280, statusTooltipWindow.screen.width - 16))
                    fontFamily: bar.textFamily
                    message: bar.hoveredStatusText
                }
            }

            PanelWindow {
                id: workspacePreview
                screen: barWindow.screen
                visible: previewDelay.ready && bar.hoveredWorkspace > 0
                color: "transparent"
                anchors.top: true
                anchors.left: true
                margins.top: barWindow.margins.top + bar.height + 8
                margins.left: Math.max(8, Math.min(screen.width - implicitWidth - 8,
                              Math.round(barWindow.margins.left + bar.hoveredWorkspaceX - implicitWidth / 2)))
                implicitWidth: Math.min(300, screen.width - 16)
                implicitHeight: Math.min(previewContent.implicitHeight + 20,
                                         Math.max(1, screen.height - margins.top - 8))
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "myarch-workspace-preview"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region {}

                PanelFrame {
                    anchors.fill: parent
                    clip: true
                    Column {
                        id: previewContent
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 10
                        spacing: 5
                        property var workspace: Hyprland.workspaces.values.find(w => w.id === bar.hoveredWorkspace) ?? null
                        property var windows: workspace?.toplevels.values ?? []
                        Text {
                            width: parent.width
                            text: qsTr("Área de trabalho %1").arg(bar.hoveredWorkspace)
                            textFormat: Text.PlainText
                            color: DesktopTheme.colors.accent
                            font.family: bar.textFamily
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            visible: previewContent.windows.length === 0
                            text: qsTr("Nenhuma janela aberta")
                            textFormat: Text.PlainText
                            color: DesktopTheme.colors.muted
                            font.family: bar.textFamily
                            font.pixelSize: 12
                        }
                        Repeater {
                            model: previewContent.windows.slice(0, 6)
                            Text {
                                required property var modelData
                                width: previewContent.width
                                text: modelData.title || modelData.lastIpcObject?.class || qsTr("Janela")
                                textFormat: Text.PlainText
                                color: DesktopTheme.colors.foreground
                                font.family: bar.textFamily
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                        }
                        Text {
                            width: parent.width
                            visible: previewContent.windows.length > 6
                            text: qsTr("Mais %1 janela(s)").arg(previewContent.windows.length - 6)
                            color: DesktopTheme.colors.muted
                            font.family: bar.textFamily
                            font.pixelSize: 11
                        }
                    }
                }
            }
            Timer {
                id: previewDelay
                property bool ready: false
                interval: 350
                onTriggered: ready = bar.hoveredWorkspace > 0
            }
            Connections {
                target: bar
                function onHoveredWorkspaceChanged() {
                    previewDelay.ready = false
                    if (bar.hoveredWorkspace > 0) previewDelay.restart()
                    else previewDelay.stop()
                }
            }

            PanelWindow {
                screen: barWindow.screen
                visible: levelOsd.showing
                anchors.bottom: true
                margins.bottom: screen.height <= 240 ? 12 : 32
                implicitWidth: Math.min(levelOsd.implicitWidth, screen.width - 24)
                implicitHeight: levelOsd.implicitHeight
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"
                WlrLayershell.namespace: "myarch-level-osd"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region { item: levelOsd; intersection: Intersection.Xor }

                LevelOsd {
                    id: levelOsd
                    anchors.fill: parent
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }

            LauncherSurface {
                id: launcherSurface

                screen: barWindow.screen
                sessionCatalog: Quickshell.env("MYARCH_LAUNCHER") === "session"
                fontFamily: bar.textFamily
                onVisibleChanged: {
                    if (visible) {
                        for (const surface of Object.values(barWindow.panels))
                            surface.closePanel()
                    }
                }
            }

            PanelWindow {
                screen: barWindow.screen
                visible: !!notificationBackend.item?.banner && !notifications.visible
                anchors.top: true
                anchors.right: true
                margins.top: bar.height + barWindow.margins.top + 8
                margins.right: 8
                implicitWidth: Math.min(352, screen.width - 16)
                implicitHeight: bannerContent.implicitHeight
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "myarch-notification-banner"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region { item: bannerContent; intersection: Intersection.Xor }

                NotificationBanner {
                    id: bannerContent
                    anchors.fill: parent
                    fontFamily: bar.textFamily
                    title: notificationBackend.item?.banner?.summary || notificationBackend.item?.banner?.appName || ""
                    message: notificationBackend.item?.banner?.body ?? ""
                    progress: typeof notificationBackend.item?.banner?.hints?.value === "number"
                        ? notificationBackend.item.banner.hints.value : -1
                }
            }

            PanelWindow {
                screen: barWindow.screen
                visible: shell.recordingMessage !== ""
                anchors.bottom: true
                margins.bottom: 28
                implicitWidth: Math.min(440, screen.width - 16)
                implicitHeight: noticeText.implicitHeight + 28
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "myarch-recording-notice"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region { item: noticeFrame; intersection: Intersection.Xor }

                PanelFrame {
                    id: noticeFrame
                    anchors.fill: parent
                    Text {
                        id: noticeText
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.margins: 14
                        text: shell.recordingMessage
                        color: DesktopTheme.colors.foreground
                        font.family: bar.textFamily
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }

            BarPanelSurface {
                id: record
                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                centered: true
                verticallyCentered: true
                preferredWidth: 340
                preferredHeight: 186
                WlrLayershell.namespace: "myarch-screenrecord"
                panel: ScreenRecordPanel {
                    parent: record.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    onRequested: (mode, audio) => Quickshell.execDetached([
                        "/usr/bin/python3", Quickshell.shellDir + "/screenrecord.py",
                        "start", mode, audio ? "audio" : "silent"
                    ])
                }
            }

            Timer {
                id: captureDelay
                property string action: ""
                interval: 220
                onTriggered: {
                    if (action === "screenshot") {
                        Quickshell.execDetached([Quickshell.shellDir + "/screenshot.sh"])
                    } else if (action === "record") {
                        barWindow.togglePanel("record", true)
                    } else if (!captureProcess.running) {
                        captureProcess.command = ["/usr/bin/python3", Quickshell.shellDir + "/capture_action.py", action]
                        captureProcess.running = true
                    } else {
                        shell.recordingMessage = qsTr("Uma captura já está em andamento.")
                        recordingNoticeTimer.restart()
                    }
                }
            }
            Process {
                id: captureProcess
                stderr: StdioCollector { id: captureError }
                onExited: (code, status) => {
                    if (code !== 0 || status !== 0) {
                        shell.recordingMessage = captureError.text.trim() || qsTr("Não foi possível concluir a captura.")
                        recordingNoticeTimer.restart()
                    }
                }
            }
            BarPanelSurface {
                id: capture
                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                centered: true
                verticallyCentered: true
                preferredWidth: capturePanel.preferredWidth
                preferredHeight: capturePanel.preferredHeight
                WlrLayershell.namespace: "myarch-capture"
                panel: ArchMenu {
                    id: capturePanel
                    parent: capture.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                    captureMode: true
                    showPreviewShortcuts: false
                    onOpenRequested: target => {
                        captureDelay.action = target
                        captureDelay.restart()
                    }
                }
            }

            BarPanelSurface {
                id: archMenu

                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                centered: true
                verticallyCentered: true
                preferredWidth: archMenuPanel.preferredWidth
                preferredHeight: archMenuPanel.preferredHeight
                WlrLayershell.namespace: "myarch-arch-menu"
                panel: ArchMenu {
                    id: archMenuPanel

                    parent: archMenu.contentItem
                    width: parent.width
                    height: parent.height
                    compact: archMenu.screen.height < 260
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                    availableTargets: Object.keys(barWindow.panels).concat(["launcher"])
                    showPreviewShortcuts: false
                    onOpenRequested: target => {
                        if (target === "launcher")
                            barWindow.toggleLauncher()
                        else
                            barWindow.togglePanel(target, true)
                    }
                }
            }

            BarPanelSurface {
                id: shortcuts
                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                centered: true
                verticallyCentered: true
                preferredWidth: shortcutPanel.preferredWidth
                preferredHeight: shortcutPanel.preferredHeight
                WlrLayershell.namespace: "myarch-shortcuts"
                onVisibleChanged: {
                    if (visible) {
                        shortcutPanel.entries = []
                        shortcutPanel.liveError = qsTr("Carregando…")
                        shortcutProcess.running = true
                    } else {
                        shortcutProcess.running = false
                        shortcutPanel.entries = []
                        shortcutPanel.liveError = ""
                    }
                }
                panel: ShortcutPanel {
                    id: shortcutPanel
                    parent: shortcuts.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                }
            }

            Timer {
                interval: 3000
                repeat: true
                running: shortcuts.visible
                onTriggered: if (!shortcutProcess.running) shortcutProcess.running = true
            }

            Process {
                id: shortcutProcess
                command: ["/usr/bin/python3", Quickshell.shellDir + "/shortcut_inventory.py"]
                stdout: StdioCollector { id: shortcutReply }
                onExited: (code, status) => {
                    if (!shortcuts.visible)
                        return
                    try {
                        const result = JSON.parse(shortcutReply.text)
                        if (code !== 0 || status !== 0 || !Array.isArray(result.entries))
                            throw new Error("inventory unavailable")
                        if (JSON.stringify(shortcutPanel.entries) !== JSON.stringify(result.entries))
                            shortcutPanel.entries = result.entries
                        shortcutPanel.liveError = ""
                    } catch (error) {
                        shortcutPanel.entries = []
                        shortcutPanel.liveError = qsTr("Atalhos indisponíveis")
                    }
                }
            }

            BarPanelSurface {
                id: resources
                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                centered: true
                verticallyCentered: true
                preferredWidth: 488
                preferredHeight: 620
                WlrLayershell.namespace: "myarch-resources"
                onVisibleChanged: {
                    if (visible) {
                        resourcePanel.snapshot = null
                        resourcePanel.liveError = ""
                        resourceProcess.running = true
                    } else {
                        resourceProcess.running = false
                        resourcePanel.snapshot = null
                    }
                }
                panel: ResourcePanel {
                    id: resourcePanel
                    parent: resources.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                    live: true
                }
            }

            Process {
                id: resourceProcess
                command: ["/usr/bin/python3", Quickshell.shellDir + "/system_metrics.py"]
                stdout: SplitParser {
                    onRead: line => {
                        try {
                            const sample = JSON.parse(line)
                            if (resources.visible && Array.isArray(sample.processes)) {
                                resourcePanel.snapshot = sample
                                resourcePanel.liveError = ""
                            }
                        } catch (error) {
                            resourcePanel.snapshot = null
                            resourcePanel.liveError = qsTr("Leitura indisponível")
                        }
                    }
                }
                onExited: (code, status) => {
                    if (resources.visible) {
                        resourcePanel.snapshot = null
                        resourcePanel.liveError = qsTr("Leitura indisponível")
                    }
                }
            }

            BarPanelSurface {
                id: themes

                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                centered: true
                verticallyCentered: true
                preferredWidth: 452
                preferredHeight: themePanel.preferredHeight
                WlrLayershell.namespace: "myarch-themes"
                panel: ThemePicker {
                    id: themePanel
                    parent: themes.contentItem
                    statusText: shell.themeApplyError || shell.themeCatalogError
                    allowRetry: shell.themeApplyError !== "" || shell.themeUnavailable
                    artworkDirectory: shell.appearanceArtwork
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                    onThemeRequested: name => shell.applyTheme(name)
                }
            }

            BarPanelSurface {
                id: wallpapers

                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                centered: true
                verticallyCentered: true
                preferredWidth: 452
                preferredHeight: 416
                WlrLayershell.namespace: "myarch-wallpapers"
                panel: WallpaperPicker {
                    parent: wallpapers.contentItem
                    artworkDirectory: shell.appearanceArtwork
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                    wallpaper: shell.desktopWallpaper
                    onWallpaperRequested: source => {
                        shell.selectedWallpaper = source
                        desktopSettings.item.setValue("wallpaper", String(source))
                        desktopSettings.item.setValue("wallpapers/" + DesktopTheme.current, String(source))
                        desktopSettings.item.sync()
                    }
                }
            }

            BarPanelSurface {
                id: calendar

                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                centered: true
                preferredWidth: calendarPanel.preferredWidth
                preferredHeight: calendarPanel.preferredHeight
                WlrLayershell.namespace: "myarch-calendar"
                panel: CalendarPanel {
                    id: calendarPanel

                    parent: calendar.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    clockDate: systemClock.date
                    twelveHourClock: bar.twelveHourClock
                    onClockFormatRequested: twelveHour => bar.twelveHourClock = twelveHour
                }
            }

            BarPanelSurface {
                id: clipboard

                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                centered: true
                verticallyCentered: true
                preferredWidth: clipboardPanel.preferredWidth
                preferredHeight: clipboardPanel.preferredHeight
                WlrLayershell.namespace: "myarch-clipboard"
                panel: ClipboardPanel {
                    id: clipboardPanel
                    live: shell.desktopAppearance
                    onCopyRequested: (identifier, paste) => {
                        if (!clipboardAction.running) {
                            clipboardAction.pasteAfter = paste
                            clipboardAction.command = ["/usr/bin/python3", Quickshell.shellDir + "/clipboard_history.py", "copy", identifier]
                            clipboardAction.running = true
                        }
                    }
                    onRemoveRequested: identifier => {
                        if (!clipboardAction.running) {
                            clipboardAction.pasteAfter = false
                            clipboardAction.command = ["/usr/bin/python3", Quickshell.shellDir + "/clipboard_history.py", "delete", identifier]
                            clipboardAction.running = true
                        }
                    }

                    onClearRequested: {
                        if (!clipboardAction.running) {
                            clipboardAction.pasteAfter = false
                            clipboardAction.command = ["/usr/bin/python3", Quickshell.shellDir + "/clipboard_history.py", "clear"]
                            clipboardAction.running = true
                        }
                    }

                    parent: clipboard.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }

            Process {
                id: clipboardAction
                property bool pasteAfter: false
                onExited: (code, status) => {
                    clipboardPanel.feedback = code === 0 ? qsTr("Concluído") : qsTr("Operação indisponível")
                    if (code === 0 && pasteAfter) {
                        clipboard.closePanel()
                        clipboardPasteTimer.restart()
                    }
                    pasteAfter = false
                    if (!clipboardList.running) clipboardList.running = true
                }
            }
            Timer {
                id: clipboardPasteTimer
                interval: 150
                onTriggered: Quickshell.execDetached(["hyprctl", "eval", 'MyArch.universal_key("v", true)'])
            }
            Process {
                id: clipboardPreview
                property string requestedId: ""
                stdout: StdioCollector { id: clipboardPreviewReply }
                onExited: (code, status) => {
                    if (code === 0) {
                        try {
                            const entry = JSON.parse(clipboardPreviewReply.text)
                            if (clipboardPanel.selectedEntry?.id === entry.id) clipboardPanel.livePreview = entry
                        } catch (error) { clipboardPanel.feedback = qsTr("Prévia indisponível") }
                    }
                }
            }
            Timer {
                interval: 500
                repeat: true
                running: clipboard.visible && shell.desktopAppearance
                onTriggered: {
                    const entry = clipboardPanel.selectedEntry
                    if (entry && entry.id !== clipboardPreview.requestedId && !clipboardPreview.running) {
                        clipboardPreview.requestedId = entry.id
                        clipboardPreview.command = ["/usr/bin/python3", Quickshell.shellDir + "/clipboard_history.py", "preview", entry.id]
                        clipboardPreview.running = true
                    }
                    if (!entry) clipboardPreview.requestedId = ""
                }
            }
            Process {
                id: clipboardList
                command: ["/usr/bin/python3", Quickshell.shellDir + "/clipboard_history.py", "list"]
                stdout: StdioCollector { id: clipboardReply }
                onExited: (code, status) => {
                    if (code === 0) {
                        try { clipboardPanel.entries = JSON.parse(clipboardReply.text) }
                        catch (error) { clipboardPanel.feedback = qsTr("Histórico indisponível") }
                    } else {
                        clipboardPanel.feedback = qsTr("Histórico indisponível")
                    }
                }
            }
            Timer {
                interval: 1200
                repeat: true
                running: clipboard.visible && shell.desktopAppearance
                triggeredOnStart: true
                onTriggered: if (!clipboardList.running) clipboardList.running = true
            }

            BarPanelSurface {
                id: notifications

                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                preferredWidth: notificationsPanel.preferredWidth
                preferredHeight: notificationsPanel.preferredHeight
                WlrLayershell.namespace: "myarch-notifications"
                panel: NotificationsPanel {
                    id: notificationsPanel

                    notificationSource: notificationBackend.item
                    fixtureEnabled: !Quickshell.env("MYARCH_NOTIFICATIONS")
                    backendDisabled: Quickshell.env("MYARCH_NOTIFICATIONS") === "disabled"
                    parent: notifications.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }

            Loader {
                id: wifiBackend

                active: Quickshell.env("MYARCH_WIFI") === "networkmanager"
                source: "NetworkManagerWifi.qml"
            }

            QtObject {
                id: unavailableWifi

                readonly property bool available: false
                readonly property bool enabled: false
                readonly property bool hardwareEnabled: false
                readonly property string interfaceName: ""
                readonly property var entries: []
            }

            BarPanelSurface {
                id: wifi

                preferredWidth: wifiPanel.preferredWidth
                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                preferredHeight: wifiPanel.panelHeight
                WlrLayershell.namespace: "myarch-wifi"
                panel: WifiPanel {
                    id: wifiPanel

                    networkStatus: wifiBackend.active ? wifiBackend.item ?? unavailableWifi : null
                    backendLoadFailed: wifiBackend.active && wifiBackend.status === Loader.Error
                    parent: wifi.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }

            Loader {
                id: bluetoothBackend

                active: Quickshell.env("MYARCH_BLUETOOTH") === "bluez"
                source: "BluezBluetooth.qml"
            }

            BarPanelSurface {
                id: bluetooth

                preferredWidth: bluetoothPanel.preferredWidth
                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                preferredHeight: bluetoothPanel.panelHeight
                WlrLayershell.namespace: "myarch-bluetooth"
                panel: BluetoothPanel {
                    id: bluetoothPanel

                    bluetoothStatus: bluetoothBackend.active
                        ? bluetoothBackend.item ?? ({ available: false, enabled: false, entries: [] }) : null
                    parent: bluetooth.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }

            Loader {
                id: audioBackend

                active: Quickshell.env("MYARCH_AUDIO") === "pipewire"
                source: "PipeWireAudio.qml"
            }

            BarPanelSurface {
                id: volume

                preferredWidth: 320
                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                preferredHeight: volumePanel.preferredHeight
                WlrLayershell.namespace: "myarch-volume"
                panel: VolumePanel {
                    id: volumePanel

                    audio: audioBackend.item
                    fixtureEnabled: !audioBackend.active
                    parent: volume.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: monitor

                preferredWidth: 320
                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                preferredHeight: monitorPanel.preferredHeight
                Behavior on preferredHeight {
                    enabled: monitor.visible
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
                WlrLayershell.namespace: "myarch-monitor"
                panel: MonitorPanel {
                    id: monitorPanel
                    backlight: backlightBackend.item

                    monitorStatus: Quickshell.env("MYARCH_MONITORS") === "hyprland"
                        ? Hyprland.monitors.values.filter(output => output.width > 0 && output.height > 0).map(output => ({
                            name: output.name,
                            description: output.description,
                            refreshRate: output.lastIpcObject?.refreshRate,
                            transform: output.lastIpcObject?.transform,
                            width: output.width,
                            height: output.height,
                            scale: output.scale,
                            focused: output === Hyprland.focusedMonitor
                        })) : null
                    liveScaleEnabled: monitorStatus !== null && Hyprland.usingLua
                    scaleChanging: monitorScale.outputName !== ""
                    scaleMessage: monitorScale.message
                    onScaleRequested: (output, scale) => monitorScale.apply(output, scale)
                    parent: monitor.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: agent

                preferredWidth: 320
                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                preferredHeight: agentPanel.preferredHeight
                WlrLayershell.namespace: "myarch-agent"
                panel: AgentPanel {
                    id: agentPanel

                    parent: agent.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    iconFamily: bar.iconFamily
                }
            }

            Loader {
                id: trayBackend

                active: Quickshell.env("MYARCH_TRAY") === "status-notifier"
                source: "StatusNotifierTray.qml"
            }

            BarPanelSurface {
                id: tray

                screen: barWindow.screen
                barHeight: bar.implicitHeight + barWindow.margins.top
                preferredWidth: trayPanel.preferredWidth
                preferredHeight: trayPanel.preferredHeight
                WlrLayershell.namespace: "myarch-tray"

                QsMenuAnchor {
                    id: trayMenu

                    anchor.edges: Edges.Bottom | Edges.Left
                }

                panel: TrayPanel {
                    id: trayPanel

                    items: trayBackend.item?.items ?? null
                    backendLoadFailed: trayBackend.active && trayBackend.status === Loader.Error
                    parent: tray.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.textFamily
                    onMenuRequested: (item, anchorItem) => {
                        if (!item.menu)
                            return
                        if (trayMenu.visible)
                            trayMenu.close()
                        trayMenu.anchor.item = anchorItem
                        trayMenu.menu = item.menu
                        trayMenu.open()
                    }
                    onClosed: {
                        if (trayMenu.visible)
                            trayMenu.close()
                    }
                }
            }
        }
    }
}
