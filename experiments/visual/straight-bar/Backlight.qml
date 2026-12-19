pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: backend

    property bool running: false
    property bool workerReady: false
    property string requestLine: ""
    property int pendingStep: 0
    property int pendingAbsolute: -1
    property bool queued: false
    property bool pendingNotify: false
    property bool runningNotify: false
    property int percent: -1
    property string lastError: ""
    signal levelRead(int percent)
    signal failed(string reason)

    Process {
        id: worker
        command: ["/usr/bin/python3", Quickshell.shellDir + "/backlight.py", "--serve"]
        stdinEnabled: true
        Component.onCompleted: running = true
        onStarted: {
            backend.workerReady = true
            if (backend.running)
                write(backend.requestLine)
        }
        stdout: SplitParser { onRead: line => backend.finish(line) }
        onExited: {
            backend.workerReady = false
            backend.finish("")
        }
    }

    Timer {
        id: replyTimeout
        interval: 5000
        onTriggered: {
            if (worker.running)
                worker.signal(9)
            else
                backend.finish("")
        }
    }

    function finish(line: string): void {
        if (!running)
            return
        replyTimeout.stop()
        try {
            const response = JSON.parse(line)
            if (response.error) {
                backend.lastError = response.error
                if (backend.runningNotify)
                    backend.failed(response.error)
            } else {
                if (!Number.isInteger(response.percent) || response.percent < 0 || response.percent > 100)
                    throw new Error("Invalid backlight reading")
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
        running = false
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
            requestLine = "absolute " + pendingAbsolute + "\n"
            pendingAbsolute = -1
            queued = pendingStep !== 0 || pendingNotify
        } else {
            runningNotify = pendingNotify
            pendingNotify = false
            requestLine = "step " + pendingStep + "\n"
            pendingStep = 0
            queued = false
        }
        running = true
        replyTimeout.restart()
        if (workerReady)
            worker.write(requestLine)
        else
            worker.running = true
    }
}
