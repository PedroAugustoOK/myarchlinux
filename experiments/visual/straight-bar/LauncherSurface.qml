pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: surface

    required property string fontFamily
    readonly property string desktopProfile: Quickshell.env("MYARCH_LAUNCHER_TEST_PROFILE") ?? ""
    property bool sessionCatalog: false
    property bool externalDismiss: false
    property rect workArea: Qt.rect(8, 8, Math.max(0, width - 16), Math.max(0, height - 16))
    readonly property var helper: ["/usr/bin/python3", Quickshell.shellDir + "/desktop_entries.py"]
        .concat(sessionCatalog ? ["--session"] : ["--profile", desktopProfile])
    property var desktopApps: []
    property string catalogError: ""
    property bool catalogReady: false
    readonly property bool dimBackground: true

    visible: false
    color: "transparent"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "myarch-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    // The integrated launcher shares the bar's outside-click layer.
    mask: externalDismiss ? launcherBounds : null

    Region {
        id: launcherBounds
        x: launcher.x
        y: launcher.y
        width: launcher.width
        height: launcher.height
    }

    MouseArea {
        anchors.fill: parent
        onPressed: launcher.close()
    }

    LauncherPanel {
        id: launcher

        parent: surface.contentItem
        workArea: surface.workArea
        fontFamily: surface.fontFamily
        desktopApplications: surface.sessionCatalog || surface.desktopProfile ? surface.desktopApps : null
        iconSource: name => {
            if (!name || name.startsWith("file:"))
                return name
            return Quickshell.iconPath(name, true)
        }
        catalogLoading: desktopMode && !surface.catalogReady && !surface.catalogError
        catalogError: surface.catalogError
        onCatalogRetryRequested: surface.retryCatalogNow()
        onClosed: surface.visible = false
        onActivationRequested: app => {
            if (!desktopMode)
                return
            if (launch.running) {
                finishActivation(false)
                return
            }
            launch.command = surface.helper.concat(["launch", app])
            launch.running = true
        }
    }

    Process {
        id: catalog
        command: surface.helper.concat(["watch"])
        running: surface.sessionCatalog || !!surface.desktopProfile
        stdout: SplitParser {
            onRead: line => {
                try {
                    const apps = JSON.parse(line)
                    if (!Array.isArray(apps)) throw new Error("Invalid catalog")
                    surface.desktopApps = apps
                    surface.catalogReady = true
                    surface.catalogError = ""
                } catch (error) {
                    surface.catalogError = qsTr("Falha ao carregar aplicativos")
                }
            }
        }
        onExited: {
            surface.catalogError = qsTr("Falha ao carregar aplicativos")
            retryCatalog.restart()
        }
    }
    Timer {
        id: retryCatalog
        interval: 2000
        onTriggered: if (surface.sessionCatalog || surface.desktopProfile) catalog.running = true
    }

    Process {
        id: launch

        onExited: (code, status) => launcher.finishActivation(code === 0 && status === 0)
    }

    function retryCatalogNow(): void {
        retryCatalog.stop()
        if (catalog.running) {
            catalog.running = false
        } else {
            catalogError = ""
            catalog.running = true
        }
    }

    function toggle(): void {
        if (surface.visible) {
            closePanel()
        } else {
            surface.visible = true
            Qt.callLater(() => {
                if (surface.visible)
                    launcher.open()
            })
        }
    }

    function closePanel(): void {
        launcher.close()
        surface.visible = false
    }
}
