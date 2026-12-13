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

    FontLoader {
        id: nerdSymbols
        source: "file:///usr/share/fonts/TTF/SymbolsNerdFontMono-Regular.ttf"
    }

    contentItem: ColumnLayout {
        spacing: 6
        Text {
            Layout.fillWidth: true
            text: qsTr("Gravação de tela")
            color: DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: 13
            elide: Text.ElideRight
        }
        Switch {
            id: sound
            objectName: "recordAudio"
            Layout.fillWidth: true
            implicitHeight: 32
            text: qsTr("Gravar áudio do sistema")
            checked: true
            font.family: panel.fontFamily
            font.pixelSize: 13
            KeyNavigation.down: region
            indicator: Rectangle {
                objectName: "recordAudioTrack"
                x: sound.width - width
                y: (sound.height - height) / 2
                width: 34
                height: 18
                radius: 9
                color: sound.checked ? DesktopTheme.colors.accent : DesktopTheme.colors.tile
                border.width: sound.activeFocus ? 2 : 0
                border.color: DesktopTheme.colors.foreground
                Rectangle {
                    width: 12
                    height: 12
                    radius: 6
                    x: sound.checked ? parent.width - width - 3 : 3
                    anchors.verticalCenter: parent.verticalCenter
                    color: sound.checked ? DesktopTheme.colors.frame : DesktopTheme.colors.muted
                }
            }
            contentItem: Text {
                text: sound.text
                color: DesktopTheme.colors.foreground
                font: sound.font
                rightPadding: 42
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
        RadioRow {
            id: region
            objectName: "recordRegion"
            Layout.fillWidth: true
            fontFamily: panel.fontFamily
            iconFamily: nerdSymbols.name || "Symbols Nerd Font Mono"
            glyph: "\uf125"
            text: qsTr("Selecionar região")
            selected: activeFocus
            showFocusOutline: false
            KeyNavigation.up: sound
            KeyNavigation.down: monitor
            Keys.onReturnPressed: click()
            Keys.onEnterPressed: click()
            onClicked: {
                panel.close()
                panel.requested("region", sound.checked)
            }
        }
        RadioRow {
            id: monitor
            objectName: "recordMonitor"
            Layout.fillWidth: true
            fontFamily: panel.fontFamily
            iconFamily: nerdSymbols.name || "Symbols Nerd Font Mono"
            glyph: "\uf108"
            text: qsTr("Monitor em foco")
            selected: activeFocus
            showFocusOutline: false
            KeyNavigation.up: region
            KeyNavigation.down: sound
            Keys.onReturnPressed: click()
            Keys.onEnterPressed: click()
            onClicked: {
                panel.close()
                panel.requested("monitor", sound.checked)
            }
        }
    }
}
