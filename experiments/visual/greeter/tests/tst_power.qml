import QtQuick
import QtQuick.Window
import QtTest
import ".."

TestCase {
    name: "GreeterPower"
    when: windowShown
    Window {
        id: window
        width: 900
        height: 600
        visible: true
        LoginView {
            id: login
            anchors.fill: parent
            userName: "test"
        }
    }
    SignalSpy { id: power; target: login; signalName: "powerRequested" }

    function test_power_confirmation() {
        window.requestActivate()
        tryCompare(window, "active", true)
        tryCompare(login, "materialIconsReady", true)
        const toggle = findChild(login, "powerToggle")
        compare(toggle.iconGlyph, "\uf8c7")
        wait(600)
        toggle.forceActiveFocus()
        tryCompare(toggle, "activeFocus", true)
        keyClick(Qt.Key_Space)
        compare(login.confirmingPowerOff, true)
        const reboot = findChild(login, "restartButton")
        const shutdown = findChild(login, "shutdownButton")
        compare(reboot.iconGlyph, "\uf053")
        compare(shutdown.iconGlyph, "\uf8c7")
        tryCompare(reboot, "visible", true)
        tryCompare(reboot, "enabled", true)
        wait(250)
        mouseClick(reboot)
        compare(login.pendingPower, "reboot")
        compare(power.count, 0)
        mouseClick(shutdown)
        compare(login.pendingPower, "poweroff")
        compare(power.count, 0)
        mouseClick(shutdown)
        compare(power.count, 1)
        compare(power.signalArguments[0][0], "poweroff")
        login.confirmingPowerOff = true
        tryCompare(reboot, "enabled", true)
        wait(250)
        mouseClick(reboot)
        mouseClick(reboot)
        compare(power.count, 2)
        compare(power.signalArguments[1][0], "reboot")
        window.width = 320
        window.height = 220
        login.confirmingPowerOff = true
        tryCompare(reboot, "enabled", true)
        wait(250)
        verify(reboot.mapToItem(window.contentItem, 0, 0).x >= 0)
        verify(shutdown.mapToItem(window.contentItem, 0, 0).x >= 0)
        verify(shutdown.mapToItem(window.contentItem, shutdown.width, shutdown.height).x <= window.width)
        login.pendingPower = "reboot"
        login.dismissPowerOff()
        compare(login.pendingPower, "")
        compare(login.confirmingPowerOff, false)
    }
}
