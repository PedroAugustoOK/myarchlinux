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
        id: surface

        anchors.fill: parent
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

        Item {
            id: powerMenu

            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Math.max(12, 32 * view.unit)
            width: Math.max(40, 48 * view.unit)
            height: width

            PowerIcon {
                id: restartButton
                objectName: "restartButton"
                iconGlyph: "↻"
                accessibleLabel: view.pendingPower === "reboot"
                    ? qsTr("Confirmar reinício") : qsTr("Reiniciar")
                enabled: view.confirmingPowerOff
                opacity: view.confirmingPowerOff ? 1 : 0
                x: view.confirmingPowerOff ? -width - 8 : 0
                highlighted: view.pendingPower === "reboot"
                onClicked: {
                    if (view.pendingPower === "reboot") {
                        view.dismissPowerOff()
                        view.powerRequested("reboot")
                    } else {
                        view.pendingPower = "reboot"
                    }
                }
                Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 160 } }
            }

            PowerIcon {
                id: shutdownButton
                objectName: "shutdownButton"
                iconGlyph: "⏻"
                accessibleLabel: view.pendingPower === "poweroff"
                    ? qsTr("Confirmar desligamento") : qsTr("Desligar")
                enabled: view.confirmingPowerOff
                opacity: view.confirmingPowerOff ? 1 : 0
                x: view.confirmingPowerOff ? -2 * (width + 8) : 0
                highlighted: view.pendingPower === "poweroff"
                onClicked: {
                    if (view.pendingPower === "poweroff") {
                        view.dismissPowerOff()
                        view.powerRequested("poweroff")
                    } else {
                        view.pendingPower = "poweroff"
                    }
                }
                Behavior on x { NumberAnimation { duration: 270; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }

            PowerIcon {
                id: powerToggle
                objectName: "powerToggle"
                iconGlyph: view.confirmingPowerOff ? "×" : "⏻"
                accessibleLabel: view.confirmingPowerOff ? qsTr("Fechar opções de energia") : qsTr("Opções de energia")
                onClicked: {
                    if (view.confirmingPowerOff) {
                        view.dismissPowerOff()
                    } else {
                        view.confirmingPowerOff = true
                        view.pendingPower = ""
                        restartButton.forceActiveFocus()
                    }
                }
            }

            Text {
                anchors.right: parent.right
                anchors.bottom: parent.top
                anchors.bottomMargin: 8
                width: Math.min(230, surface.width - 24)
                horizontalAlignment: Text.AlignRight
                text: view.pendingPower === "reboot" ? qsTr("Clique novamente para reiniciar")
                    : view.pendingPower === "poweroff" ? qsTr("Clique novamente para desligar") : ""
                visible: text !== ""
                color: view.accent
                font.family: "monospace"
                font.pixelSize: Math.max(11, 14 * view.unit)
                wrapMode: Text.WordWrap
            }
        }
    }

    component PowerIcon: AbstractButton {
        id: button

        required property string iconGlyph
        required property string accessibleLabel
        property bool highlighted: false
        width: powerMenu.width
        height: width
        Accessible.name: accessibleLabel
        focusPolicy: Qt.StrongFocus

        background: Rectangle {
            radius: width / 2
            color: button.highlighted ? "#46302c"
                : button.hovered || button.activeFocus ? "#302a2b" : "transparent"
            border.width: button.activeFocus ? 1 : 0
            border.color: view.accent
            Behavior on color { ColorAnimation { duration: 160 } }
        }

        contentItem: Text {
            text: button.iconGlyph
            color: button.highlighted ? view.accent : button.hovered || button.activeFocus ? "#ddd8ce" : "#aaa8b0"
            Behavior on color { ColorAnimation { duration: 160 } }
            font.family: "DejaVu Sans"
            font.pixelSize: Math.max(21, 27 * view.unit)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }
}
