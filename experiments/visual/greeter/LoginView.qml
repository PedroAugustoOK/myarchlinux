pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

FocusScope {
    id: view

    property string userName: ""
    property date now: new Date()
    property string prompt: qsTr("Usuário")
    property string statusText: ""
    property bool acceptingInput: true
    property bool secret: false
    property bool powerBusy: false
    property string pendingPower: ""
    property var themeColors: ({})
    signal submitted(string response)
    signal userChangeRequested()
    signal powerRequested(string action)
    signal loginTransitionFinished()

    readonly property color accent: themeColors.accent ?? "#dc7959"
    readonly property color backgroundColor: themeColors.frame ?? "#161518"
    readonly property color foregroundColor: themeColors.foreground ?? "#ddd8ce"
    readonly property color mutedColor: themeColors.muted ?? "#aaa8b0"
    readonly property color raisedColor: themeColors.raised ?? "#38373d"
    readonly property color errorColor: themeColors.error ?? "#edaa94"
    // The greeter runs as a separate user. Use the system's MyArch interface
    // family explicitly, since that account does not inherit desktop settings.
    readonly property string systemFont: "IBM Plex Sans"
    readonly property bool transitioning: reveal.visible
    readonly property real clockSize: Math.max(22, Math.min(width * 0.16, height * 0.28))

    function clearInput(): void {
        input.clear()
    }

    function focusInput(): void {
        if (input.enabled)
            input.forceActiveFocus()
    }

    function cancelPower(): void {
        pendingPower = ""
        focusInput()
    }

    function beginLoginTransition(): void {
        if (transitioning)
            return
        pendingPower = ""
        clearInput()
        reveal.center = dot.mapToItem(view, dot.width / 2, dot.height / 2)
        reveal.progress = 0
        reveal.visible = true
        expansion.start()
    }

    function resetLoginTransition(): void {
        expansion.stop()
        reveal.visible = false
        reveal.progress = 0
        focusInput()
    }

    Keys.onEscapePressed: {
        if (transitioning || powerBusy)
            return
        if (pendingPower)
            cancelPower()
        else
            userChangeRequested()
    }

    Rectangle {
        anchors.fill: parent
        color: view.backgroundColor
    }

    Row {
        id: clock

        objectName: "loginClock"
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(view.height * 0.395 - height / 2)
        spacing: Math.round(view.clockSize * 0.12)
        Accessible.role: Accessible.StaticText
        Accessible.name: Qt.formatTime(view.now, "HH:mm")

        ClockDigits {
            id: hours
            objectName: "loginHours"
            text: Qt.formatTime(view.now, "HH")
        }

        Rectangle {
            id: dot

            objectName: "loginDot"
            y: hours.baselineOffset - height
            width: Math.max(5, Math.round(view.clockSize * 0.12))
            height: width
            radius: width / 2
            color: view.accent
        }

        ClockDigits {
            objectName: "loginMinutes"
            text: Qt.formatTime(view.now, "mm")
        }
    }

    component ClockDigits: Text {
        id: digits
        width: metrics.advanceWidth + Math.round(view.clockSize * 0.035)
        TextMetrics { id: metrics; font: digits.font; text: "00" }
        horizontalAlignment: Text.AlignHCenter
        color: view.foregroundColor
        font.family: view.systemFont
        font.pixelSize: view.clockSize
        font.italic: true
        Accessible.ignored: true
    }

    TextField {
        id: input

        objectName: "loginResponse"
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(view.width - 36, Math.max(150, view.width * 0.326))
        height: Math.max(28, Math.min(48, view.height * 0.12))
        y: Math.round(view.height * 0.656 - height)
        leftPadding: 7
        rightPadding: 7
        bottomPadding: 5
        horizontalAlignment: Text.AlignHCenter
        focus: true
        enabled: view.acceptingInput && !view.pendingPower && !view.transitioning && !view.powerBusy
        echoMode: view.secret ? TextInput.Password : TextInput.Normal
        passwordMaskDelay: 0
        inputMethodHints: view.secret
            ? Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText : Qt.ImhNone
        Accessible.name: view.prompt
        readonly property bool ordinaryPassword: view.secret && /^(password|senha)\s*:?$/i.test(view.prompt)
        placeholderText: enabled && !ordinaryPassword ? view.prompt : ""
        placeholderTextColor: view.mutedColor
        color: view.foregroundColor
        selectionColor: view.raisedColor
        selectedTextColor: view.foregroundColor
        font.family: view.systemFont
        font.pixelSize: Math.max(14, Math.min(22, view.height * 0.026))

        background: Item {
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 2
                color: input.activeFocus && input.text.length ? view.accent : view.raisedColor
            }
        }

        onAccepted: {
            const response = text
            clear()
            view.submitted(response)
        }
    }

    Text {
        id: feedback

        anchors.top: input.bottom
        anchors.topMargin: 4
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(view.width - 32, Math.max(input.width, 310))
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: view.statusText
        color: view.errorColor
        font.family: view.systemFont
        font.pixelSize: Math.max(12, Math.min(17, view.height * 0.023))
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Math.max(8, Math.min(26, view.height * 0.035))
        spacing: 4

        FooterButton {
            objectName: "cancelPowerButton"
            visible: view.pendingPower !== ""
            text: qsTr("Cancelar")
            onClicked: view.cancelPower()
            onVisibleChanged: {
                if (visible)
                    forceActiveFocus()
            }
        }

        FooterButton {
            objectName: "restartButton"
            visible: !view.pendingPower || view.pendingPower === "reboot"
            text: view.pendingPower ? qsTr("Confirmar reinício") : qsTr("Reiniciar")
            onClicked: view.selectPower("reboot")
        }

        FooterButton {
            objectName: "shutdownButton"
            visible: !view.pendingPower || view.pendingPower === "poweroff"
            text: view.pendingPower ? qsTr("Confirmar desligamento") : qsTr("Desligar")
            onClicked: view.selectPower("poweroff")
        }
    }

    FooterButton {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Math.max(8, Math.min(26, view.height * 0.035))
        visible: view.userName !== "" && !view.pendingPower
        text: qsTr("Trocar usuário")
        onClicked: view.userChangeRequested()
    }

    function selectPower(action: string): void {
        if (pendingPower === action) {
            pendingPower = ""
            powerRequested(action)
        } else {
            pendingPower = action
        }
    }

    component FooterButton: AbstractButton {
        id: button
        enabled: !view.transitioning && !view.powerBusy
        focusPolicy: Qt.StrongFocus
        horizontalPadding: 9
        verticalPadding: 6
        implicitWidth: implicitContentWidth + leftPadding + rightPadding
        implicitHeight: Math.max(32, implicitContentHeight + topPadding + bottomPadding)

        contentItem: Text {
            text: button.text
            color: button.activeFocus || button.hovered ? view.foregroundColor : view.mutedColor
            font.family: view.systemFont
            font.pixelSize: Math.max(12, Math.min(16, view.height * 0.022))
            verticalAlignment: Text.AlignVCenter
        }

        background: Rectangle {
            radius: 4
            color: button.hovered || button.activeFocus ? view.raisedColor : "transparent"
            border.width: button.activeFocus ? 1 : 0
            border.color: view.accent
        }
    }

    Rectangle {
        id: reveal

        objectName: "loginReveal"
        property point center
        property real progress: 0
        readonly property real fullDiameter: 2 * Math.hypot(
            Math.max(center.x, view.width - center.x),
            Math.max(center.y, view.height - center.y)) + 2
        visible: false
        width: dot.width + progress * (fullDiameter - dot.width)
        height: width
        x: center.x - width / 2
        y: center.y - height / 2
        radius: width / 2
        color: view.accent

        NumberAnimation {
            id: expansion
            target: reveal
            property: "progress"
            from: 0
            to: 1
            duration: 550
            easing.type: Easing.InOutCubic
            onFinished: view.loginTransitionFinished()
        }
    }
}
