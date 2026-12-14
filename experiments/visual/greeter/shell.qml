pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd

ShellRoot {
    id: root

    property string userName: Quickshell.env("MYARCH_GREETER_USER") ?? ""
    property string prompt: ""
    property string feedback: Greetd.available ? "" : qsTr("Serviço de login indisponível.")
    property bool awaitingResponse: false
    property bool secret: false
    property bool retry: false
    property var themeColors: ({})

    function loadTheme(text: string): void {
        try {
            if (!text || text.length > 16384)
                return
            const data = JSON.parse(text)
            if (data.version !== 1 || !data.colors)
                return
            const required = ["frame", "foreground", "accent"]
            const optional = ["muted", "tile", "raised", "error"]
            const valid = value => typeof value === "string" && /^#[0-9a-fA-F]{6}$/.test(value)
            if (!required.every(key => valid(data.colors[key]))
                    || !optional.every(key => data.colors[key] === undefined || valid(data.colors[key])))
                return
            const colors = ({})
            for (const key of required.concat(optional)) {
                if (data.colors[key] !== undefined)
                    colors[key] = data.colors[key]
            }
            themeColors = colors
        } catch (error) {}
    }

    function startAuthentication(): void {
        if (Greetd.available && userName && Greetd.state === GreetdState.Inactive)
            Greetd.createSession(userName)
    }

    function changeUser(): void {
        if (login.transitioning || Greetd.state === GreetdState.Launching || Greetd.state === GreetdState.Launched)
            return
        retry = false
        userName = ""
        awaitingResponse = false
        feedback = Greetd.available ? "" : qsTr("Serviço de login indisponível.")
        if (Greetd.state !== GreetdState.Inactive)
            Greetd.cancelSession()
        login.clearInput()
        login.focusInput()
    }

    function submit(response: string): void {
        if (!userName && Greetd.state === GreetdState.Inactive && response.trim()) {
            userName = response.trim()
            feedback = ""
            startAuthentication()
        } else if (retry && Greetd.state === GreetdState.Inactive) {
            retry = false
            feedback = ""
            startAuthentication()
        } else if (awaitingResponse && Greetd.state === GreetdState.Authenticating) {
            awaitingResponse = false
            feedback = ""
            Greetd.respond(response)
        }
    }

    Component.onCompleted: {
        loadTheme(greeterTheme.text())
        startAuthentication()
    }

    FileView {
        id: greeterTheme
        path: Quickshell.env("MYARCH_GREETER_THEME_PATH") || "/var/lib/myarchlinux/greeter/theme.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onLoaded: root.loadTheme(text())
        onFileChanged: reload()
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) {
                root.feedback = message
                return
            }
            if (!root.userName)
                return
            root.secret = !echoResponse
            root.prompt = message.trim() || (root.secret ? qsTr("Senha") : qsTr("Resposta"))
            root.awaitingResponse = true
            login.focusInput()
        }

        function onAuthFailure(message) {
            root.awaitingResponse = false
            root.feedback = qsTr("Falha na autenticação. Tente novamente.")
            root.retry = root.userName !== ""
        }

        function onError(message) {
            root.awaitingResponse = false
            root.retry = root.userName !== ""
            root.feedback = qsTr("Não foi possível iniciar a sessão.")
            login.resetLoginTransition()
        }

        function onReadyToLaunch() {
            root.awaitingResponse = false
            root.feedback = qsTr("Iniciando sessão…")
            login.beginLoginTransition()
        }
    }

    Process {
        id: powerOff
        property string action: ""
        command: ["/usr/bin/systemctl", "--no-ask-password", action]
        onExited: code => {
            if (code !== 0)
                root.feedback = qsTr("Ação de energia indisponível.")
            login.focusInput()
        }
    }

    FloatingWindow {
        fullscreen: true
        title: "MyArch Login"

        LoginView {
            id: login

            anchors.fill: parent
            themeColors: root.themeColors
            userName: root.userName
            now: clock.date
            prompt: root.retry ? qsTr("Enter para tentar novamente")
                : root.userName ? root.prompt : qsTr("Usuário")
            statusText: root.feedback
            secret: root.awaitingResponse && root.secret
            acceptingInput: Greetd.available && (root.awaitingResponse
                || ((!root.userName || root.retry) && Greetd.state === GreetdState.Inactive))
            onAcceptingInputChanged: {
                if (acceptingInput)
                    focusInput()
            }
            powerBusy: powerOff.running
            onLoginTransitionFinished: {
                if (Greetd.state === GreetdState.ReadyToLaunch) {
                    Greetd.launch(["/usr/bin/start-hyprland", "--", "-c",
                        Quickshell.shellDir + "/../hyprland/hyprland.lua"], ["XDG_SESSION_TYPE=wayland"])
                }
            }
            onSubmitted: response => root.submit(response)
            onUserChangeRequested: root.changeUser()
            onPowerRequested: action => {
                if (!powerOff.running && (action === "poweroff" || action === "reboot")) {
                    powerOff.action = action
                    powerOff.running = true
                }
            }
        }
    }
}
