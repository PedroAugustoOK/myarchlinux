pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import QtCore

Window {
    width: 1100
    height: 660
    title: "MyArch — Prévia de login"
    visible: true

    LoginView {
        id: login

        anchors.fill: parent
        userName: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().split("/").filter(part => part).pop() ?? ""
        hostName: "myarch"
        now: new Date(2026, 0, 1, 18, 58)
        prompt: qsTr("Senha")
        secret: true
        Component.onCompleted: focusInput()
        onSubmitted: statusText = qsTr("Prévia de autenticação")
        onPowerRequested: action => statusText = action === "reboot" ? qsTr("Prévia de reinício") : qsTr("Prévia de desligamento")
        onUserChangeRequested: {
            userName = ""
            prompt = qsTr("Usuário")
            secret = false
            clearInput()
            focusInput()
        }
    }
}
