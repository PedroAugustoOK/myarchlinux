import QtQuick
import QtQuick.Window
import QtTest
import ".."

TestCase {
    name: "GreeterView"
    when: windowShown
    Window {
        id: window
        width: 900
        height: 600
        visible: true
        LoginView {
            id: login
            anchors.fill: parent
            userName: "fixture"
        }
    }
    SignalSpy { id: power; target: login; signalName: "powerRequested" }
    SignalSpy { id: finished; target: login; signalName: "loginTransitionFinished" }

    function init() {
        window.width = 900
        window.height = 600
        login.resetLoginTransition()
        login.cancelPower()
        power.clear()
        finished.clear()
    }

    function test_power_confirmation_and_cancellation() {
        window.requestActivate()
        tryCompare(window, "active", true)
        const reboot = findChild(login, "restartButton")
        const shutdown = findChild(login, "shutdownButton")
        const cancel = findChild(login, "cancelPowerButton")
        reboot.forceActiveFocus()
        tryCompare(reboot, "activeFocus", true)
        keyClick(Qt.Key_Space)
        compare(login.pendingPower, "reboot")
        compare(power.count, 0)
        tryCompare(cancel, "activeFocus", true)
        keyClick(Qt.Key_Escape)
        compare(login.pendingPower, "")
        compare(power.count, 0)
        mouseClick(shutdown)
        compare(power.count, 0)
        mouseClick(shutdown)
        compare(power.count, 1)
        compare(power.signalArguments[0][0], "poweroff")
        mouseClick(reboot)
        mouseClick(reboot)
        compare(power.count, 2)
        compare(power.signalArguments[1][0], "reboot")
        window.width = 320
        window.height = 220
        tryCompare(login, "width", 320)
        mouseClick(shutdown)
        compare(login.pendingPower, "poweroff")
        tryVerify(() => cancel.mapToItem(login, 0, 0).x >= 0
            && shutdown.mapToItem(login, shutdown.width, shutdown.height).x <= login.width)
    }

    function test_secret_prompt_keeps_special_pam_questions_visible() {
        const input = findChild(login, "loginResponse")
        login.secret = true
        login.prompt = "Password:"
        compare(input.placeholderText, "")
        compare(input.echoMode, TextInput.Password)
        login.prompt = "One-time code:"
        compare(input.placeholderText, "One-time code:")
        compare(input.echoMode, TextInput.Password)
        login.secret = false
        login.prompt = "Usuário"
    }

    function test_reveal_starts_at_dot_and_covers_corners() {
        const dot = findChild(login, "loginDot")
        const reveal = findChild(login, "loginReveal")
        const input = findChild(login, "loginResponse")
        const hours = findChild(login, "loginHours")
        const minutes = findChild(login, "loginMinutes")
        tryVerify(() => hours.width >= hours.contentWidth && minutes.width >= minutes.contentWidth
            && hours.x + hours.width < dot.x && dot.x + dot.width < minutes.x)
        const center = dot.mapToItem(login, dot.width / 2, dot.height / 2)
        login.beginLoginTransition()
        compare(reveal.center, center)
        compare(reveal.width, dot.width)
        compare(input.enabled, false)
        tryCompare(finished, "count", 1)
        for (const x of [0, login.width]) {
            for (const y of [0, login.height])
                verify(Math.hypot(x - center.x, y - center.y) <= reveal.width / 2)
        }
        login.resetLoginTransition()
        verify(!reveal.visible)
        verify(input.enabled)
    }
}
