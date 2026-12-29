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
import "SessionCommands.js" as SessionCommands
import "TrayNames.js" as TrayNames
import "WallpaperMedia.js" as WallpaperMedia

ShellRoot {
    id: shell

    readonly property ShellScreen barScreen: Quickshell.screens[0] ?? null
    readonly property var currentBar: barScreen
        ? Array.from(outputs.instances).find(window => window.modelData === shell.barScreen) : null
    readonly property var focusedBar: Array.from(outputs.instances).find(window => window.modelData
        && window.modelData.name === Hyprland.focusedMonitor?.name) ?? currentBar
    readonly property bool desktopAppearance: Quickshell.env("MYARCH_LAUNCHER") === "session"
    property bool notificationsEnabled: Quickshell.env("MYARCH_NOTIFICATIONS") === "native"
    property var notificationFullscreen: null
    property bool notificationContextPending: false
    onNotificationsEnabledChanged: if (notificationsEnabled) notificationContextTimer.restart()
    property string notificationOutputName: ""
    readonly property string availableNotificationOutput: {
        const screens = Array.from(Quickshell.screens)
        if (screens.some(screen => screen.name === notificationOutputName)) return notificationOutputName
        return Hyprland.focusedMonitor?.name ?? screens[0]?.name ?? ""
    }
    // Quickshell intercepts relative URLs that leave its configuration directory.
    readonly property string appearanceArtwork: "file://" + Quickshell.shellDir
        .split("/").slice(0, -1).map(encodeURIComponent).join("/") + "/preview/wallpapers/"
    property url selectedWallpaper: ""
    readonly property url desktopWallpaper: String(selectedWallpaper).startsWith("file:") ? selectedWallpaper : ""
    property var wallpaperRequest: null
    property url requestedWallpaper: ""
    property bool usingWallpaperFallback: false
    property url wallpaperFallback: ""
    readonly property url wallpaperSource: wallpaperRequest ? requestedWallpaper
        : (usingWallpaperFallback ? wallpaperFallback : desktopWallpaper)
    readonly property bool wallpaperIsVideo: WallpaperMedia.isVideo(wallpaperSource)
    readonly property var primaryWallpaper: Array.from(wallpaperOutputs.instances)
        .find(output => output.modelData === shell.barScreen) ?? null
    property url wallpaperLoop: ""
    property url wallpaperIntro: ""
    property var wallpaperIntroOutputs: ({})
    property bool wallpaperInitialLoading: true
    readonly property url allowedWallpaperLoop: powerService.info.source === "battery" ? "" : wallpaperLoop
    readonly property bool wallpaperMotionActive: wallpaperIsVideo || WallpaperMedia.isVideo(desktopWallpaper)
        || String(wallpaperIntro) !== "" || String(allowedWallpaperLoop) !== ""
    property string wallpaperVideoError: ""
    property var wallpaperFullscreenOutputs: ({})

    function requestWallpaper(source: url, picker: var): void {
        if (!String(source).startsWith("file:///") || !desktopSettings.item) {
            wallpaperVideoError = qsTr("Não foi possível abrir o papel de parede.")
            picker?.confirmPresentation(picker.applyingSelection, false)
            return
        }
        wallpaperVideoError = ""
        requestedWallpaper = source
        wallpaperRequest = { source: String(requestedWallpaper), theme: DesktopTheme.current, picker }
        wallpaperApplyTimeout.restart()
        Qt.callLater(confirmWallpaper)
    }

    function confirmWallpaper(): void {
        const request = wallpaperRequest
        if (!request || request.theme !== DesktopTheme.current || !primaryWallpaper
                || String(primaryWallpaper.displayedSource) !== String(request.source))
            return
        wallpaperApplyTimeout.stop()
        selectedWallpaper = requestedWallpaper
        usingWallpaperFallback = false
        const settings = desktopSettings.item
        settings.setValue("wallpaper", String(request.source))
        settings.setValue("wallpapers/" + request.theme, String(request.source))
        settings.sync()
        wallpaperRequest = null
        request.picker?.confirmPresentation(request.source, true)
    }

    function cancelWallpaper(): void {
        const request = wallpaperRequest
        if (!request)
            return
        wallpaperApplyTimeout.stop()
        wallpaperRequest = null
        request.picker?.confirmPresentation(request.source, false)
    }

    function wallpaperFailed(output: var, video: bool, source: string): void {
        if (output !== primaryWallpaper || source !== String(wallpaperSource))
            return
        wallpaperVideoError = video ? qsTr("Não foi possível reproduzir o vídeo.") : qsTr("Não foi possível abrir a imagem.")
        if (wallpaperRequest) {
            cancelWallpaper()
        } else if (!String(output.displayedSource) || String(output.displayedSource) === String(source)) {
            const first = DesktopTheme.directoryThemes.find(theme => theme.id === DesktopTheme.current)?.firstBackground ?? ""
            wallpaperFallback = !usingWallpaperFallback && String(first) !== String(source) ? first : ""
            usingWallpaperFallback = true
        }
    }

    Timer {
        id: wallpaperApplyTimeout
        interval: 12000
        onTriggered: {
            shell.wallpaperVideoError = qsTr("O papel de parede demorou para carregar.")
            shell.cancelWallpaper()
        }
    }

    onPrimaryWallpaperChanged: Qt.callLater(confirmWallpaper)
    onWallpaperMotionActiveChanged: {
        if (wallpaperMotionActive) scheduleWallpaperContext()
        else wallpaperFullscreenOutputs = ({})
    }
    onSelectedWallpaperChanged: {
        wallpaperVideoError = ""
        usingWallpaperFallback = false
        wallpaperIntro = ""
        wallpaperIntroOutputs = ({})
        wallpaperLoop = ""
        ++wallpaperLoopProcess.generation
        wallpaperLoopProcess.nextIntro = !wallpaperInitialLoading
        Qt.callLater(refreshWallpaperLoop)
    }

    function finishWallpaperIntro(name: string): void {
        if (!wallpaperIntroOutputs[name])
            return
        const remaining = Object.assign({}, wallpaperIntroOutputs)
        delete remaining[name]
        wallpaperIntroOutputs = remaining
        if (!Object.keys(remaining).length)
            wallpaperIntro = ""
    }

    Connections {
        target: Quickshell
        function onScreensChanged() {
            const names = Array.from(Quickshell.screens).map(screen => screen.name)
            for (const name of Object.keys(shell.wallpaperIntroOutputs)) {
                if (!names.includes(name))
                    shell.finishWallpaperIntro(name)
            }
        }
    }

    function refreshWallpaperLoop(): void {
        if (wallpaperLoopProcess.running) {
            wallpaperLoopProcess.pending = true
            return
        }
        if (!String(desktopWallpaper).startsWith("file:") || WallpaperMedia.isVideo(desktopWallpaper)) return
        wallpaperLoopProcess.requested = String(desktopWallpaper)
        wallpaperLoopProcess.requestGeneration = wallpaperLoopProcess.generation
        wallpaperLoopProcess.requestedIntro = wallpaperLoopProcess.nextIntro
        wallpaperLoopProcess.nextIntro = false
        wallpaperLoopProcess.command = ["/usr/bin/python3", Quickshell.shellDir + "/wallpaper_companion.py", wallpaperLoopProcess.requested]
        wallpaperLoopProcess.running = true
    }

    Process {
        id: wallpaperLoopProcess
        property string requested: ""
        property bool pending: false
        property bool nextIntro: false
        property bool requestedIntro: false
        property int generation: 0
        property int requestGeneration: 0
        stdout: StdioCollector { id: wallpaperLoopReply }
        onExited: (code, status) => {
            if (code === 0 && status === 0 && requestGeneration === generation) {
                try {
                    const result = JSON.parse(wallpaperLoopReply.text)
                    if (result.source === requested && requestedIntro && result.intro && Quickshell.screens.length) {
                        const screens = ({})
                        for (const screen of Quickshell.screens)
                            screens[screen.name] = true
                        shell.wallpaperIntroOutputs = screens
                        shell.wallpaperIntro = result.intro
                    }
                    shell.wallpaperLoop = result.source === requested ? result.loop : ""
                } catch (error) { shell.wallpaperLoop = "" }
            }
            if (pending) {
                pending = false
                Qt.callLater(() => shell.refreshWallpaperLoop())
            }
        }
    }

    PowerService {
        id: powerService
        onInfoChanged: {
            if (info.lowAlert) lowBattery.restart()
            if (info.keyboard >= 0) shell.currentBar?.levelDisplay.showBrightness(info.keyboard)
            if (info.keyboard === -1) shell.currentBar?.levelDisplay.showBrightnessError("Teclado indisponível")
        }
        live: shell.desktopAppearance && Quickshell.env("MYARCH_POWER") !== "disabled"
    }

    Timer { id: lowBattery; interval: 10000 }
    Timer { id: outputsChangedTimer; interval: 500; onTriggered: powerService.request("outputs") }

    Process {
        id: sessionOperation
        property var sourcePanel: null
        stdout: StdioCollector { id: sessionOperationOutput }
        onExited: (code, status) => {
            if (!sourcePanel) return
            if (code !== 0 || (command[1] === "dispatch" && sessionOperationOutput.text.trim() !== "ok")) {
                sourcePanel.feedbackIsError = true
                sourcePanel.feedback = qsTr("Não foi possível concluir a ação.")
            } else
                sourcePanel.close()
            sourcePanel = null
        }
    }

    property bool designRefreshPending: false
    property string cornerStyleError: ""
    property string motionPreference: ""
    property string motionError: ""
    property bool motionInitialized: false

    function refreshWindowDesign(): void {
        if (designProcess.running) {
            designRefreshPending = true
            return
        }
        designProcess.apply(DesktopTheme.cornerStyle, false)
    }

    Component.onCompleted: if (!desktopAppearance) refreshWindowDesign()

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["monitoradded", "monitorremoved"].includes(event.name)) outputsChangedTimer.restart()
            const layer = event.data ?? ""
            if (["openlayer", "closelayer"].includes(event.name)
                    && (layer === "myarch-straight-bar" || !layer.startsWith("myarch-")))
                workAreaRefresh.restart()
            if (["fullscreen", "activewindow", "activewindowv2", "focusedmon", "focusedmonv2", "workspace", "workspacev2", "closewindow", "movewindowv2"].includes(event.name) && shell.notificationsEnabled)
                notificationContextTimer.restart()
            if (shell.wallpaperMotionActive && ["fullscreen", "activewindow", "activewindowv2", "focusedmon", "focusedmonv2",
                    "workspace", "workspacev2", "activespecial", "closewindow", "movewindowv2", "monitoradded", "monitorremoved"].includes(event.name))
                shell.scheduleWallpaperContext()
            if (event.name === "configreloaded") {
                workAreaRefresh.restart()
                shell.refreshWindowDesign()
                if (shell.desktopAppearance && desktopSettings.item)
                    motionProcess.synchronize()
            }
        }
    }

    Timer {
        id: workAreaRefresh
        interval: 80
        onTriggered: Hyprland.refreshMonitors()
    }

    Process {
        id: motionProcess
        property string action: "read"
        property bool requestedByUser: false
        property bool pendingSync: false
        command: ["/usr/bin/python3", Quickshell.shellDir + "/motion_control.py", action]
        stdout: StdioCollector { id: motionReply }

        function synchronize(): void {
            if (running) { pendingSync = true; return }
            requestedByUser = false
            action = shell.motionPreference || "read"
            running = true
        }
        function setEnabled(enabled: bool): void {
            if (running) return
            requestedByUser = true
            action = enabled ? "on" : "off"
            shell.motionError = ""
            running = true
        }
        onExited: (code, status) => {
            try {
                const result = JSON.parse(motionReply.text)
                if (code !== 0 || status !== 0 || typeof result.enabled !== "boolean")
                    throw new Error("animation setting unavailable")
                ShellStyle.animationsEnabled = result.enabled
                shell.motionError = ""
                if (requestedByUser && desktopSettings.item) {
                    shell.motionPreference = result.enabled ? "on" : "off"
                    desktopSettings.item.setValue("animationsEnabled", shell.motionPreference)
                    desktopSettings.item.sync()
                }
            } catch (error) {
                shell.motionError = qsTr("Não foi possível aplicar as animações no Hyprland.")
            }
            shell.motionInitialized = true
            if (pendingSync) {
                pendingSync = false
                Qt.callLater(() => motionProcess.synchronize())
            }
        }
    }

    function scheduleWallpaperContext(): void {
        if (!wallpaperContextTimer.running)
            wallpaperContextTimer.start()
    }

    Timer {
        id: wallpaperContextTimer
        interval: 80
        onTriggered: {
            if (wallpaperContext.running) wallpaperContext.pending = true
            else wallpaperContext.running = true
        }
    }
    Process {
        id: wallpaperContext
        property bool pending: false
        command: ["/usr/bin/python3", Quickshell.shellDir + "/wallpaper_visibility.py"]
        stdout: StdioCollector { id: wallpaperContextReply }
        onExited: (code, status) => {
            if (!shell.wallpaperMotionActive) {
                shell.wallpaperFullscreenOutputs = ({})
                pending = false
                return
            }
            if (code === 0 && status === 0) {
                try { shell.wallpaperFullscreenOutputs = JSON.parse(wallpaperContextReply.text) }
                catch (error) {}
            }
            if (pending) {
                pending = false
                shell.scheduleWallpaperContext()
            }
        }
    }

    Process {
        id: designProcess
        property string style: ""
        property bool requestedByUser: false
        readonly property int requestedRadius: style === "rounded" ? DesktopTheme.roundedRadius
            : style === "sharp" ? 0 : -1
        command: ["/usr/bin/python3", Quickshell.shellDir + "/window_design.py"]
            .concat(requestedRadius >= 0 ? [String(requestedRadius)] : [])
        stdout: StdioCollector { id: designReply }

        function apply(newStyle: string, userRequest: bool): void {
            if (running) return
            style = newStyle
            requestedByUser = userRequest
            running = true
        }

        onExited: (code, status) => {
            try {
                if (code !== 0 || status !== 0)
                    throw new Error("Hyprland window design unavailable")
                const result = JSON.parse(designReply.text)
                if (!Number.isInteger(result.border) || result.border < 0 || result.border > 20
                        || !Number.isInteger(result.radius) || result.radius < 0 || result.radius > 100
                        || (requestedRadius >= 0 && result.radius !== requestedRadius))
                    throw new Error("Invalid Hyprland window design")
                DesktopTheme.windowBorder = result.border
                DesktopTheme.compositorRadius = result.radius
                if (requestedByUser && desktopSettings.item) {
                    DesktopTheme.cornerStyle = style
                    desktopSettings.item.setValue("cornerStyle", style)
                    desktopSettings.item.sync()
                }
                shell.cornerStyleError = ""
            } catch (error) {
                shell.cornerStyleError = qsTr("Não foi possível sincronizar os cantos com o Hyprland.")
                console.warn(error.message)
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
    property string recordingState: "idle"
    readonly property bool recordingActive: recordingState === "recording"

    function requestRecordingToggle(showWhenIdle: bool): void {
        if (recordingToggle.running)
            return
        recordingToggle.showWhenIdle = showWhenIdle
        recordingToggle.running = true
    }

    Process {
        id: recordingStatus
        command: ["/usr/bin/python3", Quickshell.shellDir + "/screenrecord.py", "status", "--watch"]
        running: shell.desktopAppearance
        stdout: SplitParser {
            onRead: line => shell.recordingState = line.trim()
        }
        onExited: (code, status) => shell.recordingState = "idle"
    }
    Timer {
        interval: 5000
        repeat: true
        running: shell.desktopAppearance
        onTriggered: if (!recordingStatus.running) recordingStatus.running = true
    }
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
    property string directoryThemeError: ""
    property var themeAdapterStatus: ({})
    property var defaultApps: ({})
    property string defaultAppsError: ""

    Process {
        id: defaultAppsProcess
        stdout: StdioCollector { id: defaultAppsReply }
        stderr: StdioCollector { id: defaultAppsErrors }

        function request(args: var) {
            if (running)
                return
            shell.defaultAppsError = ""
            command = ["/usr/bin/python3", Quickshell.shellDir + "/../hyprland/default_apps.py", ...args]
            running = true
        }

        onExited: (code, status) => {
            if (code === 0 && status === 0) {
                try {
                    shell.defaultApps = JSON.parse(defaultAppsReply.text)
                    return
                } catch (error) {
                    shell.defaultAppsError = qsTr("Resposta inválida das preferências.")
                }
            } else {
                shell.defaultAppsError = defaultAppsErrors.text.trim() || qsTr("Não foi possível acessar os aplicativos padrão.")
            }
        }
    }

    function applyTheme(name: string): void {
        if (!desktopAppearance || !DesktopTheme.palettes[name])
            return
        cancelWallpaper()
        requestedTheme = name
        if (themeProcess.running)
            return
        themeApplyError = ""
        applyingTheme = name
        const refreshed = directoryThemeCatalog.pendingEntry
        const colors = refreshed?.id === name ? refreshed.colors : DesktopTheme.palettes[name]
        themeProcess.command = ["/usr/bin/python3", Quickshell.shellDir + "/apply_theme.py", JSON.stringify(colors)]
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
        const refreshed = directoryThemeCatalog.pendingEntry
        directoryThemeCatalog.pendingEntry = null
        if (code === 0 && status === 0) {
            if (refreshed?.id === finished)
                DesktopTheme.loadDirectories(DesktopTheme.directoryThemes.map(entry => entry.id === finished ? refreshed : entry))
            if (finished !== persistedTheme) {
                cancelWallpaper()
                const settings = desktopSettings.item
                if (/^[A-Za-z0-9_][A-Za-z0-9._+-]{0,63}$/.test(persistedTheme))
                    settings.setValue("wallpapers/" + persistedTheme, String(selectedWallpaper))
                DesktopTheme.current = finished
                const remembered = settings.value("wallpapers/" + finished, "__myarch_no_wallpaper_choice__")
                const directoryTheme = DesktopTheme.directoryThemes.find(entry => entry.id === finished)
                selectedWallpaper = remembered === "__myarch_no_wallpaper_choice__"
                    ? (directoryTheme?.firstBackground ?? "") : remembered
                if (remembered === "__myarch_no_wallpaper_choice__" && String(selectedWallpaper) !== "")
                    settings.setValue("wallpapers/" + finished, String(selectedWallpaper))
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

    Process {
        id: directoryThemeCatalog
        command: ["/usr/bin/python3", Quickshell.shellDir + "/theme_catalog.py"]
        property bool initializing: false
        property bool refreshing: false
        property var pendingEntry: null
        stdout: StdioCollector { id: directoryThemeReply }
        onExited: (code, status) => {
            try {
                const result = JSON.parse(directoryThemeReply.text)
                // Keep the current palette visible until its adapters have succeeded.
                const next = refreshing && !themeProcess.running && !shell.themeUnavailable
                    ? result.themes.find(entry => entry.id === DesktopTheme.current) : null
                if (!initializing) {
                    const protectedIds = [DesktopTheme.current, shell.applyingTheme, shell.requestedTheme]
                    for (const current of DesktopTheme.directoryThemes.filter(entry => protectedIds.includes(entry.id))) {
                        const index = result.themes.findIndex(entry => entry.id === current.id)
                        if (index >= 0) result.themes[index] = current
                        else result.themes.push(current)
                    }
                }
                if (code !== 0 || status !== 0 || !DesktopTheme.loadDirectories(result.themes))
                    throw new Error("invalid catalog")
                shell.directoryThemeError = result.invalid?.length
                    ? qsTr("Temas inválidos: %1").arg(result.invalid.slice(0, 3).join(", ")) : ""
                if (next && JSON.stringify(next.colors) !== JSON.stringify(DesktopTheme.colors)) {
                    pendingEntry = next
                    shell.applyTheme(DesktopTheme.current)
                }
            } catch (error) {
                shell.directoryThemeError = qsTr("Não foi possível carregar os temas em pastas.")
            }
            refreshing = false
            if (initializing) {
                initializing = false
                const settings = desktopSettings.item
                const storedTheme = settings.value("theme", "oraculo-dark")
                shell.persistedTheme = storedTheme
                const validTheme = !!DesktopTheme.palettes[storedTheme]
                DesktopTheme.current = validTheme ? storedTheme : "oraculo-dark"
                if (!validTheme) {
                    shell.themeCatalogError = ""
                }
                const first = DesktopTheme.directoryThemes.find(theme => theme.id === storedTheme)?.firstBackground ?? ""
                const remembered = validTheme ? settings.value("wallpapers/" + storedTheme, first) : first
                shell.selectedWallpaper = settings.value("wallpaper", remembered)
                shell.wallpaperInitialLoading = false
                Qt.callLater(() => shell.applyTheme(DesktopTheme.current))
            }
        }
    }

    Loader {
        id: desktopSettings
        active: shell.desktopAppearance

        sourceComponent: QtCore.Settings {
            location: String(QtCore.StandardPaths.writableLocation(QtCore.StandardPaths.GenericConfigLocation))
                + "/myarchlinux/desktop.ini"
            Component.onCompleted: {
                const style = value("cornerStyle", "")
                DesktopTheme.cornerStyle = style === "sharp" || style === "rounded" ? style : ""
                shell.refreshWindowDesign()
                const motion = String(value("animationsEnabled", ""))
                shell.motionPreference = motion === "on" || motion === "off" ? motion : ""
                if (shell.motionPreference) ShellStyle.animationsEnabled = shell.motionPreference === "on"
                Qt.callLater(() => motionProcess.synchronize())
                if (Quickshell.env("MYARCH_NOTIFICATIONS") === "disabled" && value("nativeNotifications", false))
                    notificationGate.running = true
                directoryThemeCatalog.initializing = true
                directoryThemeCatalog.running = true
            }
        }
    }

    Variants {
        id: wallpaperOutputs
        model: shell.desktopAppearance ? Quickshell.screens : []

        PanelWindow {
            id: backgroundWindow

            required property ShellScreen modelData
            readonly property url displayedSource: artwork.displayedSource
            readonly property var videoLoader: artwork.videoLoader ?? wallpaperVideo
            readonly property bool suspendVideo: !modelData || powerService.covering
                || !!shell.wallpaperFullscreenOutputs[modelData.name]
            readonly property bool intro: !!modelData && !!shell.wallpaperIntroOutputs[modelData.name]
            readonly property url companionSource: shell.usingWallpaperFallback || WallpaperMedia.isVideo(shell.desktopWallpaper)
                || String(displayedSource) !== String(shell.desktopWallpaper)
                ? "" : intro ? shell.wallpaperIntro : shell.allowedWallpaperLoop
            property url failedCompanion: ""
            onCompanionSourceChanged: if (String(companionSource) !== "") failedCompanion = ""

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

            WallpaperTransition {
                id: artwork
                anchors.fill: parent
                source: shell.wallpaperSource
                backgroundColor: DesktopTheme.colors.desktop
                pixelRatio: backgroundWindow.devicePixelRatio
                allowAudio: backgroundWindow.modelData === Quickshell.screens[0]
                suspendVideo: backgroundWindow.suspendVideo
                onLoadFailed: (video, media) => shell.wallpaperFailed(backgroundWindow, video, media)
                onPresented: if (backgroundWindow === shell.primaryWallpaper) shell.confirmWallpaper()
            }

            Loader {
                id: wallpaperVideo
                anchors.fill: parent
                active: String(backgroundWindow.companionSource) !== ""
                        && String(backgroundWindow.companionSource) !== String(backgroundWindow.failedCompanion)
                opacity: !item?.frameReady ? 0 : artwork.transitioning ? 1 - artwork.pendingFrame.opacity : 1
                Behavior on opacity {
                    enabled: ShellStyle.animationsEnabled && wallpaperVideo.active && !artwork.transitioning
                    NumberAnimation { duration: 180; easing.type: Easing.OutQuad }
                }
                source: active ? Qt.resolvedUrl("VideoWallpaper.qml") : ""
                onLoaded: {
                    item.oneShot = Qt.binding(() => backgroundWindow.intro)
                    item.suspended = Qt.binding(() => backgroundWindow.suspendVideo)
                    item.wallpaperSource = Qt.binding(() => backgroundWindow.companionSource)
                }
                function failCompanion(source: string): void {
                    if (source !== String(backgroundWindow.companionSource))
                        return
                    if (backgroundWindow === shell.primaryWallpaper)
                        shell.wallpaperVideoError = qsTr("Não foi possível reproduzir a animação do papel de parede.")
                    backgroundWindow.failedCompanion = source
                    if (backgroundWindow.intro)
                        shell.finishWallpaperIntro(backgroundWindow.modelData.name)
                }
                onStatusChanged: if (status === Loader.Error) Qt.callLater(failCompanion, String(backgroundWindow.companionSource))
                Connections {
                    target: wallpaperVideo.item
                    function onPlaybackError(message) {
                        Qt.callLater(wallpaperVideo.failCompanion, String(wallpaperVideo.item.wallpaperSource))
                    }
                    function onFinished() {
                        if (backgroundWindow.intro)
                            shell.finishWallpaperIntro(backgroundWindow.modelData.name)
                    }
                }
            }
        }
    }

    Process {
        id: monitorScale

        property string outputName: ""
        property real requestedScale: 1
        property string message: ""
        property int scaleChecks: 0
        property bool saving: false

        command: saving ? ["/usr/bin/python3", Quickshell.shellDir + "/desktop_preferences.py", outputName, String(requestedScale)]
            : ["/usr/bin/hyprctl", "eval",
            `hl.monitor({ output = "${outputName}", scale = ${requestedScale} })`]
        stdout: StdioCollector { id: scaleReply }

        onExited: (code, status) => {
            if (saving) {
                finish(code === 0 && status === 0 ? "" : qsTr("A escala foi aplicada, mas não pôde ser salva."))
            } else if (code === 0 && status === 0 && scaleReply.text.trim() === "ok") {
                scaleChecks = 0
                verifyScale.restart()
            } else {
                rejectScale()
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

        function save(): void {
            verifyScale.stop()
            saving = true
            running = true
        }

        function rejectScale(): void {
            finish(qsTr("O Hyprland não aplicou a escala solicitada."))
        }

        function finish(error: string): void {
            verifyScale.stop()
            saving = false
            message = error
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
                monitorScale.save()
            else if (++monitorScale.scaleChecks >= 8)
                monitorScale.rejectScale()
            else
                Hyprland.refreshMonitors()
        }
    }

    Loader {
        id: notificationBackend
        active: shell.notificationsEnabled
        source: "LiveNotifications.qml"
    }

    Connections {
        target: notificationBackend.item
        function onBannerChanged() {
            if (notificationBackend.item?.banner && !notificationBackend.item.bannerHovered)
                shell.notificationOutputName = Hyprland.focusedMonitor?.name ?? shell.barScreen?.name ?? ""
        }
    }

    Process {
        id: notificationGate
        command: ["/usr/bin/python3", Quickshell.shellDir + "/notification_gate.py"]
        stdout: StdioCollector { id: notificationGateResult }
        onExited: (code, status) => {
            if (code === 0 && notificationGateResult.text.trim() === "yes")
                shell.notificationsEnabled = true
        }
    }

    Timer {
        id: notificationContextTimer
        interval: 60
        onTriggered: {
            if (notificationContext.running) shell.notificationContextPending = true
            else notificationContext.running = true
        }
    }
    Process {
        id: notificationContext
        command: ["/usr/bin/python3", Quickshell.shellDir + "/notification_fullscreen.py"]
        stdout: StdioCollector { id: notificationContextResult }
        onExited: (code, status) => {
            const result = notificationContextResult.text.trim()
            shell.notificationFullscreen = code === 0 && result === "true" ? true
                : code === 0 && result === "false" ? false : null
            if (shell.notificationContextPending) {
                shell.notificationContextPending = false
                notificationContextTimer.restart()
            }
        }
    }
    Binding {
        target: notificationBackend.item
        property: "fullscreen"
        value: shell.notificationFullscreen === true
        when: !!notificationBackend.item
    }

    IpcHandler {
        target: "notifications"
        function enable(): bool {
            if (!shell.desktopAppearance || Quickshell.env("MYARCH_NOTIFICATIONS") === "off") return false
            desktopSettings.item?.setValue("nativeNotifications", true)
            if (!notificationGate.running) notificationGate.running = true
            return true
        }
        function status(): string {
            return JSON.stringify({enabled: shell.notificationsEnabled, ready: !!notificationBackend.item,
                                   quiet: notificationBackend.item?.quiet ?? false,
                                   count: notificationBackend.item?.recentEntries.length ?? 0,
                                   historyCount: notificationBackend.item?.historyEntries.length ?? 0,
                                   historyReady: notificationBackend.item?.storeReady ?? false,
                                   fullscreen: shell.notificationFullscreen,
                                   banner: !!notificationBackend.item?.banner})
        }
        function toggleQuiet(): void {
            if (notificationBackend.item) notificationBackend.item.quiet = !notificationBackend.item.quiet
        }
        function act(): void {
            if (notificationBackend.item && !notificationBackend.item.actLatest())
                shell.openNotificationCenter(false)
        }
        function dismissOne(): void { notificationBackend.item?.dismissLatest() }
        function dismissAll(): void { notificationBackend.item?.dismissAll() }
        function keyboard(): void { shell.openNotificationCenter(false) }
        function showHistory(): void { shell.openNotificationCenter(true) }
    }

    function openNotificationCenter(history: bool): void {
        const window = shell.focusedBar
        const surface = window?.panels.notifications
        if (!surface) return
        if (surface.visible) {
            if (history) surface.panel.showHistoryView()
            else surface.closePanel()
            return
        }
        surface.panel.requestHistory = history
        window.togglePanel("notifications", true)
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
        property bool showWhenIdle: true
        command: ["/usr/bin/python3", Quickshell.shellDir + "/screenrecord.py", "toggle"]
        stdout: StdioCollector { id: recordingResult }
        onExited: (code, status) => {
            if (code !== 0 || status !== 0) {
                shell.recordingMessage = qsTr("Controle de gravação indisponível.")
                recordingNoticeTimer.restart()
            } else if (recordingToggle.showWhenIdle && recordingResult.text.trim() === "idle") {
                shell.currentBar?.togglePanel("record", true)
            }
        }
    }

    IpcHandler {
        target: "theme"

        function refresh(): bool {
            if (!shell.desktopAppearance || directoryThemeCatalog.running || themeProcess.running || shell.themeUnavailable)
                return false
            directoryThemeCatalog.refreshing = true
            directoryThemeCatalog.running = true
            return true
        }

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
        function status(): bool { return shell.recordingActive }
        function feedback(message: string): void {
            shell.recordingMessage = message
            recordingNoticeTimer.restart()
        }
        function toggle(): void { shell.requestRecordingToggle(true) }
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

    SocketServer {
        active: shell.desktopAppearance
        path: {
            const runtime = Quickshell.env("XDG_RUNTIME_DIR")
            const display = Quickshell.env("WAYLAND_DISPLAY")?.split("/").pop()
            return runtime && display ? runtime + "/myarch-level-" + display + ".sock" : ""
        }

        handler: Socket {
            id: levelClient
            property bool answered: false
            parser: SplitParser {
                onRead: action => {
                    if (levelClient.answered)
                        return
                    levelClient.answered = true
                    let accepted = false
                    switch (action) {
                    case "volume-up": accepted = audioControls.adjustOutput(5); break
                    case "volume-down": accepted = audioControls.adjustOutput(-5); break
                    case "volume-mute": accepted = audioControls.toggleOutputMute(); break
                    case "brightness-up": accepted = brightnessControls.adjust(5); break
                    case "brightness-down": accepted = brightnessControls.adjust(-5); break
                    }
                    levelClient.write(accepted ? "true\n" : "false\n")
                    levelClient.flush()
                    levelClient.connected = false
                }
            }
        }
    }

    IpcHandler {
        id: audioControls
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
        id: brightnessControls
        target: "brightness"

        function adjust(step: int): bool { return backlightBackend.item?.request(step) ?? false }
        function report(): bool { return adjust(0) }
    }

    component BarButtonCutout: Region {
        required property Item control
        required property point barOffset
        required property bool onBarOutput

        x: Math.floor(barOffset.x + control.x)
        y: Math.floor(barOffset.y + control.y)
        width: onBarOutput && control.visible ? Math.ceil(barOffset.x + control.x + control.width) - x : 0
        height: onBarOutput && control.visible ? Math.ceil(barOffset.y + control.y + control.height) - y : 0
        intersection: Intersection.Subtract
    }

    Loader {
        id: wifiBackend

        active: Quickshell.env("MYARCH_WIFI") === "networkmanager"
        source: "NetworkManagerWifi.qml"
        onLoaded: item.panelOpen = Qt.binding(() => Array.from(outputs.instances)
            .some(window => window.panels.wifi.visible))
    }

    Loader {
        id: bluetoothBackend

        active: Quickshell.env("MYARCH_BLUETOOTH") === "bluez"
        source: "BluezBluetooth.qml"
    }

    Variants {
        id: outputs

        model: shell.barScreen ? [shell.barScreen] : []

        PanelWindow {
            id: barWindow

            required property ShellScreen modelData
            readonly property var monitorState: modelData ? Hyprland.monitorFor(modelData) : null
            readonly property int observedWorkspace: monitorState?.activeWorkspace?.id ?? 0
            readonly property var reserved: monitorState?.lastIpcObject?.reserved ?? []
            readonly property int workAreaRightMargin: (reserved[2] ?? 0) + 8
            readonly property int workAreaBottomMargin: (reserved[3] ?? 0) + 8
            readonly property rect workArea: {
                const left = (reserved[0] ?? 0) + 8
                const top = Math.max(margins.top + bar.implicitHeight, reserved[1] ?? 0) + 8
                return Qt.rect(left, top, Math.max(1, (modelData?.width ?? 1) - left - workAreaRightMargin),
                    Math.max(1, (modelData?.height ?? 1) - top - workAreaBottomMargin))
            }
            readonly property real workAreaCenterX: workArea.x + workArea.width / 2
            property int activeWorkspace: 0
            onObservedWorkspaceChanged: if (observedWorkspace > 0) activeWorkspace = observedWorkspace
            Component.onCompleted: if (observedWorkspace > 0) activeWorkspace = observedWorkspace
            readonly property alias levelDisplay: levelOsd
            readonly property var audio: audioBackend.item
            readonly property var panels: Object.assign(
                { archMenu, capture, record, calendar, clipboard, wifi, bluetooth, volume, monitor, resources, shortcuts,
                    notifications, ai: agent, systemTray: tray, trayAppMenu },
                shell.desktopAppearance ? { themes, wallpapers, energy, session, packages, aur, flatpak,
                    removePackages, removeFlatpaks } : {})
            readonly property var activeSurface: launcherSurface.visible ? launcherSurface
                : Object.values(panels).find(surface => surface.visible) ?? null
            screen: modelData
            anchors {
                top: true
                left: true
                right: true
            }
            margins.top: 10
            margins.left: 10
            margins.right: 10
            color: "transparent"
            implicitHeight: bar.implicitHeight
            exclusiveZone: bar.implicitHeight
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.namespace: "myarch-straight-bar"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            function toggleLauncher(): void {
                trayAppMenu.cancelPending()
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
                trayAppMenu.cancelPending()
                const target = panels[name]
                if (target.visible) {
                    target.closePanel()
                    return true
                }

                // Map the destination before retiring the previous surface so the backdrop stays mapped.
                target.openPanel(fromKeyboard)
                if (launcherSurface.visible)
                    launcherSurface.closePanel()
                for (const surface of Object.values(panels)) {
                    if (surface !== target)
                        surface.closePanel()
                }
                return true
            }

            function openTrayAppMenu(item: var, centerX: real): void {
                if (!item?.hasMenu || !item.menu || !Number.isFinite(centerX)) return
                const sameMenu = trayAppMenu.ownerItem === item && (trayAppMenu.visible || trayMenuGate.pending)
                trayAppMenu.cancelPending()
                if (trayAppMenu.visible) trayAppMenu.closePanel()
                if (sameMenu) return
                for (const surface of Object.values(panels))
                    if (surface !== trayAppMenu) surface.closePanel()
                if (launcherSurface.visible) launcherSurface.closePanel()
                trayAppMenu.ownerItem = item
                trayAppMenu.anchorCenterX = centerX
                trayAppMenu.menuStack = [item.menu]
                trayMenuGate.begin(trayAppMenu.menuEntries.length > 0)
            }

            TopBar {
                id: bar
                anchors.fill: parent
                pixelRatio: barWindow.devicePixelRatio
                surfaceOrigin: Qt.point(barWindow.margins.left, barWindow.margins.top)
                barTextFamily: ShellStyle.monoAvailable ? ShellStyle.monoFamily : bar.textFamily
                clockDate: systemClock.date
                activePanel: Object.keys(barWindow.panels).find(name => barWindow.panels[name].visible) ?? ""
                powerInfo: powerService.info
                recordingActive: shell.recordingActive
                archMenuEnabled: true
                notificationsMuted: notificationsPanel.doNotDisturb
                quickActionAvailable: ({
                    wifi: wifiBackend.item?.writable === true && !wifiBackend.item.busy,
                    bluetooth: bluetoothBackend.item?.writable === true && !bluetoothBackend.item.busy,
                    volume: barWindow.audio?.playbackMuteAvailable === true
                })
                audioMuted: barWindow.audio?.muted ?? false
                audioState: !audioBackend.item ? "unknown" : barWindow.audio.outputAvailable ? "available" : "unavailable"
                audioLevel: barWindow.audio?.outputAvailable ? barWindow.audio.outputVolume : -1
                wifiState: !wifiBackend.item ? "unknown" : !wifiBackend.item.available ? "unavailable"
                    : !wifiBackend.item.enabled ? "off" : wifiBackend.item.device?.connected ? "connected" : "disconnected"
                wifiNeedsLogin: ["portal", "partial-portal"].includes(wifiBackend.item?.connectivity?.state)
                wifiNetworkName: wifiState === "connected"
                    ? (wifiBackend.item?.entries?.find(entry => entry.connected)?.name ?? "") : ""
                wifiStrength: {
                    if (wifiState !== "connected") return -1
                    const signal = wifiBackend.item?.entries?.find(entry => entry.connected)?.signal
                    return Number.isFinite(signal) ? Math.max(0, Math.min(100, signal)) : -1
                }
                bluetoothState: !bluetoothBackend.item ? "unknown" : !bluetoothBackend.item.available ? "unavailable"
                    : !bluetoothBackend.item.enabled ? "off"
                    : bluetoothBackend.item.entries.some(entry => entry.connected) ? "connected" : "disconnected"
                notificationCount: notificationBackend.item ? notificationBackend.item.recentEntries.length : -1
                trayCount: trayBackend.item ? trayBackend.item.items.length : -1
                inlineTrayEnabled: true
                trayItems: trayBackend.item?.items ?? []
                trayApplications: launcherSurface.desktopApps
                trayMenuOpen: trayAppMenu.visible || trayMenuGate.pending
                onTrayActivateRequested: item => { trayAppMenu.cancelPending(); item.activate() }
                onTrayMenuRequested: (item, anchor) => {
                    if (anchor)
                        barWindow.openTrayAppMenu(item, barWindow.margins.left + anchor.mapToItem(bar, anchor.width / 2, 0).x)
                }
                activeWorkspace: barWindow.activeWorkspace
                urgentWorkspaces: Hyprland.workspaces.values
                    .filter(workspace => workspace.id > 0 && workspace.urgent)
                    .map(workspace => workspace.id)
                occupiedWorkspaces: Hyprland.workspaces.values
                    .filter(workspace => workspace.id > 0 && workspace.toplevels.values.length > 0)
                    .map(workspace => workspace.id)
                onWorkspaceRequested: workspace => {
                    if (workspace === activeWorkspace && Hyprland.focusedMonitor?.name === barWindow.modelData.name)
                        return
                    if (Hyprland.usingLua)
                        Hyprland.dispatch(`hl.dsp.focus({ workspace = "${workspace}" })`)
                    else
                        Hyprland.dispatch(`workspace ${workspace}`)
                }
                onPanelRequested: name => barWindow.togglePanel(name,
                    ["archMenu", "capture", "calendar", "notifications", "ai", "resources", "energy"].includes(name))
                onQuickActionRequested: name => {
                    if (!quickActionAvailable[name])
                        return
                    switch (name) {
                    case "wifi":
                        wifiBackend.item.setPower(!wifiBackend.item.enabled)
                        break
                    case "bluetooth":
                        bluetoothBackend.item.setPower(!bluetoothBackend.item.enabled)
                        break
                    case "volume":
                        levelOsd.showPlaybackMute(barWindow.audio.togglePlaybackMute())
                        break
                    }
                }
            }

            BarPanelSurface {
                id: trayAppMenu
                screen: barWindow.screen
                workArea: barWindow.workArea
                preferredWidth: trayAppMenuPanel.preferredWidth
                preferredHeight: trayAppMenuPanel.preferredHeight
                Behavior on preferredHeight {
                    enabled: trayAppMenu.visible && ShellStyle.animationsEnabled
                    NumberAnimation { duration: 90; easing.type: Easing.OutCubic }
                }
                WlrLayershell.namespace: "myarch-tray-app-menu"
                property var ownerItem: null
                property var menuStack: []
                property int openerRevision: 0
                function cancelPending(): void {
                    if (!trayMenuGate.pending) return
                    trayMenuGate.cancel()
                    ownerItem = null
                    menuStack = []
                }
                onVisibleChanged: if (!visible) { ownerItem = null; menuStack = [] }
                readonly property var activeOpener: {
                    const revision = openerRevision
                    return menuStack.length ? menuOpeners.objectAt(menuStack.length - 1) : null
                }
                readonly property var menuEntries: activeOpener?.children?.values ?? []
                onMenuEntriesChanged: trayMenuGate.update(menuEntries.length > 0)
                TrayMenuGate {
                    id: trayMenuGate
                    onReady: if (trayAppMenu.ownerItem && trayAppMenu.menuStack.length)
                        trayAppMenu.openPanel(true)
                }
                Instantiator {
                    id: menuOpeners
                    model: trayAppMenu.menuStack
                    delegate: QsMenuOpener {
                        required property var modelData
                        menu: modelData
                    }
                    onObjectAdded: trayAppMenu.openerRevision++
                    onObjectRemoved: trayAppMenu.openerRevision++
                }
                panel: TrayAppMenu {
                    id: trayAppMenuPanel
                    parent: trayAppMenu.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    entries: trayAppMenu.menuEntries
                    depth: Math.max(0, trayAppMenu.menuStack.length - 1)
                    appName: TrayNames.displayName(trayAppMenu.ownerItem, launcherSurface.desktopApps)
                    submenuTitle: depth ? trayAppMenu.menuStack[depth]?.text ?? "" : ""
                    checkBoxType: QsMenuButtonType.CheckBox
                    radioType: QsMenuButtonType.RadioButton
                    onEntryRequested: entry => {
                        if (entry.hasChildren)
                            trayAppMenu.menuStack = trayAppMenu.menuStack.concat([entry])
                        else {
                            entry.triggered()
                            trayAppMenu.closePanel()
                        }
                    }
                    onBackRequested: if (trayAppMenu.menuStack.length > 1)
                        trayAppMenu.menuStack = trayAppMenu.menuStack.slice(0, -1)
                }
            }

            Connections {
                target: trayBackend.item
                function onItemsChanged() {
                    if ((trayAppMenu.visible || trayMenuGate.pending)
                            && !trayBackend.item?.items.includes(trayAppMenu.ownerItem)) {
                        trayAppMenu.cancelPending()
                        if (trayAppMenu.visible) trayAppMenu.closePanel()
                    }
                }
            }

            PanelWindow {
                id: statusTooltipWindow
                screen: barWindow.screen
                visible: bar.statusTooltipReady && bar.hoveredStatusText !== "" && bar.activePanel === ""
                color: "transparent"
                anchors.top: true
                anchors.left: true
                margins.top: barWindow.workArea.y
                margins.left: Math.max(barWindow.workArea.x,
                    Math.min(barWindow.workArea.x + barWindow.workArea.width - implicitWidth,
                             Math.round(barWindow.margins.left + bar.hoveredStatusX - implicitWidth / 2)))
                implicitWidth: statusTooltip.implicitWidth
                implicitHeight: Math.min(statusTooltip.implicitHeight, barWindow.workArea.height)
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "myarch-status-tooltip"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region {}

                StatusTooltip {
                    id: statusTooltip
                    anchors.fill: parent
                    maximumWidth: Math.min(280, barWindow.workArea.width)
                    fontFamily: bar.barTextFamily
                    message: bar.hoveredStatusText
                }
            }

            PanelWindow {
                screen: barWindow.screen
                visible: levelOsd.showing
                anchors.bottom: true
                anchors.left: true
                margins.left: Math.round(barWindow.workAreaCenterX - implicitWidth / 2)
                margins.bottom: barWindow.workAreaBottomMargin
                    + Math.min(barWindow.workArea.height - implicitHeight, barWindow.workArea.height <= 188 ? 4 : 24)
                implicitWidth: Math.min(levelOsd.implicitWidth, barWindow.workArea.width)
                implicitHeight: Math.min(levelOsd.implicitHeight, barWindow.workArea.height)
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"
                WlrLayershell.namespace: "myarch-level-osd"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region {}

                LevelOsd {
                    id: levelOsd
                    anchors.fill: parent
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            Variants {
                model: Quickshell.screens
                PanelWindow {
                    id: backdrop
                    required property ShellScreen modelData
                    screen: modelData
                    visible: barWindow.activeSurface !== null
                    anchors { top: true; bottom: true; left: true; right: true }
                    exclusionMode: ExclusionMode.Ignore
                    WlrLayershell.namespace: "myarch-panel-dismiss"
                    WlrLayershell.layer: WlrLayer.Top
                    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                    // Keep the backdrop painted but let the bar receive its own button clicks.
                    mask: Region {
                        id: barMask
                        item: backdrop.contentItem
                        readonly property point origin: Qt.point(barWindow.margins.left, barWindow.margins.top)
                        readonly property bool isBarOutput: backdrop.screen === barWindow.screen
                        BarButtonCutout { control: bar.menuButton; barOffset: barMask.origin; onBarOutput: barMask.isBarOutput }
                        BarButtonCutout { control: bar.calendarButton; barOffset: barMask.origin; onBarOutput: barMask.isBarOutput }
                        BarButtonCutout { control: bar.resourcesButton; barOffset: barMask.origin; onBarOutput: barMask.isBarOutput }
                        BarButtonCutout { control: bar.statusButtons; barOffset: barMask.origin; onBarOutput: barMask.isBarOutput }
                    }
                    color: barWindow.activeSurface?.dimBackground ? "#55000000" : "transparent"
                    Behavior on color {
                        enabled: backdrop.visible && ShellStyle.animationsEnabled
                        ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onPressed: barWindow.activeSurface?.closePanel()
                    }
                }
            }

            LauncherSurface {
                id: launcherSurface

                screen: barWindow.screen
                externalDismiss: true
                workArea: barWindow.workArea
                sessionCatalog: Quickshell.env("MYARCH_LAUNCHER") === "session"
                fontFamily: bar.barTextFamily
                onVisibleChanged: {
                    if (visible) {
                        trayAppMenu.cancelPending()
                        for (const surface of Object.values(barWindow.panels))
                            surface.closePanel()
                    }
                }
            }

            PanelWindow {
                id: notificationBannerWindow
                screen: barWindow.screen
                visible: !powerService.covering
                    && (lowBattery.running || (!!notificationBackend.item?.banner && !notifications.visible))
                    && barWindow.screen?.name === shell.availableNotificationOutput
                onVisibleChanged: if (!visible && barWindow.screen?.name === shell.availableNotificationOutput)
                    notificationBackend.item?.setBannerHovered(false)
                anchors.top: true
                anchors.right: true
                margins.top: barWindow.workArea.y
                margins.right: barWindow.workAreaRightMargin
                implicitWidth: Math.min(352, barWindow.workArea.width)
                implicitHeight: bannerContent.implicitHeight
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "myarch-notification-banner"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region { item: bannerContent.interactive ? bannerContent : null }

                NotificationBannerStack {
                    id: bannerContent
                    anchors.fill: parent
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                    maximumHeight: barWindow.workArea.height
                    interactive: !lowBattery.running
                    animateUpdates: notificationBannerWindow.visible
                    entries: lowBattery.running ? [{ title: qsTr("Bateria baixa"), message: qsTr("Conecte o carregador"),
                        glyph: "\ue1a3", critical: true, progress: powerService.info.percent }]
                        : (notificationBackend.item?.bannerEntries ?? [])
                    onActivated: id => notificationBackend.item?.activateBanner(id)
                    onDismissed: id => notificationBackend.item?.dismissBannerEntry(id)
                    onSourceDismissed: notificationBackend.item?.dismissBanner()
                    onInteractiveChanged: if (!interactive && barWindow.screen?.name === shell.availableNotificationOutput)
                        notificationBackend.item?.setBannerHovered(false)
                    onHoverChanged: hovered => notificationBackend.item?.setBannerHovered(hovered)
                }
            }

            PanelWindow {
                screen: barWindow.screen
                visible: shell.recordingMessage !== ""
                anchors.bottom: true
                anchors.left: true
                margins.left: Math.round(barWindow.workAreaCenterX - implicitWidth / 2)
                margins.bottom: barWindow.workAreaBottomMargin + Math.min(20, barWindow.workArea.height - implicitHeight)
                implicitWidth: Math.min(440, barWindow.workArea.width)
                implicitHeight: Math.min(noticeText.implicitHeight + 28, barWindow.workArea.height)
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
                        textFormat: Text.PlainText
                        color: DesktopTheme.colors.foreground
                        font.family: bar.barTextFamily
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }

            BarPanelSurface {
                id: record
                dimBackground: true
                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: recordPanel.preferredWidth
                preferredHeight: recordPanel.choosingAudio ? recordPanel.preferredHeight : recordPanel.preferredStatusHeight
                WlrLayershell.namespace: "myarch-screenrecord"
                panel: ScreenRecordPanel {
                    id: recordPanel
                    parent: record.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                    recordingState: shell.recordingState
                    onStopRequested: shell.requestRecordingToggle(false)
                    onRequested: (mode, audio) => Quickshell.execDetached([
                        "/usr/bin/python3", Quickshell.shellDir + "/screenrecord.py",
                        "start", mode, audio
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
                dimBackground: true
                screen: barWindow.screen
                workArea: barWindow.workArea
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
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                    captureMode: true
                    compact: (capture.screen?.height ?? 600) < 300
                    showPreviewShortcuts: false
                    onOpenRequested: target => {
                        if (target === "record") {
                            barWindow.togglePanel("record", true)
                        } else {
                            captureDelay.action = target
                            captureDelay.restart()
                        }
                    }
                }
            }

            Process {
                id: packageTerminal
                stderr: StdioCollector { id: packageTerminalError }

                onExited: (code, status) => {
                    if (code !== 0 || status !== 0)
                        Quickshell.execDetached(["/usr/bin/notify-send", "--app-name=MyArch",
                            qsTr("Pacotes MyArch"), packageTerminalError.text.trim()
                                || qsTr("Não foi possível abrir o terminal de pacotes.")])
                }
            }

            BarPanelSurface {
                id: archMenu
                dimBackground: true

                screen: barWindow.screen
                workArea: barWindow.workArea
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
                    compact: archMenu.heightBudget < 230
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                    allowCornerStyle: shell.desktopAppearance
                    cornerStyleBusy: designProcess.running
                    cornerStyleError: shell.cornerStyleError
                    allowAnimationControl: shell.desktopAppearance
                    animationsBusy: !shell.motionInitialized || motionProcess.running
                    animationsError: shell.motionError
                    defaultApps: shell.desktopAppearance ? shell.defaultApps : null
                    defaultAppsBusy: defaultAppsProcess.running
                    defaultAppsError: shell.defaultAppsError
                    availableTargets: Object.keys(barWindow.panels).concat(["launcher"], shell.desktopAppearance ? ["update"] : [],
                        powerService.actions,
                        powerService.live ? ["logout", "reboot", "poweroff"] : [])
                    showPreviewShortcuts: false
                    onCornerStyleRequested: style => designProcess.apply(style, true)
                    onAnimationsRequested: enabled => motionProcess.setEnabled(enabled)
                    onDefaultAppsRequested: defaultAppsProcess.request(["list"])
                    onDefaultAppRequested: (role, desktopId) => defaultAppsProcess.request(["set", role, desktopId])
                    onOpenRequested: (target, packageTarget) => {
                        if (target === "update" || packageTarget) {
                            archMenu.closePanel()
                            if (!packageTerminal.running) {
                                const monitor = barWindow.screen?.name ?? ""
                                const args = target === "update" ? ["launch-update", "--monitor", monitor]
                                    : ["launch-curated", "--monitor", monitor, packageTarget]
                                packageTerminal.command = ["/usr/bin/python3", Quickshell.shellDir + "/package_installer.py", ...args]
                                packageTerminal.running = true
                            }
                        } else if (["logout", "reboot", "poweroff"].includes(target)) {
                            sessionPanel.requestedAction = target
                            barWindow.togglePanel("session", true)
                        } else if (powerService.actions.includes(target))
                            powerService.request(target)
                        else if (target === "launcher")
                            barWindow.toggleLauncher()
                        else
                            barWindow.togglePanel(target, true)
                    }
                }
            }

            BarPanelSurface {
                id: packages
                dimBackground: true
                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: officialInstaller.preferredWidth
                preferredHeight: officialInstaller.preferredHeight
                WlrLayershell.namespace: "myarch-packages-official"
                panel: PackageInstaller {
                    id: officialInstaller
                    parent: packages.contentItem
                    width: parent.width
                    height: parent.height
                    source: "official"
                    outputName: packages.screen?.name ?? ""
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: aur
                dimBackground: true
                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: aurInstaller.preferredWidth
                preferredHeight: aurInstaller.preferredHeight
                WlrLayershell.namespace: "myarch-packages-aur"
                panel: PackageInstaller {
                    id: aurInstaller
                    parent: aur.contentItem
                    width: parent.width
                    height: parent.height
                    source: "aur"
                    outputName: aur.screen?.name ?? ""
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: flatpak
                dimBackground: true
                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: flatpakInstaller.preferredWidth
                preferredHeight: flatpakInstaller.preferredHeight
                WlrLayershell.namespace: "myarch-packages-flatpak"
                panel: PackageInstaller {
                    id: flatpakInstaller
                    parent: flatpak.contentItem
                    width: parent.width
                    height: parent.height
                    source: "flatpak"
                    outputName: flatpak.screen?.name ?? ""
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: removePackages
                dimBackground: true
                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: archRemover.preferredWidth
                preferredHeight: archRemover.preferredHeight
                WlrLayershell.namespace: "myarch-remove-packages"
                panel: PackageInstaller {
                    id: archRemover
                    parent: removePackages.contentItem
                    width: parent.width
                    height: parent.height
                    source: "arch"
                    removing: true
                    outputName: removePackages.screen?.name ?? ""
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: removeFlatpaks
                dimBackground: true
                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: flatpakRemover.preferredWidth
                preferredHeight: flatpakRemover.preferredHeight
                WlrLayershell.namespace: "myarch-remove-flatpaks"
                panel: PackageInstaller {
                    id: flatpakRemover
                    parent: removeFlatpaks.contentItem
                    width: parent.width
                    height: parent.height
                    source: "flatpak"
                    removing: true
                    outputName: removeFlatpaks.screen?.name ?? ""
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: session
                dimBackground: true
                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: sessionPanel.preferredWidth
                preferredHeight: sessionPanel.preferredHeight
                WlrLayershell.namespace: "myarch-session"
                panel: SessionPanel {
                    id: sessionPanel
                    parent: session.contentItem
                    width: parent.width
                    height: parent.height
                    compact: session.heightBudget < 230
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                    live: powerService.live
                    availableActions: powerService.live ? powerService.actions.concat(["logout", "reboot", "poweroff"]) : []
                    onActionRequested: action => {
                        if (powerService.actions.includes(action)) {
                            session.closePanel()
                            powerService.request(action)
                            return
                        }
                        const args = SessionCommands.command(action)
                        if (args.length === 0 || sessionOperation.running) {
                            feedbackIsError = true
                            feedback = qsTr("Ação indisponível.")
                            return
                        }
                        feedback = qsTr("Enviando solicitação…")
                        sessionOperation.sourcePanel = sessionPanel
                        sessionOperation.command = args
                        sessionOperation.running = true
                    }
                }
            }

            BarPanelSurface {
                id: shortcuts
                dimBackground: true
                screen: barWindow.screen
                workArea: barWindow.workArea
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
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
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
                workArea: barWindow.workArea
                anchorCenterX: barWindow.margins.left + bar.resourceCenterX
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
                    fontFamily: bar.barTextFamily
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
                dimBackground: true

                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: 680
                preferredHeight: themePanel.preferredHeight
                WlrLayershell.namespace: "myarch-themes"
                onVisibleChanged: if (visible && !directoryThemeCatalog.running) directoryThemeCatalog.running = true
                panel: ThemePicker {
                    id: themePanel
                    parent: themes.contentItem
                    statusText: shell.themeApplyError || shell.themeCatalogError || shell.directoryThemeError
                        || ((themePanel.choice?.compatibility?.length ?? 0) > 0
                            ? qsTr("Recursos do tema parcialmente suportados.") : "")
                    allowRetry: shell.themeApplyError !== "" || shell.themeUnavailable
                    artworkDirectory: shell.appearanceArtwork
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                    onThemeRequested: name => shell.applyTheme(name)
                    onModeRequested: mode => shell.applyTheme(DesktopTheme.family + "-" + mode)
                }
            }

            BarPanelSurface {
                id: wallpapers
                dimBackground: true

                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: 680
                preferredHeight: wallpaperPanel.preferredHeight
                WlrLayershell.namespace: "myarch-wallpapers"
                panel: WallpaperPicker {
                    id: wallpaperPanel
                    parent: wallpapers.contentItem
                    themeCollection: true
                    confirmOnDesktop: true
                    wallpaperPreviews: wallpaperCache.thumbnails
                    themeId: DesktopTheme.current
                    artworkDirectory: shell.appearanceArtwork
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                    wallpaper: shell.usingWallpaperFallback ? shell.primaryWallpaper?.displayedSource ?? "" : shell.desktopWallpaper
                    playbackError: shell.wallpaperVideoError
                    directoryBackground: DesktopTheme.names.find(entry => entry.key === DesktopTheme.current)?.backgroundDir ?? ""
                    directoryTheme: DesktopTheme.directoryThemes.some(entry => entry.id === DesktopTheme.current)
                    onWallpaperRequested: source => shell.requestWallpaper(source, wallpaperPanel)
                    onWallpaperCancelled: source => {
                        if (shell.wallpaperRequest?.picker === wallpaperPanel && String(shell.wallpaperRequest.source) === String(source))
                            shell.cancelWallpaper()
                    }
                }
            }

            WallpaperPreviewCache {
                id: wallpaperCache
                candidates: wallpaperPanel.thumbnailCandidates
                themeId: wallpaperPanel.themeId
                pickerOpen: wallpaperPanel.visible
            }

            BarPanelSurface {
                id: calendar

                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                preferredWidth: calendarPanel.preferredWidth
                preferredHeight: calendarPanel.preferredHeight
                WlrLayershell.namespace: "myarch-calendar"
                panel: CalendarPanel {
                    id: calendarPanel

                    parent: calendar.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    clockDate: systemClock.date
                    twelveHourClock: bar.twelveHourClock
                    onClockFormatRequested: twelveHour => bar.twelveHourClock = twelveHour
                }
            }

            BarPanelSurface {
                id: clipboard
                dimBackground: true

                screen: barWindow.screen
                workArea: barWindow.workArea
                centered: true
                verticallyCentered: true
                preferredWidth: clipboardPanel.preferredWidth
                preferredHeight: clipboardPanel.preferredHeight
                WlrLayershell.namespace: "myarch-clipboard"
                onVisibleChanged: if (!visible) clipboardPanel.livePreview = ({})
                panel: ClipboardPanel {
                    id: clipboardPanel
                    live: shell.desktopAppearance
                    onEntriesChanged: {
                        livePreview = ({})
                        clipboardPreviews.invalidate()
                    }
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
                    fontFamily: bar.barTextFamily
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
                    if (clipboardList.running) clipboardList.write("refresh\n")
                }
            }
            Timer {
                id: clipboardPasteTimer
                interval: 150
                onTriggered: Quickshell.execDetached(["hyprctl", "eval", 'MyArch.universal_key("v", true)'])
            }
            ClipboardPreviewController {
                id: clipboardPreviews
                active: clipboard.visible && shell.desktopAppearance
                selectedId: clipboardPanel.selectedEntry?.id ?? ""
                onRequested: identifier => {
                    clipboardPreview.requestedId = identifier
                    clipboardPreview.command = ["/usr/bin/python3", Quickshell.shellDir + "/clipboard_history.py", "preview", identifier]
                    clipboardPreview.running = true
                }
                onReady: entry => clipboardPanel.livePreview = entry
                onFailed: clipboardPanel.feedback = qsTr("Prévia indisponível")
            }
            Process {
                id: clipboardPreview
                property string requestedId: ""
                stdout: StdioCollector { id: clipboardPreviewReply }
                onExited: (code, status) => {
                    let entry = null
                    if (code === 0 && status === 0) {
                        try { entry = JSON.parse(clipboardPreviewReply.text) }
                        catch (error) { /* Invalid output is reported by the controller. */ }
                    }
                    clipboardPreviews.complete(requestedId, entry)
                }
            }
            Process {
                id: clipboardList
                command: ["/usr/bin/python3", Quickshell.shellDir + "/clipboard_history.py", "watch"]
                stdinEnabled: true
                running: shell.desktopAppearance
                stdout: SplitParser {
                    onRead: line => {
                        try {
                            const snapshot = JSON.parse(line)
                            if (!Array.isArray(snapshot)) throw new Error("Invalid clipboard history")
                            clipboardPanel.replaceEntries(snapshot)
                            if (clipboardPanel.feedback === qsTr("Histórico indisponível"))
                                clipboardPanel.feedback = ""
                        } catch (error) { clipboardPanel.feedback = qsTr("Histórico indisponível") }
                    }
                }
                onExited: {
                    clipboardPanel.feedback = qsTr("Histórico indisponível")
                    clipboardRetry.restart()
                }
            }
            Timer {
                id: clipboardRetry
                interval: 2000
                onTriggered: if (shell.desktopAppearance) clipboardList.running = true
            }

            BarPanelSurface {
                id: notifications

                screen: barWindow.screen
                workArea: barWindow.workArea
                preferredWidth: notificationsPanel.preferredWidth
                preferredHeight: notificationsPanel.preferredHeight
                WlrLayershell.namespace: "myarch-notifications"
                panel: NotificationsPanel {
                    id: notificationsPanel

                    notificationSource: notificationBackend.item
                    fixtureEnabled: !Quickshell.env("MYARCH_NOTIFICATIONS") && !shell.notificationsEnabled
                    backendDisabled: !shell.notificationsEnabled && ["disabled", "off"].includes(Quickshell.env("MYARCH_NOTIFICATIONS"))
                    parent: notifications.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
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
                workArea: barWindow.workArea
                preferredHeight: wifiPanel.panelHeight
                WlrLayershell.namespace: "myarch-wifi"
                panel: WifiPanel {
                    id: wifiPanel

                    networkStatus: wifiBackend.active ? wifiBackend.item ?? unavailableWifi : null
                    backendLoadFailed: wifiBackend.active && wifiBackend.status === Loader.Error
                    parent: wifi.contentItem
                    heightBudget: wifi.heightBudget + 8
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: bluetooth

                preferredWidth: bluetoothPanel.preferredWidth
                screen: barWindow.screen
                workArea: barWindow.workArea
                preferredHeight: bluetoothPanel.panelHeight
                WlrLayershell.namespace: "myarch-bluetooth"
                panel: BluetoothPanel {
                    id: bluetoothPanel

                    bluetoothStatus: bluetoothBackend.active
                        ? bluetoothBackend.item ?? ({ available: false, enabled: false, entries: [] }) : null
                    parent: bluetooth.contentItem
                    heightBudget: bluetooth.heightBudget + 8
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            Loader {
                id: audioBackend

                active: Quickshell.env("MYARCH_AUDIO") === "pipewire"
                source: "PipeWireAudio.qml"
            }

            BarPanelSurface {
                id: energy
                screen: barWindow.screen
                workArea: barWindow.workArea
                preferredWidth: powerPanel.preferredWidth
                preferredHeight: powerPanel.preferredHeight
                WlrLayershell.namespace: "myarch-energy"
                panel: PowerPanel {
                    id: powerPanel
                    parent: energy.contentItem
                    width: energy.implicitWidth
                    height: energy.implicitHeight
                    dataSource: powerService.info
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                    onRequested: action => {
                        if (action === "screensaver") {
                            energy.closePanel()
                            Qt.callLater(() => powerService.request("screensaver"))
                        } else powerService.request(action)
                    }
                }
            }

            BarPanelSurface {
                id: volume

                preferredWidth: volumePanel.preferredWidth
                screen: barWindow.screen
                workArea: barWindow.workArea
                preferredHeight: volumePanel.preferredHeight
                WlrLayershell.namespace: "myarch-volume"
                panel: VolumePanel {
                    id: volumePanel

                    audio: audioBackend.item
                    fixtureEnabled: !audioBackend.active
                    parent: volume.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: monitor

                preferredWidth: 320
                screen: barWindow.screen
                workArea: barWindow.workArea
                preferredHeight: monitorPanel.preferredHeight
                Behavior on preferredHeight {
                    enabled: monitor.visible && ShellStyle.animationsEnabled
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
                    // The backing window briefly reports a default size when mapped.
                    width: monitor.implicitWidth
                    height: monitor.implicitHeight
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                }
            }

            BarPanelSurface {
                id: agent

                preferredWidth: 320
                screen: barWindow.screen
                workArea: barWindow.workArea
                preferredHeight: agentPanel.preferredHeight
                WlrLayershell.namespace: "myarch-agent"
                panel: AgentPanel {
                    id: agentPanel

                    parent: agent.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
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
                workArea: barWindow.workArea
                preferredWidth: trayPanel.preferredWidth
                preferredHeight: trayPanel.preferredHeight
                WlrLayershell.namespace: "myarch-tray"

                panel: TrayPanel {
                    id: trayPanel

                    items: trayBackend.item?.items ?? null
                    applications: launcherSurface.desktopApps
                    backendLoadFailed: trayBackend.active && trayBackend.status === Loader.Error
                    parent: tray.contentItem
                    width: parent.width
                    height: parent.height
                    fontFamily: bar.barTextFamily
                    iconFamily: bar.iconFamily
                    onMenuRequested: (item, anchorItem) => {
                        if (anchorItem)
                            barWindow.openTrayAppMenu(item, tray.margins.left
                                + anchorItem.mapToItem(tray.contentItem, anchorItem.width / 2, 0).x)
                    }
                }
            }
        }
    }
}
