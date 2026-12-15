pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

Popup {
    id: panel
    required property string fontFamily
    property string iconFamily
    property string recordingState: "idle"
    signal requested(string mode, string audio)
    signal stopRequested()
    readonly property bool choosingAudio: recordingState === "idle"
    readonly property bool compact: height < preferredHeight
    readonly property int preferredWidth: 340
    readonly property int preferredHeight: 252
    readonly property int preferredStatusHeight: 142
    readonly property var audioOptions: [
        { label: qsTr("Sem áudio"), value: "silent" },
        { label: qsTr("Áudio do sistema"), value: "system" },
        { label: qsTr("Sistema + microfone"), value: "both" },
        { label: qsTr("Apenas microfone"), value: "microphone" }
    ]
    objectName: "screenRecordPanel"
    width: Math.min(preferredWidth, (parent?.width ?? preferredWidth + 16) - 16)
    height: Math.min(choosingAudio ? preferredHeight : preferredStatusHeight, (parent?.height ?? preferredHeight + 16) - 16)
    padding: compact ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    closePolicy: Popup.CloseOnEscape
    background: PanelFrame {}
    onAboutToShow: choices.currentIndex = 1
    onOpened: focusControl()
    onRecordingStateChanged: if (opened) Qt.callLater(focusControl)

    function focusControl() {
        if (choosingAudio)
            choices.forceActiveFocus()
        else
            stopButton.forceActiveFocus()
    }

    function selectAudio(index: int) {
        const option = audioOptions[index]
        if (!choosingAudio || !option)
            return
        panel.close()
        panel.requested("smart", option.value)
    }

    function stopCurrent() {
        if (choosingAudio)
            return
        panel.close()
        panel.stopRequested()
    }

    contentItem: ColumnLayout {
        spacing: ShellStyle.inlineGap

        PanelTitle {
            objectName: "recordHeading"
            Layout.fillWidth: true
            title: panel.recordingState === "recording" ? qsTr("Gravação em andamento")
                : panel.recordingState === "selecting" ? qsTr("Selecionando região") : qsTr("Gravar tela")
            fontFamily: panel.fontFamily
            iconFamily: panel.iconFamily
            glyph: panel.iconFamily ? Icons.record : ""
        }

        ListView {
            id: choices
            objectName: "recordAudioOptions"
            visible: panel.choosingAudio
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            model: panel.audioOptions
            spacing: ShellStyle.rowGap
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0
            Accessible.role: Accessible.List
            Accessible.name: qsTr("Áudio da gravação")
            Keys.onReturnPressed: event => { if (!event.isAutoRepeat) panel.selectAudio(currentIndex) }
            Keys.onEnterPressed: event => { if (!event.isAutoRepeat) panel.selectAudio(currentIndex) }
            Keys.onSpacePressed: event => { if (!event.isAutoRepeat) panel.selectAudio(currentIndex) }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
                    currentIndex = event.key === Qt.Key_Home ? 0 : count - 1
                    event.accepted = true
                }
            }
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
                height: panel.compact ? ShellStyle.compactMenuRowHeight : ShellStyle.menuRowHeight
                fontFamily: panel.fontFamily
                text: modelData.label
                selected: ListView.isCurrentItem
                emphasizeSelection: true
                outlineFocused: choices.activeFocus && selected
                focusPolicy: Qt.NoFocus
                onClicked: panel.selectAudio(index)
            }
        }

        Text {
            objectName: "recordSelectionHint"
            Layout.fillWidth: true
            text: panel.recordingState === "recording" ? qsTr("O vídeo é finalizado ao encerrar.")
                : panel.recordingState === "selecting" ? qsTr("Arraste uma área ou clique em uma janela ou tela.")
                : qsTr("Depois, escolha área, janela ou tela.")
            color: DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: ShellStyle.captionSize
            wrapMode: Text.Wrap
        }

        Item { visible: !panel.choosingAudio; Layout.fillHeight: true }

        RadioRow {
            id: stopButton
            objectName: "recordStop"
            visible: !panel.choosingAudio
            Layout.alignment: Qt.AlignRight
            text: panel.recordingState === "selecting" ? qsTr("Cancelar seleção") : qsTr("Encerrar gravação")
            fontFamily: panel.fontFamily
            fill: DesktopTheme.colors.selected
            implicitHeight: ShellStyle.menuRowHeight
            onClicked: panel.stopCurrent()
            Keys.onReturnPressed: event => { if (!event.isAutoRepeat) panel.stopCurrent() }
            Keys.onEnterPressed: event => { if (!event.isAutoRepeat) panel.stopCurrent() }
        }
    }
}
