pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "appearance"

ColumnLayout {
    id: instructions
    required property string fontFamily
    property string actionObjectName: "wifiOpenEduroam"
    property string networkName
    property bool preview: false
    readonly property bool genericGuide: networkName === ""
    readonly property bool eduroam: networkName.toLowerCase() === "eduroam"
    signal openRequested()

    Layout.fillWidth: true
    spacing: ShellStyle.inlineGap

    Text {
        Layout.fillWidth: true
        text: instructions.genericGuide
            ? qsTr("Para eduroam, instale o perfil da sua instituição antes de conectar. Para outras redes 802.1X, solicite o perfil à TI.")
            : instructions.eduroam ? qsTr("Instale o perfil eduroam da sua instituição antes de conectar.")
            : qsTr("Solicite à TI da instituição o perfil 802.1X desta rede antes de conectar.")
        textFormat: Text.PlainText
        color: DesktopTheme.colors.muted
        font.family: instructions.fontFamily
        font.pixelSize: ShellStyle.captionSize
        wrapMode: Text.Wrap
    }

    RadioRow {
        objectName: instructions.actionObjectName
        visible: instructions.genericGuide || instructions.eduroam
        Layout.fillWidth: true
        implicitHeight: 34
        text: instructions.preview ? qsTr("Ver endereço do eduroam CAT") : qsTr("Abrir eduroam CAT")
        trailing: instructions.preview ? "" : "↗"
        fontFamily: instructions.fontFamily
        onClicked: instructions.openRequested()
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
    }
}
