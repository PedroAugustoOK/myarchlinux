pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel
    required property string fontFamily
    signal requested(string mode, string audio)
    readonly property var audioOptions: [
        { label: qsTr("Sem áudio"), value: "silent" },
        { label: qsTr("Áudio do sistema"), value: "system" },
        { label: qsTr("Sistema + microfone"), value: "both" },
        { label: qsTr("Apenas microfone"), value: "microphone" }
    ]
    objectName: "screenRecordPanel"
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape
    background: PanelFrame {}
    onAboutToShow: choices.currentIndex = 1
    onOpened: choices.forceActiveFocus()

    function selectAudio(index: int) {
        const option = audioOptions[index]
        if (!option) return
        panel.close()
        panel.requested("smart", option.value)
    }

    FontLoader {
        id: nerdSymbols
        source: "file:///usr/share/fonts/TTF/SymbolsNerdFontMono-Regular.ttf"
    }

    contentItem: ColumnLayout {
        spacing: 6
        Text {
            objectName: "recordHeading"
            Layout.fillWidth: true
            text: qsTr("Gravar tela")
            color: DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: 13
            elide: Text.ElideRight
        }
        ListView {
            id: choices
            objectName: "recordAudioOptions"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            model: panel.audioOptions
            spacing: 2
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0
            Accessible.role: Accessible.List
            Accessible.name: qsTr("Áudio da gravação")
            Keys.onReturnPressed: panel.selectAudio(currentIndex)
            Keys.onEnterPressed: panel.selectAudio(currentIndex)
            Keys.onSpacePressed: panel.selectAudio(currentIndex)
            onCurrentIndexChanged: Qt.callLater(revealSelection)
            onHeightChanged: Qt.callLater(revealSelection)
            function revealSelection() {
                if (currentIndex >= 0 && visible) {
                    forceLayout()
                    positionViewAtIndex(currentIndex, ListView.Contain)
                }
            }
            delegate: RadioRow {
                id: optionRow
                required property int index
                required property var modelData
                objectName: "recordAudioOption-" + modelData.value
                width: choices.width
                height: 36
                fontFamily: panel.fontFamily
                iconFamily: nerdSymbols.name || "Symbols Nerd Font Mono"
                glyph: "\uf03d"
                text: modelData.label
                selected: ListView.isCurrentItem
                showFocusOutline: false
                focusPolicy: Qt.NoFocus
                onClicked: panel.selectAudio(index)
            }
        }
        Text {
            objectName: "recordSelectionHint"
            Layout.fillWidth: true
            text: qsTr("Depois, selecione uma área, janela ou tela")
            color: DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: 11
            wrapMode: Text.Wrap
        }
    }
}
