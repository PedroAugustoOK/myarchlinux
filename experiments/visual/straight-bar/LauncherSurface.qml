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
    property bool catalogReady: false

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

    Variants {
        model: Quickshell.screens.filter(output => output !== surface.screen)
        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            visible: surface.visible
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "myarch-launcher-dismiss"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            color: "#55000000"
            MouseArea { anchors.fill: parent; onPressed: launcher.close() }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#55000000"
        MouseArea {
            anchors.fill: parent
            onPressed: launcher.close()
        }
    }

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
        catalogStatus: surface.catalogError || (!surface.catalogReady ? qsTr("Loading apps…") : "")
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
                    surface.catalogError = qsTr("Could not load apps")
                }
            }
        }
        onExited: {
            surface.catalogError = qsTr("Could not load apps")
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
