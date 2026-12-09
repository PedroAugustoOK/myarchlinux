pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

FocusScope {
    id: view

    property string userName: ""
    property string hostName: ""
    property date now: new Date()
    property string prompt: qsTr("Usuário")
    property string statusText: ""
    property bool acceptingInput: true
    property bool secret: false
    property bool confirmingPowerOff: false
    signal submitted(string response)
    signal userChangeRequested()
    signal powerRequested(string action)
    property string pendingPower: ""

    readonly property color accent: "#dc7959"
    readonly property real unit: Math.min(width / 1536, height / 920)
    readonly property string time: Qt.formatTime(now, "HH.mm")
    readonly property string greeting: {
        const hour = now.getHours()
        const salutation = hour < 12 ? qsTr("bom dia") : hour < 18 ? qsTr("boa tarde") : qsTr("boa noite")
        return userName ? qsTr("%1, %2.").arg(salutation).arg(userName) : qsTr("%1.").arg(salutation)
    }

    function clearInput() {
        input.clear()
    }

    function focusInput() {
        input.forceActiveFocus()
    }

    function dismissPowerOff() {
        confirmingPowerOff = false
        pendingPower = ""
        focusInput()
    }

    Keys.onEscapePressed: {
        if (confirmingPowerOff)
            dismissPowerOff()
        else
            userChangeRequested()
    }

    Rectangle {
        anchors.fill: parent
        color: "#fcfcfc"
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: Math.max(8, 32 * view.unit)
        radius: Math.max(8, 26 * view.unit)
        color: "#f1f1f1"
    }

    Rectangle {
        id: surface

        anchors.fill: parent
        anchors.margins: Math.max(16, 64 * view.unit)
        radius: Math.max(8, 17 * view.unit)
        color: "#161518"

        Text {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: Math.max(14, 36 * view.unit)
            width: Math.min(implicitWidth, parent.width * 0.75)
            elide: Text.ElideLeft
            textFormat: Text.PlainText
            text: view.hostName
            opacity: 0
            Component.onCompleted: opacity = 1
            Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
            color: "#919098"
            font.family: "monospace"
            font.pixelSize: Math.max(12, 22 * view.unit)
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: Math.max(18, 72 * view.unit)
            anchors.rightMargin: Math.max(16, 72 * view.unit)
            anchors.bottomMargin: Math.max(18, 31 * view.unit)
            spacing: Math.max(6, 22 * view.unit)
            opacity: 0
            Component.onCompleted: opacity = 1
            Behavior on opacity { NumberAnimation { duration: 550; easing.type: Easing.OutCubic } }

            Text {
                textFormat: Text.StyledText
                text: view.time.replace(".", '<font color="' + view.accent + '">.</font>')
                color: "#ddd8ce"
                font.family: "Liberation Serif"
                font.italic: true
                font.pixelSize: Math.max(40, 148 * view.unit)
                Accessible.name: Qt.formatTime(view.now, "HH:mm")
            }

            AbstractButton {
                id: account

                width: Math.min(implicitWidth, parent.width)
                text: view.greeting
                padding: 2
                Accessible.name: qsTr("%1 Trocar usuário").arg(text)
                onClicked: view.userChangeRequested()

                contentItem: Text {
                    textFormat: Text.PlainText
                    text: account.text
                    color: account.activeFocus || account.hovered ? "#ddd8ce" : "#aaa8b0"
                    Behavior on color { ColorAnimation { duration: 160 } }
                    font.family: "monospace"
                    font.pixelSize: Math.max(13, 23 * view.unit)
                    elide: Text.ElideRight
                }
                background: Rectangle {
                    color: "transparent"
                    border.width: account.activeFocus ? 1 : 0
                    border.color: view.accent
                }
            }

            Row {
                width: parent.width
                spacing: Math.max(8, 18 * view.unit)

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: ">"
                    font.family: "monospace"
                    font.pixelSize: Math.max(14, 24 * view.unit)
                    color: "#aaa8b0"
                }

                TextField {
                    id: input

                    objectName: "loginResponse"
                    width: parent.width - x
                    padding: 0
                    leftPadding: 1
                    focus: true
                    enabled: view.acceptingInput && !view.confirmingPowerOff
                    echoMode: view.secret ? TextInput.Password : TextInput.Normal
                    passwordMaskDelay: 0
                    passwordCharacter: "·"
                    inputMethodHints: view.secret
                        ? Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText : Qt.ImhNone
                    Accessible.name: view.prompt
                    placeholderText: enabled ? view.prompt : ""
                    placeholderTextColor: "#94929a"
                    color: "#ddd8ce"
                    font.family: "monospace"
                    font.pixelSize: Math.max(14, 25 * view.unit)
                    font.letterSpacing: view.secret ? Math.max(2, 6 * view.unit) : 0
                    background: Item {}
                    cursorDelegate: Rectangle {
                        width: Math.max(5, 13 * view.unit)
                        color: view.accent
                        opacity: 0.85
                    }

                    onAccepted: {
                        const response = text
                        clear()
                        view.submitted(response)
                    }
                }
            }

            Text {
                width: parent.width - 44
                height: Math.max(16, 19 * view.unit)
                textFormat: Text.PlainText
                text: view.statusText
                color: "#edaa94"
                font.family: "monospace"
                font.pixelSize: Math.max(11, 15 * view.unit)
                elide: Text.ElideRight
                Accessible.role: Accessible.StaticText
            }
        }

        AbstractButton {
            id: powerOff

            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Math.max(10, 32 * view.unit)
            width: Math.max(35, 48 * view.unit)
            height: width
            visible: !view.confirmingPowerOff
            Accessible.name: qsTr("Opções de energia")
            onClicked: {
                view.confirmingPowerOff = true
                view.pendingPower = ""
                cancelPowerOff.forceActiveFocus()
            }

            background: Rectangle {
                radius: width / 2
                color: "transparent"
                border.width: powerOff.activeFocus ? 1 : 0
                border.color: view.accent
            }

            contentItem: Text {
                text: "\u23fb"
                color: powerOff.activeFocus || powerOff.hovered ? "#ddd8ce" : "#aaa8b0"
                Behavior on color { ColorAnimation { duration: 160 } }
                font.pixelSize: Math.max(19, 27 * view.unit)
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Flow {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Math.max(9, 24 * view.unit)
            width: Math.min(implicitWidth, parent.width - 18)
            layoutDirection: Qt.RightToLeft
            spacing: 4
            visible: opacity > 0
            enabled: view.confirmingPowerOff
            opacity: view.confirmingPowerOff ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

            Button {
                id: cancelPowerOff
                objectName: "cancelPower"
                text: qsTr("Cancelar")
                onClicked: view.dismissPowerOff()
            }
            Button {
                objectName: "restartButton"
                text: view.pendingPower === "reboot" ? qsTr("Confirmar reinício") : qsTr("Reiniciar")
                onClicked: {
                    if (view.pendingPower === "reboot") {
                        view.dismissPowerOff()
                        view.powerRequested("reboot")
                    } else {
                        view.pendingPower = "reboot"
                    }
                }
            }
            Button {
                objectName: "shutdownButton"
                text: view.pendingPower === "poweroff" ? qsTr("Confirmar desligamento") : qsTr("Desligar")
                onClicked: {
                    if (view.pendingPower === "poweroff") {
                        view.dismissPowerOff()
                        view.powerRequested("poweroff")
                    } else {
                        view.pendingPower = "poweroff"
                    }
                }
            }
        }
    }
}
