pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

ColumnLayout {
    id: instructions
    required property string fontFamily
    property string actionObjectName: "wifiOpenEduroam"
    signal openRequested()

    Layout.fillWidth: true
    spacing: ShellStyle.inlineGap

    Text {
        Layout.fillWidth: true
        text: qsTr("Para eduroam, instale o perfil da sua instituição antes de conectar. Para outras redes 802.1X, solicite o perfil à TI.")
        textFormat: Text.PlainText
        color: DesktopTheme.colors.muted
        font.family: instructions.fontFamily
        font.pixelSize: ShellStyle.captionSize
        wrapMode: Text.Wrap
    }

    RadioRow {
        objectName: instructions.actionObjectName
        Layout.fillWidth: true
        implicitHeight: 34
        text: qsTr("Abrir eduroam CAT")
        trailing: "↗"
        fontFamily: instructions.fontFamily
        onClicked: instructions.openRequested()
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
    }
}
