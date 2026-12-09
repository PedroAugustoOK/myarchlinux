pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Process {
    id: backend

    property int pendingStep: 0
    property int pendingAbsolute: -1
    property bool queued: false
    property bool pendingNotify: false
    property bool runningNotify: false
    property int percent: -1
    property string lastError: ""
    signal levelRead(int percent)
    signal failed(string reason)

    stdout: StdioCollector { id: result }
    onExited: (code, status) => {
        try {
            if (code !== 0 || status !== 0)
                throw new Error("Backlight helper failed")
            const response = JSON.parse(result.text)
            if (response.error) {
                backend.lastError = response.error
                if (backend.runningNotify)
                    backend.failed(response.error)
            } else {
                backend.lastError = ""
                backend.percent = response.percent
                if (backend.runningNotify)
                    backend.levelRead(response.percent)
            }
        } catch (error) {
            backend.lastError = "unavailable"
            if (backend.runningNotify)
                backend.failed("unavailable")
        }
        if (queued)
            Qt.callLater(applyQueued)
    }

    function request(step: int): bool { return enqueue(step, true) }

    function enqueue(step: int, notify: bool): bool {
        if (step < -100 || step > 100)
            return false
        pendingStep = Math.max(-100, Math.min(100, pendingStep + step))
        pendingNotify = pendingNotify || notify
        queued = true
        applyQueued()
        return true
    }

    function refresh(): bool { return enqueue(0, false) }

    function setAbsolute(value: real): bool {
        if (!Number.isFinite(value) || value < 0 || value > 100)
            return false
        pendingAbsolute = Math.round(value)
        pendingStep = 0
        queued = true
        applyQueued()
        return true
    }

    function applyQueued(): void {
        if (running || !queued)
            return
        lastError = ""
        if (pendingAbsolute >= 0) {
            runningNotify = false
            command = ["/usr/bin/python3", Quickshell.shellDir + "/backlight.py", "--absolute", String(pendingAbsolute)]
            pendingAbsolute = -1
            queued = pendingStep !== 0 || pendingNotify
        } else {
            runningNotify = pendingNotify
            pendingNotify = false
            command = ["/usr/bin/python3", Quickshell.shellDir + "/backlight.py", String(pendingStep)]
            pendingStep = 0
            queued = false
        }
        running = true
    }
}
