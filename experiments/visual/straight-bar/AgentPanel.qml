pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    property bool allowExample: false
    property string actionFeedback
    readonly property string codexDirectory: "~/Documents/IAs/Codex"
    readonly property bool showingExample: allowExample && exampleButton.checked
    readonly property int preferredHeight: Math.ceil(contentItem.implicitHeight + padding * 2)
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property var sampleUsage: [
        { title: qsTr("Janela de 5 h"), used: 42, reset: qsTr("Renova em 2 h 18 min") },
        { title: qsTr("Janela semanal"), used: 78, reset: qsTr("Renova em 3 dias") }
    ]

    objectName: "agentPanel"
    width: Math.min(384, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: 12
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: actionFeedback = ""
    onOpened: {
        scroll.resetScroll()
        startButton.forceActiveFocus()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "\ue65f"
                color: panel.accent
                font.family: panel.iconFamily
                font.pixelSize: 21
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("IA")
                color: panel.foreground
                font.family: panel.fontFamily
                font.weight: Font.Medium
                font.pixelSize: 19
            }

            AgentAction {
                id: startButton

                objectName: "agentStartCodex"
                label: qsTr("Iniciar Codex")
                glyph: "\ue037"
                onClicked: panel.actionFeedback = qsTr("Início simulado em %1").arg(panel.codexDirectory)
            }

            AgentAction {
                objectName: "agentEditInstructions"
                label: qsTr("Editar AGENTS.md")
                glyph: "\uf097"
                onClicked: panel.actionFeedback = qsTr("Edição simulada de %1/AGENTS.md").arg(panel.codexDirectory)
            }
        }

        PanelScroll {
            id: scroll

            objectName: "agentScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: scroll.bodyHeight
            revealFocus: panel.opened
            activeFocusOnTab: true
            Accessible.name: qsTr("Agente e assinatura")
            Keys.onUpPressed: scroll.scrollBy(-42)
            Keys.onDownPressed: scroll.scrollBy(42)

            background: Rectangle {
                color: "transparent"
                border.color: panel.accent
                border.width: scroll.activeFocus ? 2 : 0
                z: 1
            }

            body: ColumnLayout {
                spacing: 6

                StatusCard {
                    objectName: "agentStatus"
                    title: qsTr("Agente")
                    status: panel.showingExample ? qsTr("Codex Demo") : qsTr("Sem agente conectado")
                    badge: panel.showingExample ? qsTr("Em execução") : ""
                }

                StatusCard {
                    objectName: "subscriptionStatus"
                    title: qsTr("Assinatura")
                    status: panel.showingExample ? qsTr("Plano Demo") : qsTr("Sem conta vinculada")
                }

                Rectangle {
                    objectName: "agentUsage"
                    Layout.fillWidth: true
                    implicitHeight: limits.implicitHeight + 18
                    visible: panel.showingExample
                    color: "transparent"

                    ColumnLayout {
                        id: limits

                        anchors.fill: parent
                        anchors.margins: 9
                        spacing: 9

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("Uso do plano")
                            color: panel.foreground
                            font.family: panel.fontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }

                        Repeater {
                            model: panel.sampleUsage

                            ColumnLayout {
                                id: limit

                                required property int index
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: 4

                                RowLayout {
                                    Layout.fillWidth: true

                                    StatusText {
                                        Layout.fillWidth: true
                                        text: limit.modelData.title
                                        color: panel.foreground
                                    }

                                    StatusText {
                                        text: qsTr("%1% usado").arg(limit.modelData.used)
                                    }
                                }

                                ProgressBar {
                                    id: progress

                                    objectName: "agentUsage-" + limit.index
                                    Layout.fillWidth: true
                                    implicitHeight: 5
                                    to: 100
                                    value: limit.modelData.used
                                    Accessible.name: limit.modelData.title

                                    background: Rectangle {
                                        color: DesktopTheme.colors.border
                                    }

                                    contentItem: Item {
                                        Rectangle {
                                            width: parent.width * progress.position
                                            height: parent.height
                                            color: panel.accent
                                        }
                                    }
                                }

                                StatusText {
                                    text: limit.modelData.reset
                                    font.pixelSize: 11
                                }
                            }
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            StatusText {
                objectName: "agentActionFeedback"
                Layout.fillWidth: true
                text: panel.actionFeedback || panel.codexDirectory
                wrapMode: Text.Wrap
                elide: Text.ElideNone
                font.pixelSize: 11
            }

            RadioRow {
                id: exampleButton

                objectName: "agentExample"
                visible: panel.allowExample
                text: checked ? qsTr("Exemplo ativo") : qsTr("Exemplo")
                Accessible.name: qsTr("Exibir dados de exemplo")
                checkable: true
                selected: checked
                fill: "transparent"
                fontFamily: panel.fontFamily
                onClicked: scroll.resetScroll()
            }
        }
    }

    component AgentAction: Button {
        id: action

        required property string label
        required property string glyph

        implicitWidth: 32
        implicitHeight: 32
        padding: 0
        Accessible.name: label
        ToolTip.visible: hovered
        ToolTip.delay: 450
        ToolTip.text: label

        background: Rectangle {
            color: action.hovered || action.down ? DesktopTheme.colors.raised : "transparent"
            border.color: panel.accent
            border.width: action.activeFocus ? 2 : 0
        }

        contentItem: Text {
            text: action.glyph
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: panel.accent
            font.family: panel.iconFamily
            font.pixelSize: 20
        }
    }

    component StatusText: Text {
        color: panel.secondary
        font.family: panel.fontFamily
        font.pixelSize: 12
        elide: Text.ElideRight
    }

    component StatusCard: Rectangle {
        id: card

        required property string title
        required property string status
        property string badge

        Layout.fillWidth: true
        implicitHeight: textRows.implicitHeight + 14
        color: "transparent"

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: DesktopTheme.colors.divider
        }

        ColumnLayout {
            id: textRows

            anchors.fill: parent
            anchors.leftMargin: 9
            anchors.rightMargin: 9
            anchors.topMargin: 7
            anchors.bottomMargin: 7
            spacing: 2

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: card.title
                    color: panel.foreground
                    font.family: panel.fontFamily
                    font.weight: Font.Medium
                    font.pixelSize: 13
                }

                StatusText {
                    visible: card.badge !== ""
                    text: card.badge
                    color: DesktopTheme.colors.success
                }
            }

            StatusText {
                Layout.fillWidth: true
                text: card.status
            }
        }
    }
}
