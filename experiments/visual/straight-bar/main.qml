pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import "fixtures/PackageSamples.js" as PackageSamples
import "appearance"

Window {
    id: preview

    readonly property int windowGap: 8
    readonly property var panels: ({
        archMenu, themes, wallpapers, packages, aur, flatpak, calendar, clipboard, energy, session, emoji, resources, shortcuts,
        wifi, bluetooth, volume, monitor, notifications, ai: agent, systemTray: tray
    })
    readonly property bool levelShortcutsEnabled: !launcher.visible && bar.activePanel === ""
    property int sampleBrightness: 58
    property url sampleWallpaper: ""
    property bool useMonoText: !Qt.application.arguments.includes("--sans")
    readonly property string monoFamily: ShellStyle.monoFamily
    readonly property bool monoAvailable: ShellStyle.monoAvailable

    width: 1100
    height: 620
    minimumWidth: 320
    minimumHeight: 220
    visible: true
    color: DesktopTheme.colors.desktop
    title: "MyArchLinux — Straight Top Bar Preview" + (useMonoText
        ? (monoAvailable ? " · " + monoFamily : qsTr(" · IBM Plex Mono indisponível")) : "")

    function adjustVolume(step: int) {
        volume.fixtureOutputLevel = Math.max(0, Math.min(100, volume.fixtureOutputLevel + step))
        volume.fixtureMuted = false
        levelOsd.showVolume(volume.fixtureOutputLevel, volume.fixtureMuted)
    }

    function adjustBrightness(step: int) {
        sampleBrightness = Math.max(0, Math.min(100, sampleBrightness + step))
        levelOsd.showBrightness(sampleBrightness)
    }

    function openLauncher() {
        for (const panel of Object.values(panels))
            panel.close()
        launcher.open()
    }

    function togglePanel(name: string) {
        if (launcher.visible && ["archMenu", "packages", "aur", "flatpak", "calendar", "clipboard",
                "energy", "session", "emoji", "resources", "shortcuts", "notifications", "ai", "themes", "wallpapers"].includes(name))
            launcher.close()
        const target = panels[name]
        for (const panel of Object.values(panels)) {
            if (panel !== target)
                panel.close()
        }
        if (target.visible)
            target.close()
        else
            target.open()
    }

    Image {
        anchors.fill: parent
        asynchronous: true
        source: preview.sampleWallpaper
        fillMode: Image.PreserveAspectCrop
    }

    TopBar {
        id: bar
        objectName: "topBar"
        textFamilyOverride: preview.useMonoText && preview.monoAvailable ? preview.monoFamily : ""
        width: parent.width
        height: implicitHeight
        activePanel: Object.keys(preview.panels).find(name => preview.panels[name].visible) ?? ""
        notificationsMuted: notifications.doNotDisturb
        audioMuted: volume.fixtureMuted
        audioState: "available"
        audioLevel: volume.fixtureOutputLevel
        wifiState: !wifi.radioEnabled ? "off" : wifi.connectedNetwork ? "connected" : "disconnected"
        wifiNeedsLogin: wifi.portalRequired
        wifiNetworkName: wifi.connectedNetwork
        wifiStrength: wifi.currentEntry?.signal ?? -1
        bluetoothState: "connected"
        notificationCount: notifications.recentEntries.length
        trayCount: tray.itemCount
        onWorkspaceRequested: workspace => bar.activeWorkspace = workspace
        archMenuEnabled: true
        onPanelRequested: name => preview.togglePanel(name)
    }

    StatusTooltip {
        id: statusTooltip
        objectName: "statusTooltip"
        z: 100
        fontFamily: bar.textFamily
        message: bar.hoveredStatusText
        maximumWidth: Math.max(1, Math.min(280, preview.width - 16))
        width: implicitWidth
        height: implicitHeight
        x: Math.max(8, Math.min(preview.width - width - 8, Math.round(bar.hoveredStatusX - width / 2)))
        y: bar.height + 8
        visible: bar.statusTooltipReady && message !== "" && bar.activePanel === ""
    }

    Shortcut {
        sequence: "T"
        context: Qt.ApplicationShortcut
        enabled: !launcher.visible && (bar.activePanel === "" || bar.activePanel === "calendar")
        onActivated: bar.twelveHourClock = !bar.twelveHourClock
    }

    Shortcut {
        sequence: "Alt+Up"
        enabled: preview.levelShortcutsEnabled
        onActivated: preview.adjustVolume(5)
    }

    Shortcut {
        sequence: "Alt+Down"
        enabled: preview.levelShortcutsEnabled
        onActivated: preview.adjustVolume(-5)
    }

    Shortcut {
        sequence: "Alt+Shift+Up"
        enabled: preview.levelShortcutsEnabled
        onActivated: preview.adjustBrightness(5)
    }

    Shortcut {
        sequence: "Alt+Shift+Down"
        enabled: preview.levelShortcutsEnabled
        onActivated: preview.adjustBrightness(-5)
    }

    Shortcut {
        sequence: "Alt+M"
        enabled: preview.levelShortcutsEnabled
        onActivated: {
            volume.fixtureMuted = !volume.fixtureMuted
            levelOsd.showVolume(volume.fixtureOutputLevel, volume.fixtureMuted)
        }
    }

    LevelOsd {
        id: levelOsd
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height <= 240 ? 12 : 32
        width: Math.min(implicitWidth, parent.width - 24)
        height: implicitHeight
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        z: 1
    }

    Shortcut {
        sequence: "F2"
        context: Qt.ApplicationShortcut
        enabled: !launcher.visible
        onActivated: preview.openLauncher()
    }

    LauncherPanel {
        id: launcher

        parent: preview.contentItem
        topClearance: bar.height + preview.windowGap
        fontFamily: bar.textFamily
    }

    Shortcut {
        sequence: "F3"
        context: Qt.ApplicationShortcut
        onActivated: bar.panelRequested("clipboard")
    }

    ClipboardPanel {
        id: clipboard

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    Shortcut {
        sequence: "F4"
        context: Qt.ApplicationShortcut
        onActivated: bar.panelRequested("energy")
    }

    EnergyPanel {
        id: energy

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    Shortcut {
        sequence: "F5"
        context: Qt.ApplicationShortcut
        onActivated: bar.panelRequested("session")
    }

    SessionPanel {
        id: session

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    Shortcut {
        sequence: "F6"
        context: Qt.ApplicationShortcut
        onActivated: bar.panelRequested("emoji")
    }

    EmojiPanel {
        id: emoji

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    Shortcut {
        sequence: "F7"
        context: Qt.ApplicationShortcut
        onActivated: bar.panelRequested("resources")
    }

    ResourcePanel {
        id: resources

        parent: preview.contentItem
        x: Math.round(Math.max(8, Math.min(parent.width - width - 8, bar.resourceCenterX - width / 2)))
        y: Math.min(parent.height - height - 8, bar.height + 8)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    ShortcutPanel {
        id: shortcuts
        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    Shortcut {
        sequence: "F8"
        context: Qt.ApplicationShortcut
        onActivated: preview.togglePanel("packages")
    }

    PackagePanel {
        id: packages

        objectName: "packagePanel"
        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        heading: qsTr("Pacotes oficiais")
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        catalog: PackageSamples.official
    }

    Shortcut {
        sequence: "F9"
        context: Qt.ApplicationShortcut
        onActivated: preview.togglePanel("aur")
    }

    PackagePanel {
        id: aur

        objectName: "aurPanel"
        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        heading: qsTr("AUR")
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        catalog: PackageSamples.aur
        showsRecipe: true
    }

    Shortcut {
        sequence: "F10"
        context: Qt.ApplicationShortcut
        onActivated: preview.togglePanel("flatpak")
    }

    PackagePanel {
        id: flatpak

        objectName: "flatpakPanel"
        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        heading: qsTr("Flatpak")
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        catalog: PackageSamples.flatpak
        flatpakSource: true
    }

    Shortcut {
        sequence: "F11"
        context: Qt.ApplicationShortcut
        onActivated: preview.togglePanel("archMenu")
    }

    ArchMenu {
        id: archMenu

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        availableTargets: Object.keys(preview.panels).concat(["launcher"],
            session.actions.filter(entry => entry.action !== "hibernate").map(entry => entry.action))
        onOpenRequested: target => {
            if (target === "launcher")
                preview.openLauncher()
            else if (session.actions.some(entry => entry.action === target)) {
                session.requestedAction = target
                preview.togglePanel("session")
            } else
                preview.togglePanel(target)
        }
    }

    ThemePicker {
        id: themes

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        onThemeRequested: name => DesktopTheme.current = name
        onModeRequested: mode => DesktopTheme.current = DesktopTheme.family + "-" + mode
    }

    WallpaperPicker {
        id: wallpapers

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        wallpaper: preview.sampleWallpaper
        onWallpaperRequested: source => preview.sampleWallpaper = source
    }

    CalendarPanel {
        id: calendar

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        clockDate: bar.clockDate
        twelveHourClock: bar.twelveHourClock
        showSampleEvents: true
        onClockFormatRequested: twelveHour => bar.twelveHourClock = twelveHour
    }

    WifiPanel {
        id: wifi

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    BluetoothPanel {
        id: bluetooth

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    VolumePanel {
        id: volume

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    MonitorPanel {
        id: monitor

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    NotificationsPanel {
        id: notifications

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    AgentPanel {
        id: agent

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        allowExample: true
    }

    TrayPanel {
        id: tray

        parent: preview.contentItem
        x: parent.width - width - preview.windowGap
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
    }

    Grid {
        id: windowGrid
        objectName: "windowGrid"
        anchors.top: bar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: preview.windowGap
        columns: 2
        spacing: preview.windowGap

        Repeater {
            model: 4

            Rectangle {
                width: (windowGrid.width - windowGrid.spacing) / 2
                height: (windowGrid.height - windowGrid.spacing) / 2
                color: "#0d0e12"

                Text {
                    x: 12
                    y: 12
                    text: "demo ~ $"
                    color: "#afb1bc"
                    font.family: bar.nerdFontAvailable ? bar.terminalFamily : "monospace"
                    font.pixelSize: 12
                }
            }
        }
    }
}
