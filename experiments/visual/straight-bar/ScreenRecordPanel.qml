pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel
    required property string fontFamily
    signal requested(string mode, bool audio)
    objectName: "screenRecordPanel"
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape
    onOpened: region.forceActiveFocus()
    background: PanelFrame {}
    contentItem: ColumnLayout {
        spacing: 8
        Text {
            text: qsTr("Gravação de tela")
            color: DesktopTheme.colors.foreground
            font.family: panel.fontFamily
            font.pixelSize: 19
        }
        CheckBox {
            id: sound
            text: qsTr("Gravar áudio do sistema")
            checked: true
            font.family: panel.fontFamily
            palette.windowText: DesktopTheme.colors.foreground
            palette.text: DesktopTheme.colors.foreground
            palette.buttonText: DesktopTheme.colors.foreground
        }
        RadioRow {
            id: region
            objectName: "recordRegion"
            Layout.fillWidth: true
            fontFamily: panel.fontFamily
            text: qsTr("Selecionar região")
            onClicked: {
                panel.close()
                panel.requested("region", sound.checked)
            }
        }
        RadioRow {
            objectName: "recordMonitor"
            Layout.fillWidth: true
            fontFamily: panel.fontFamily
            text: qsTr("Monitor em foco")
            onClicked: {
                panel.close()
                panel.requested("monitor", sound.checked)
            }
        }
    }
}
