import QtQuick
import QtTest

TestCase {
    id: test
    name: "TrayMenuGate"
    when: windowShown

    SignalSpy { id: readySpy; signalName: "ready" }

    function fixture() {
        const component = Qt.createComponent(Qt.resolvedUrl("../TrayMenuGate.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const gate = createTemporaryObject(component, test, { settleInterval: 40, maximumWait: 180 })
        verify(gate)
        readySpy.target = gate
        readySpy.clear()
        return gate
    }

    function test_waits_for_entries_to_settle() {
        const gate = fixture()
        gate.begin(false)
        wait(20)
        compare(readySpy.count, 0)
        gate.update(true)
        wait(20)
        gate.update(true)
        wait(20)
        compare(readySpy.count, 0)
        tryCompare(readySpy, "count", 1, 120)
        compare(gate.pending, false)
        wait(40)
        compare(readySpy.count, 1)
    }

    function test_empty_and_continuously_changing_menus_are_bounded() {
        const gate = fixture()
        gate.maximumWait = 100
        gate.begin(false)
        tryCompare(readySpy, "count", 1, 200)
        gate.begin(true)
        for (let i = 0; i < 5 && gate.pending; ++i) {
            wait(25)
            gate.update(true)
        }
        compare(readySpy.count, 2)
        compare(gate.pending, false)
    }

    function test_cancel_prevents_late_open_and_can_restart() {
        const gate = fixture()
        gate.begin(true)
        gate.cancel()
        wait(200)
        compare(readySpy.count, 0)
        gate.begin(true)
        tryCompare(readySpy, "count", 1, 120)
        compare(gate.pending, false)
    }
}
