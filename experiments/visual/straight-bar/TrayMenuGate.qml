import QtQuick

// Give asynchronous app menus a brief chance to settle before mapping a layer.
QtObject {
    id: gate
    property bool pending: false
    property int settleInterval: 60
    property int maximumWait: 240
    signal ready()

    property Timer settleTimer: Timer {
        interval: gate.settleInterval
        onTriggered: gate.finish()
    }
    property Timer deadlineTimer: Timer {
        interval: gate.maximumWait
        onTriggered: gate.finish()
    }

    function begin(hasEntries: bool): void {
        cancel()
        pending = true
        deadlineTimer.restart()
        update(hasEntries)
    }
    function update(hasEntries: bool): void {
        if (!pending) return
        if (hasEntries) settleTimer.restart()
        else settleTimer.stop()
    }
    function finish(): void {
        if (!pending) return
        cancel()
        ready()
    }
    function cancel(): void {
        pending = false
        settleTimer.stop()
        deadlineTimer.stop()
    }
}
