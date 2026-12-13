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
        { action: "screensaver", label: qsTr("Proteção de tela"), glyph: "\uef5b", prompt: "" },
        { action: "lock", label: qsTr("Bloquear"), glyph: "\ue899", prompt: "" },
        { action: "suspend", label: qsTr("Suspender"), glyph: "\ue1a3", prompt: "" },
        { action: "hibernate", label: qsTr("Hibernar"), glyph: "\ue1a3", prompt: "" },
        { action: "logout", label: qsTr("Sair"), glyph: "\ue9ba", prompt: qsTr("Sair da sessão?") },
        { action: "reboot", label: qsTr("Reiniciar"), glyph: "\uf053", prompt: qsTr("Reiniciar o computador?") },
        { action: "poweroff", label: qsTr("Desligar"), glyph: "\uf8c7", prompt: qsTr("Desligar o computador?") }
    ]
    property int pendingIndex: -1
    property string feedback: ""
    property Repeater actionRows
    readonly property bool confirming: pendingIndex >= 0
    readonly property int preferredWidth: 308
    readonly property int preferredHeight: (confirming ? 120 : 354) + (feedback !== "" || !live ? 24 : 0)

    objectName: "sessionPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - 16)
    padding: 12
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
        focusAction(0, 1)
        const index = actions.findIndex(entry => entry.action === requestedAction)
        requestedAction = ""
        if (index >= 0)
            activateAction(index)
    }

    function focusAction(index: int, step: int) {
        if (!actionRows?.count)
            return
        const count = actionRows.count
        for (let offset = 0; offset < count; ++offset) {
            const candidate = (index + offset * step + count * 2) % count
            if (availableActions === null || availableActions.includes(actions[candidate].action)) {
                actionRows.itemAt(candidate)?.row.forceActiveFocus()
                return
            }
        }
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
        if (index < 0)
            return
        pendingIndex = -1
        if (confirmed)
            showResult(index)
        focusAction(index, 1)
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
            text: qsTr("Sistema")
            font.family: panel.fontFamily
            font.pixelSize: 13
            color: DesktopTheme.colors.muted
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

                    delegate: Item {
                        id: entry
                        required property int index
                        required property var modelData
                        readonly property alias row: actionRow
                        Layout.fillWidth: true
                        implicitHeight: 38 + (index === 2 || index === 4 ? 7 : 0)

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            visible: index === 2 || index === 4
                            height: 1
                            color: DesktopTheme.colors.divider
                        }

                        RadioRow {
                            id: actionRow
                            objectName: "sessionAction" + entry.index
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 38
                            fontFamily: panel.fontFamily
                            iconFamily: panel.iconFamily
                            glyph: entry.modelData.glyph
                            text: entry.modelData.label
                            opacity: panel.availableActions === null || panel.availableActions.includes(entry.modelData.action) ? 1 : 0.5
                            trailing: panel.availableActions !== null && !panel.availableActions.includes(entry.modelData.action) ? qsTr("Indisponível") : ""
                            trailingPixelSize: 11
                            selected: activeFocus
                            showFocusOutline: false
                            textPixelSize: 14
                            glyphPixelSize: 19
                            Keys.onUpPressed: panel.focusAction(entry.index - 1, -1)
                            Keys.onDownPressed: panel.focusAction(entry.index + 1, 1)
                            Keys.onRightPressed: panel.activateAction(entry.index)
                            Keys.onLeftPressed: panel.close()
                            Keys.onPressed: event => {
                                if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
                                    panel.focusAction(event.key === Qt.Key_Home ? 0 : rows.count - 1,
                                        event.key === Qt.Key_Home ? 1 : -1)
                                    event.accepted = true
                                }
                            }
                            Keys.onReturnPressed: panel.activateAction(entry.index)
                            Keys.onEnterPressed: panel.activateAction(entry.index)
                            onClicked: panel.activateAction(entry.index)
                        }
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
                    selected: activeFocus
                    showFocusOutline: false
                    Keys.onRightPressed: confirmButton.forceActiveFocus()
                    Keys.onLeftPressed: panel.finishConfirmation(false)
                    Keys.onReturnPressed: panel.finishConfirmation(false)
                    Keys.onEnterPressed: panel.finishConfirmation(false)
                    onClicked: panel.finishConfirmation(false)
                }

                RadioRow {
                    id: confirmButton
                    objectName: "sessionConfirm"
                    Layout.fillWidth: true
                    fontFamily: panel.fontFamily
                    text: qsTr("Confirmar")
                    textColor: DesktopTheme.colors.error
                    selected: activeFocus
                    showFocusOutline: false
                    Keys.onLeftPressed: cancelButton.forceActiveFocus()
                    Keys.onReturnPressed: panel.finishConfirmation(true)
                    Keys.onEnterPressed: panel.finishConfirmation(true)
                    onClicked: panel.finishConfirmation(true)
                }
            }

            Item { Layout.fillHeight: true }
        }

        Rectangle {
            visible: panel.feedback !== "" || !panel.live
            Layout.fillWidth: true
            implicitHeight: 1
            color: DesktopTheme.colors.divider
        }

        Text {
            objectName: "sessionFeedback"
            Layout.fillWidth: true
            text: panel.feedback || (panel.live ? "" : qsTr("Prévia · ações simuladas"))
            visible: text !== ""
            color: DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: 11
        }
    }
}
