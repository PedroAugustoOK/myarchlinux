pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    property bool live: false
    property var availableActions: null
    property string requestedAction: ""
    signal actionRequested(string action)

    readonly property var actions: [
        { action: "screensaver", label: qsTr("Proteção de tela"), glyph: "\ue30c", prompt: "" },
        { action: "lock", label: qsTr("Bloquear"), glyph: "\ue899", prompt: "" },
        { action: "suspend", label: qsTr("Suspender"), glyph: "\uf159", prompt: "" },
        { action: "hibernate", label: qsTr("Hibernar"), glyph: "\uf037", prompt: "" },
        { action: "logout", label: qsTr("Sair"), glyph: "\ue9ba", prompt: qsTr("Sair da sessão?") },
        { action: "reboot", label: qsTr("Reiniciar"), glyph: "\uf053", prompt: qsTr("Reiniciar o computador?") },
        { action: "poweroff", label: qsTr("Desligar"), glyph: "\uf8c7", prompt: qsTr("Desligar o computador?") }
    ]
    property int pendingIndex: -1
    property string feedback: ""
    property Repeater actionRows
    readonly property bool confirming: pendingIndex >= 0

    objectName: "sessionPanel"
    width: Math.min(292, parent.width - 16)
    height: Math.min(confirming ? 168 : 324, parent.height - 16)
    padding: 14
    focus: true
    modal: true
    dim: false
    closePolicy: confirming ? Popup.NoAutoClose : Popup.CloseOnEscape

    onAboutToShow: {
        pendingIndex = -1
        feedback = ""
    }
    onClosed: requestedAction = ""
    onOpened: {
        scroll.resetScroll()
        focusAction(0)
        const index = actions.findIndex(entry => entry.action === requestedAction)
        requestedAction = ""
        if (index >= 0)
            activateAction(index)
    }

    function focusAction(index: int) {
        if (actionRows)
            actionRows.itemAt(Math.max(0, Math.min(index, actionRows.count - 1)))?.forceActiveFocus()
    }

    function activateAction(index: int) {
        if (!actions[index] || (availableActions !== null && !availableActions.includes(actions[index].action)))
            return
        if (actions[index].prompt !== "") {
            pendingIndex = index
            cancelButton.forceActiveFocus()
        } else {
            showResult(index)
        }
    }

    function showResult(index: int) {
        if (live)
            actionRequested(actions[index].action)
        else
            feedback = qsTr("Simulação · %1").arg(actions[index].label)
    }

    function finishConfirmation(confirmed: bool) {
        const index = pendingIndex
        pendingIndex = -1
        if (confirmed)
            showResult(index)
        focusAction(index)
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 8

        Keys.onEscapePressed: event => {
            if (panel.confirming) {
                panel.finishConfirmation(false)
                event.accepted = true
            } else {
                event.accepted = false
            }
        }

        Text {
            visible: panel.confirming
            text: qsTr("Sessão")
            font.family: panel.fontFamily
            font.weight: Font.Medium
            font.pixelSize: 18
            color: DesktopTheme.colors.foreground
        }

        PanelScroll {
            id: scroll

            objectName: "sessionScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !panel.confirming

            body: ColumnLayout {
                spacing: 2

                Repeater {
                    id: rows

                    model: panel.actions
                    Component.onCompleted: panel.actionRows = rows

                    delegate: RadioRow {
                        required property int index
                        required property var modelData

                        objectName: "sessionAction" + index
                        Layout.fillWidth: true
                        fontFamily: panel.fontFamily
                        iconFamily: panel.iconFamily
                        glyph: modelData.glyph
                        text: modelData.label
                        opacity: panel.availableActions === null || panel.availableActions.includes(modelData.action) ? 1 : 0.5
                        trailing: panel.availableActions !== null && !panel.availableActions.includes(modelData.action) ? qsTr("Indisponível") : ""
                        selected: activeFocus
                        textPixelSize: 15
                        glyphPixelSize: 20
                        glyphColor: activeFocus ? DesktopTheme.colors.accent : DesktopTheme.colors.muted
                        topPadding: index === 2 || index === 4 ? 10 : 4
                        implicitHeight: index === 2 || index === 4 ? 40 : 34

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            visible: index === 2 || index === 4
                            height: 1
                            color: DesktopTheme.colors.divider
                        }

                        Keys.onUpPressed: panel.focusAction(index - 1)
                        Keys.onDownPressed: panel.focusAction(index + 1)
                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
                                panel.focusAction(event.key === Qt.Key_Home ? 0 : rows.count - 1)
                                event.accepted = true
                            }
                        }
                        Keys.onReturnPressed: panel.activateAction(index)
                        Keys.onEnterPressed: panel.activateAction(index)
                        onClicked: panel.activateAction(index)
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: panel.confirming
            spacing: 10

            Text {
                objectName: "sessionPrompt"
                Layout.fillWidth: true
                text: panel.confirming ? panel.actions[panel.pendingIndex].prompt : ""
                color: DesktopTheme.colors.foreground
                font.family: panel.fontFamily
                font.pixelSize: 16
                wrapMode: Text.WordWrap
            }

            RowLayout {
                RadioRow {
                    id: cancelButton

                    objectName: "sessionCancel"
                    Layout.fillWidth: true
                    fontFamily: panel.fontFamily
                    text: qsTr("Cancelar")
                    Keys.onReturnPressed: panel.finishConfirmation(false)
                    Keys.onEnterPressed: panel.finishConfirmation(false)
                    onClicked: panel.finishConfirmation(false)
                }

                RadioRow {
                    objectName: "sessionConfirm"
                    Layout.fillWidth: true
                    fontFamily: panel.fontFamily
                    text: qsTr("Confirmar")
                    textColor: DesktopTheme.colors.error
                    Keys.onReturnPressed: panel.finishConfirmation(true)
                    Keys.onEnterPressed: panel.finishConfirmation(true)
                    onClicked: panel.finishConfirmation(true)
                }
            }

            Item { Layout.fillHeight: true }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: DesktopTheme.colors.divider
        }

        Text {
            objectName: "sessionFeedback"
            Layout.fillWidth: true
            text: panel.feedback || (panel.live ? "" : qsTr("Prévia · ações simuladas"))
            color: DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: 11
        }
    }
}
