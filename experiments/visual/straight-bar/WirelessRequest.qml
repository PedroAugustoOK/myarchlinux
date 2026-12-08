pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Process {
    id: request

    property var payload: null
    property bool cancelOnStart: false
    readonly property bool busy: payload !== null || running
    signal received(var message)
    signal finished(bool success)

    command: ["/usr/bin/python3", Quickshell.shellDir + "/wireless_request.py"]
    stdinEnabled: true
    stdout: SplitParser {
        onRead: line => {
            try {
                request.received(JSON.parse(line))
            } catch (error) {
                request.received({ error: "invalid-response" })
            }
        }
    }
    onStarted: {
        reply(payload)
        payload = null
        if (cancelOnStart)
            cancel()
    }
    onExited: (code, status) => {
        payload = null
        cancelOnStart = false
        finished(code === 0 && status === 0)
    }

    function send(message: var): bool {
        if (busy)
            return false
        payload = message
        running = true
        return true
    }

    function reply(message: var): void {
        write(JSON.stringify(message) + "\n")
    }

    function cancel(): void {
        if (payload !== null)
            cancelOnStart = true
        else if (running)
            reply({ cancel: true })
    }
}
