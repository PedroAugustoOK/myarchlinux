pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Process {
    id: backend

    property int pendingStep: 0
    property bool queued: false
    signal levelRead(int percent)
    signal failed(string reason)

    stdout: StdioCollector { id: result }
    onExited: (code, status) => {
        try {
            if (code !== 0 || status !== 0)
                throw new Error("Backlight helper failed")
            const response = JSON.parse(result.text)
            if (response.error)
                backend.failed(response.error)
            else
                backend.levelRead(response.percent)
        } catch (error) {
            backend.failed("unavailable")
        }
        if (queued)
            Qt.callLater(applyQueued)
    }

    function request(step: int): bool {
        if (step < -100 || step > 100)
            return false
        pendingStep = Math.max(-100, Math.min(100, pendingStep + step))
        queued = true
        applyQueued()
        return true
    }

    function applyQueued(): void {
        if (running || !queued)
            return
        command = ["/usr/bin/python3", Quickshell.shellDir + "/backlight.py", String(pendingStep)]
        pendingStep = 0
        queued = false
        running = true
    }
}
