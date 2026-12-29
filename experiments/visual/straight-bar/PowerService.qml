pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: service
    required property bool live
    property var info: ({})
    property bool showing: false
    property string lockError: ""
    readonly property bool displaysIdle: offMonitor.idle
    readonly property bool covering: showing || displaysIdle || lockMonitor.idle
    readonly property string helper: Quickshell.shellDir + "/power.py"

    function dismiss(): void {
        if (!operation.running) {
            showing = false
            lockError = ""
        }
    }
    readonly property bool monitoring: sleepGuard.running && adapter.running
    readonly property bool automatic: live && !info.awake && !info.inhibited
    readonly property var actions: live ? ["screensaver", "lock"]
        .concat(info.suspend ? ["suspend"] : [], info.hibernate ? ["hibernate"] : []) : []

    function request(action: string): void {
        if (!live) return
        if (action === "screensaver") {
            if (!operation.running) showing = true
        } else if (actions.includes(action)) {
            if (!operation.running) {
                lockError = ""
                operation.command = ["/usr/bin/python3", helper, action]
                operation.running = true
            }
        } else if (adapter.running) {
            adapter.write(action + "\n")
        }
    }
    Process {
        id: operation
        onExited: (code, status) => {
            if (adapter.running) adapter.write("refresh\n")
            // swaylock -f returns after acquiring the lock. Until then keep the cover.
            if (code === 0 && status === 0)
                service.showing = false
            else if (service.showing)
                service.lockError = qsTr("Falha ao bloquear a sessão")
        }
    }
    Process {
        id: sleepGuard
        // swayidle interprets actions through a shell.
        readonly property string secure: "exec /usr/bin/python3 '" + service.helper.replace(/'/g, "'\\''") + "' lock"
        command: ["swayidle", "-C", "/dev/null", "-w", "before-sleep", secure, "lock", secure]
        running: service.live
        onExited: guardRetry.restart()
    }
    Timer { id: guardRetry; interval: 5000; onTriggered: if (service.live) sleepGuard.running = true }
    Process {
        id: adapter
        command: ["/usr/bin/python3", service.helper]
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
    // Key each Wayland monitor by its deadline. A live timeout change must
    // replace its notification without resetting the other deadlines.
    component Deadline: Variants {
        required property int seconds
        readonly property bool idle: instances.length > 0 && instances[0].isIdle
        model: service.automatic && seconds > 0 ? [seconds] : []
        IdleMonitor {
            required property int modelData
            timeout: modelData
            respectInhibitors: true
        }
    }
    Deadline {
        seconds: service.info.saver ?? 0
        onIdleChanged: {
            if (idle) service.showing = true
            else service.dismiss()
        }
    }
    Deadline {
        id: lockMonitor
        seconds: service.info.lock ?? 300
        onIdleChanged: if (idle) service.request("lock")
    }
    Deadline {
        id: offMonitor
        seconds: service.info.off ?? 0
    }
    // Register a fresh Wayland deadline only after Hyprland confirms the lock.
    Deadline {
        id: hibernateMonitor
        seconds: service.info.hibernate && service.info.locked ? service.info.lockedHibernate : 0
        onIdleChanged: {
            if (!idle || !service.automatic || !service.info.locked || operation.running) return
            operation.command = ["/usr/bin/python3", service.helper, "hibernate-idle"]
            operation.running = true
        }
    }
    // Serialize opposite requests if the user wakes the display during dispatch.
    onDisplaysIdleChanged: display.apply()
    Process {
        id: display
        property bool turningOff: false
        function apply(): void {
            if (running || !service.live) return
            turningOff = service.displaysIdle
            command = ["/usr/bin/python3", service.helper, turningOff ? "display-off" : "display-on"]
            running = true
        }
        onExited: (code, status) => {
            if (code !== 0 || status !== 0)
                console.warn("Display power request failed")
            if (turningOff !== service.displaysIdle)
                apply()
        }
    }
    IpcHandler {
        target: "power"
        function status(): string {
            return JSON.stringify({monitoring: service.monitoring, source: service.info.source,
                percent: service.info.percent, profile: service.info.profile, limit: service.info.limit,
                end: service.info.end, chargeMinimum: service.info.chargeMinimum, once: service.info.once,
                awake: service.info.awake, saver: service.info.saver, lock: service.info.lock,
                off: service.info.off, motion: service.info.motion, battery: service.info.battery,
                lockedHibernate: service.info.lockedHibernate, hibernateReason: service.info.hibernateReason,
                hibernateArmed: hibernateMonitor.instances.length > 0,
                showing: service.showing, displaysIdle: service.displaysIdle,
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
            // One keyboard owner prevents competing grabs during output changes.
            WlrLayershell.keyboardFocus: modelData === Quickshell.screens[0] ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            color: "black"
            ScreenSaver {
                anchors.fill: parent
                info: service.info
                warning: service.lockError
                now: clock.date
                onDismissed: service.dismiss()
                SystemClock { id: clock; precision: SystemClock.Minutes }
            }
        }
    }
}
