pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    property bool live: false
    property var availableActions: null
    property string requestedAction: ""
    signal actionRequested(string action)

    readonly property var actions: [
        { action: "screensaver", label: qsTr("Proteção de tela"), glyph: Icons.screensaver, prompt: "" },
        { action: "lock", label: qsTr("Bloquear"), glyph: Icons.lock, prompt: "" },
        { action: "suspend", label: qsTr("Suspender"), glyph: Icons.suspend, prompt: "" },
        { action: "hibernate", label: qsTr("Hibernar"), glyph: Icons.hibernate, prompt: "" },
        { action: "logout", label: qsTr("Sair"), glyph: Icons.logout, prompt: qsTr("Sair da sessão?") },
        { action: "reboot", label: qsTr("Reiniciar"), glyph: Icons.reboot, prompt: qsTr("Reiniciar o computador?") },
        { action: "poweroff", label: qsTr("Desligar"), glyph: Icons.poweroff, prompt: qsTr("Desligar o computador?") }
    ]
    property int pendingIndex: -1
    property int focusedActionIndex: -1
    property string feedback: ""
    property bool feedbackIsError: false
    property Repeater actionRows
    readonly property bool confirming: pendingIndex >= 0
    readonly property int preferredWidth: 320
    property bool compact: (parent?.height ?? 600) < 260
    readonly property int rowHeight: compact ? ShellStyle.compactMenuRowHeight : ShellStyle.menuRowHeight
    readonly property int listHeight: actions.length * rowHeight
        + (actions.length - 1) * ShellStyle.rowGap + 2 * ShellStyle.inlineGap
    readonly property int preferredHeight: 2 * padding + ShellStyle.headingHeight + ShellStyle.inlineGap
        + (confirming ? confirmBox.implicitHeight : listHeight)
        + (feedback !== "" || !live ? feedbackLabel.implicitHeight + 1 + 2 * ShellStyle.inlineGap : 0)

    objectName: "sessionPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - 16)
    padding: compact || width < preferredWidth ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    modal: true
    dim: false
    closePolicy: confirming ? Popup.NoAutoClose : Popup.CloseOnEscape

    onAboutToShow: {
        pendingIndex = -1
        focusedActionIndex = -1
        feedback = ""
        feedbackIsError = false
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

    onAvailableActionsChanged: {
        if (!opened)
            return
        if (confirming && !actionAvailable(pendingIndex))
            cancelButton.forceActiveFocus()
        else if (!confirming && !actionAvailable(focusedActionIndex))
            Qt.callLater(() => { if (opened && !confirming) focusAction(0, 1) })
    }

    function actionAvailable(index: int): bool {
        return !!actions[index] && (availableActions === null || availableActions.includes(actions[index].action))
    }

    function focusAction(index: int, step: int) {
        if (!actionRows?.count)
            return
        const count = actionRows.count
        for (let offset = 0; offset < count; ++offset) {
            const candidate = (index + offset * step + count * 2) % count
            if (actionAvailable(candidate)) {
                actionRows.itemAt(candidate)?.forceActiveFocus()
                return
            }
        }
        contentItem.forceActiveFocus()
    }

    function activateAction(index: int) {
        if (!actionAvailable(index))
            return
        if (actions[index].prompt !== "") {
            pendingIndex = index
            cancelButton.forceActiveFocus()
        } else {
            showResult(index)
        }
    }

    function showResult(index: int) {
        feedbackIsError = false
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
        if (confirmed && actionAvailable(index))
            showResult(index)
        focusAction(index, 1)
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: ShellStyle.inlineGap

        Keys.onEscapePressed: event => {
            if (panel.confirming) {
                panel.finishConfirmation(false)
                event.accepted = true
            } else {
                event.accepted = false
            }
        }
        Keys.onLeftPressed: if (!panel.confirming) panel.close()

        PanelTitle {
            Layout.fillWidth: true
            title: qsTr("Sistema")
            glyph: Icons.system
            fontFamily: panel.fontFamily
            iconFamily: panel.iconFamily
        }

        PanelScroll {
            id: scroll

            objectName: "sessionScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !panel.confirming

            body: ColumnLayout {
                spacing: ShellStyle.rowGap

                Repeater {
                    id: rows

                    model: panel.actions
                    Component.onCompleted: panel.actionRows = rows

                    delegate: FocusScope {
                        id: entry
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: panel.rowHeight + (index === 2 || index === 4 ? ShellStyle.inlineGap : 0)

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: ShellStyle.rowInset
                            anchors.rightMargin: ShellStyle.rowInset
                            anchors.top: parent.top
                            visible: entry.index === 2 || entry.index === 4
                            height: 1
                            color: DesktopTheme.colors.divider
                        }

                        RadioRow {
                            id: actionRow
                            objectName: "sessionAction" + entry.index
                            focus: true
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: panel.rowHeight
                            fontFamily: panel.fontFamily
                            iconFamily: panel.iconFamily
                            glyph: entry.modelData.glyph
                            text: entry.modelData.label
                            enabled: panel.actionAvailable(entry.index)
                            textColor: enabled ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
                            glyphColor: enabled ? DesktopTheme.colors.accent : DesktopTheme.colors.muted
                            trailing: enabled ? "" : qsTr("Indisponível")
                            trailingColor: DesktopTheme.colors.muted
                            trailingPixelSize: ShellStyle.captionSize
                            Accessible.description: trailing
                            selected: activeFocus
                            emphasizeSelection: true
                            onActiveFocusChanged: if (activeFocus) panel.focusedActionIndex = entry.index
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
            id: confirmBox
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            visible: panel.confirming
            spacing: ShellStyle.inlineGap

            Text {
                objectName: "sessionPrompt"
                Layout.fillWidth: true
                text: panel.confirming ? panel.actions[panel.pendingIndex].prompt : ""
                color: DesktopTheme.colors.foreground
                font.family: panel.fontFamily
                font.pixelSize: ShellStyle.titleSize
                wrapMode: Text.Wrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: ShellStyle.inlineGap

                RadioRow {
                    id: cancelButton

                    objectName: "sessionCancel"
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: panel.rowHeight
                    fontFamily: panel.fontFamily
                    text: qsTr("Cancelar")
                    textAlignment: Text.AlignHCenter
                    selected: activeFocus
                    Keys.onRightPressed: if (confirmButton.enabled) confirmButton.forceActiveFocus()
                    Keys.onLeftPressed: panel.finishConfirmation(false)
                    Keys.onReturnPressed: panel.finishConfirmation(false)
                    Keys.onEnterPressed: panel.finishConfirmation(false)
                    onClicked: panel.finishConfirmation(false)
                }

                RadioRow {
                    id: confirmButton
                    objectName: "sessionConfirm"
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: panel.rowHeight
                    fontFamily: panel.fontFamily
                    text: panel.confirming ? panel.actions[panel.pendingIndex].label : ""
                    textAlignment: Text.AlignHCenter
                    enabled: panel.actionAvailable(panel.pendingIndex)
                    textColor: enabled ? DesktopTheme.colors.error : DesktopTheme.colors.muted
                    Keys.onLeftPressed: cancelButton.forceActiveFocus()
                    Keys.onReturnPressed: panel.finishConfirmation(true)
                    Keys.onEnterPressed: panel.finishConfirmation(true)
                    onClicked: panel.finishConfirmation(true)
                }
            }
        }

        Rectangle {
            visible: panel.feedback !== "" || !panel.live
            Layout.fillWidth: true
            implicitHeight: 1
            color: DesktopTheme.colors.divider
        }

        Text {
            id: feedbackLabel

            objectName: "sessionFeedback"
            Layout.fillWidth: true
            text: panel.feedback || (panel.live ? "" : qsTr("Prévia · ações simuladas"))
            visible: text !== ""
            color: panel.feedbackIsError ? DesktopTheme.colors.error : DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: ShellStyle.captionSize
            wrapMode: Text.Wrap
        }
    }
}
