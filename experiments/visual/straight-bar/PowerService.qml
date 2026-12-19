pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "appearance"

Scope {
    id: service
    required property bool live
    property var info: ({})
    property bool showing: false
    readonly property bool monitoring: sleepGuard.running && adapter.running
    readonly property bool automatic: live && !info.awake && !info.inhibited
    readonly property var actions: live ? ["screensaver", "lock"]
        .concat(info.suspend ? ["suspend"] : [], info.hibernate ? ["hibernate"] : []) : []

    function request(action: string): void {
        if (!live) return
        if (action === "screensaver") {
            showing = true
        } else if (actions.includes(action)) {
            showing = false
            if (!operation.running) {
                operation.command = ["/usr/bin/python3", Quickshell.shellDir + "/power.py", action]
                operation.running = true
            }
        } else if (adapter.running) {
            adapter.write(action + "\n")
        }
    }
    Process { id: operation }
    Process {
        id: sleepGuard
        readonly property string secure: "swaylock -f -e -k -c 191721 --ring-color cbb8f4"
        command: ["swayidle", "-C", "/dev/null", "-w", "before-sleep", secure, "lock", secure]
        running: service.live
        onExited: guardRetry.restart()
    }
    Timer { id: guardRetry; interval: 5000; onTriggered: if (service.live) sleepGuard.running = true }
    Process {
        id: adapter
        command: ["/usr/bin/python3", Quickshell.shellDir + "/power.py"]
        stdinEnabled: true
        running: service.live
        stdout: SplitParser {
            onRead: line => {
                try { service.info = JSON.parse(line) }
                catch (error) { service.info = ({ error: "Leitura indisponível" }) }
            }
        }
        onExited: {
            service.info = ({ error: "Serviço de energia indisponível", lock: 300 })
            retry.restart()
        }
    }
    Timer { id: retry; interval: 5000; onTriggered: if (service.live) adapter.running = true }
    IdleMonitor {
        enabled: service.automatic && timeout > 0
        timeout: service.info.saver ?? 0
        respectInhibitors: true
        onIsIdleChanged: service.showing = isIdle
    }
    IdleMonitor {
        enabled: service.automatic && timeout > 0
        timeout: service.info.lock ?? 300
        respectInhibitors: true
        onIsIdleChanged: if (isIdle) service.request("lock")
    }
    IpcHandler {
        target: "power"
        function status(): string {
            return JSON.stringify({monitoring: service.monitoring, source: service.info.source,
                percent: service.info.percent, profile: service.info.profile, limit: service.info.limit,
                end: service.info.end, chargeMinimum: service.info.chargeMinimum, once: service.info.once,
                awake: service.info.awake, saver: service.info.saver, lock: service.info.lock,
                inhibited: service.info.inhibited, actions: service.actions, error: service.info.error})
        }
        function run(action: string): void { service.request(action) }
    }
    Variants {
        model: service.showing ? Quickshell.screens : []
        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "myarch-saver"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            color: "#09090d"
            Text {
                id: clockText
                anchors.centerIn: parent
                color: DesktopTheme.colors.accent
                font.pixelSize: 56
                font.family: "IBM Plex Mono"
                text: Qt.formatTime(clock.date, "hh:mm")
                SystemClock { id: clock; precision: SystemClock.Minutes }
                SequentialAnimation on opacity {
                    running: ShellStyle.animationsEnabled
                    onRunningChanged: if (!running) clockText.opacity = 1
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.35; duration: 4000 }
                    NumberAnimation { to: 1; duration: 4000 }
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                focus: true
                cursorShape: Qt.BlankCursor
                property bool armed: false
                Timer { running: true; interval: 300; onTriggered: parent.armed = true }
                onPositionChanged: if (armed) service.showing = false
                onPressed: service.showing = false
                onWheel: service.showing = false
                Keys.onPressed: event => { event.accepted = true; service.showing = false }
            }
        }
    }
}
