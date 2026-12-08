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
    readonly property var helper: ["/usr/bin/python3", Quickshell.shellDir + "/desktop_entries.py"]
        .concat(sessionCatalog ? ["--session"] : ["--profile", desktopProfile])
    property var desktopApps: []
    property string catalogError: ""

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

    LauncherPanel {
        id: launcher

        parent: surface.contentItem
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        fontFamily: surface.fontFamily
        desktopApplications: surface.sessionCatalog || surface.desktopProfile ? surface.desktopApps : null
        iconSource: name => {
            if (!name || name.startsWith("file:"))
                return name
            return Quickshell.iconPath(name, true)
        }
        catalogStatus: catalog.running ? qsTr("Loading apps…") : surface.catalogError
        onClosed: surface.visible = false
        onAboutToShow: {
            if (desktopMode && !catalog.running) {
                surface.catalogError = ""
                surface.desktopApps = []
                catalog.running = true
            }
        }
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

        command: surface.helper.concat(["list"])
        stdout: StdioCollector { id: catalogOutput }
        onExited: (code, status) => {
            if (code !== 0 || status !== 0) {
                surface.catalogError = qsTr("Could not load apps")
                return
            }
            try {
                surface.desktopApps = JSON.parse(catalogOutput.text)
            } catch (error) {
                surface.catalogError = qsTr("Could not load apps")
            }
        }
    }

    Process {
        id: launch

        onExited: (code, status) => launcher.finishActivation(code === 0 && status === 0)
    }

    function toggle(): void {
        if (surface.visible) {
            launcher.close()
            surface.visible = false
        } else {
            surface.visible = true
            Qt.callLater(() => {
                if (surface.visible)
                    launcher.open()
            })
        }
    }
}
