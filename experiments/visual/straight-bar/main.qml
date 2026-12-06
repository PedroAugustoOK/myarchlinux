pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window

Window {
    id: preview

    readonly property int windowGap: 8
    readonly property var panels: ({
        archMenu, packages, themes, wallpapers, calendar, clipboard, energy, session, emoji, resources,
        wifi, bluetooth, volume, monitor, notifications, ai: agent, systemTray: tray
    })
    readonly property bool levelShortcutsEnabled: !launcher.visible && bar.activePanel === ""
    property int sampleBrightness: 58
    property string sampleThemeKey: "graphite"
    property string sampleWallpaperKey: ""
    property color sampleDesktopColor: "#2c323d"
    property color sampleWindowColor: "#0d0e12"
    property color sampleTextColor: "#afb1bc"
    property url sampleWallpaperSource: ""

    width: 1100
    height: 620
    minimumWidth: 320
    minimumHeight: 220
    visible: true
    color: sampleDesktopColor
    title: "MyArchLinux — Straight Top Bar Preview"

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
        if (launcher.visible && ["archMenu", "packages", "themes", "wallpapers", "calendar", "clipboard",
                "energy", "session", "emoji", "resources", "notifications", "ai"].includes(name))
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
        objectName: "sampleDesktopWallpaper"
        anchors.fill: parent
        source: preview.sampleWallpaperSource
        fillMode: Image.PreserveAspectCrop
        visible: status === Image.Ready
    }

    TopBar {
        id: bar
        objectName: "topBar"
        width: parent.width
        height: implicitHeight
        activePanel: Object.keys(preview.panels).find(name => preview.panels[name].visible) ?? ""
        notificationsMuted: notifications.doNotDisturb
        onWorkspaceRequested: workspace => bar.activeWorkspace = workspace
        archMenuEnabled: true
        onPanelRequested: name => preview.togglePanel(name)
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
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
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

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
    }

    Shortcut {
        sequence: "F9"
        context: Qt.ApplicationShortcut
        onActivated: preview.togglePanel("themes")
    }

    AppearancePanel {
        id: themes

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        wallpaperMode: false
        appliedKey: preview.sampleThemeKey
        onApplied: choice => {
            preview.sampleThemeKey = choice.key
            preview.sampleDesktopColor = choice.desktop
            preview.sampleWindowColor = choice.window
            preview.sampleTextColor = choice.text
        }
    }

    Shortcut {
        sequence: "F10"
        context: Qt.ApplicationShortcut
        onActivated: preview.togglePanel("wallpapers")
    }

    AppearancePanel {
        id: wallpapers

        parent: preview.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: bar.textFamily
        iconFamily: bar.iconFamily
        wallpaperMode: true
        appliedKey: preview.sampleWallpaperKey
        onApplied: choice => {
            preview.sampleWallpaperKey = choice.key
            preview.sampleWallpaperSource = Qt.resolvedUrl("../preview/wallpapers/synthetic-" + choice.wallpaper + ".png")
        }
    }

    Shortcut {
        sequence: "F11"
        context: Qt.ApplicationShortcut
        onActivated: preview.togglePanel("archMenu")
    }

    ArchMenu {
        id: archMenu

        parent: preview.contentItem
        x: bar.horizontalInset
        y: bar.height + preview.windowGap
        fontFamily: bar.textFamily
        onOpenRequested: target => {
            if (target === "launcher")
                preview.openLauncher()
            else
                preview.togglePanel(target)
        }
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
                color: preview.sampleWindowColor
                opacity: preview.sampleWallpaperSource.toString() === "" ? 1 : 0.76

                Text {
                    x: 12
                    y: 12
                    text: "demo ~ $"
                    color: preview.sampleTextColor
                    font.family: bar.nerdFontAvailable ? bar.terminalFamily : "monospace"
                    font.pixelSize: 12
                }
            }
        }
    }
}
