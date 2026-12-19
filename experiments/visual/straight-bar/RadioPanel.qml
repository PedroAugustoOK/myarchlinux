pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    required property string title
    required property string radioName
    required property string glyph
    required property string disabledGlyph
    required property string disabledMessage
    required property Component body
    property Component footer
    readonly property bool hasFooter: radioEnabled && !showBack && footer !== null
    property real heightBudget: parent ? parent.height - y : 0
    readonly property int layoutGap: footer && heightBudget < 210 ? ShellStyle.inlineGap : ShellStyle.sectionGap
    property string subtitle
    property int titleLineLimit: 1
    property bool radioEnabled: true
    property bool radioWritable: true
    property bool showBack: false
    property string statusMessage
    signal backRequested()
    signal powerRequested(bool enabled)
    property string disabledTitle: title + " desativado"
    readonly property int preferredWidth: 320
    readonly property int panelHeight: Math.min(560, Math.max(172,
        Math.ceil(padding * 2 + header.implicitHeight + layoutGap + scroll.bodyHeight
                  + (hasFooter ? footerLoader.contentHeight + layoutGap : 0)
                  + (status.visible ? status.implicitHeight + layoutGap : 0))))
    readonly property color raised: DesktopTheme.colors.raised
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color muted: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent

    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.max(0, Math.min(panelHeight, heightBudget - 8))
    padding: width < 300 ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    closePolicy: Popup.CloseOnEscape

    function resetScroll() {
        scroll.resetScroll()
    }

    function focusHeader() {
        if (backButton.visible)
            backButton.forceActiveFocus()
        else if (radioSwitch.enabled)
            radioSwitch.forceActiveFocus()
        else
            panel.contentItem.forceActiveFocus()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.layoutGap

        RowLayout {
            id: header
            spacing: ShellStyle.inlineGap

            RadioRow {
                id: backButton

                objectName: panel.objectName + "Back"
                Layout.preferredWidth: 32
                visible: panel.showBack
                text: "←"
                Accessible.name: qsTr("Voltar")
                fontFamily: panel.fontFamily
                onClicked: panel.backRequested()
                Keys.onReturnPressed: click()
                Keys.onEnterPressed: click()
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: ShellStyle.rowGap

                PanelTitle {
                    Layout.fillWidth: true
                    objectName: panel.objectName + "Title"
                    title: panel.title
                    lineLimit: panel.titleLineLimit
                    glyph: panel.showBack ? "" : panel.glyph
                    fontFamily: panel.fontFamily
                    iconFamily: panel.iconFamily
                }

                Text {
                    Layout.fillWidth: true
                    Layout.leftMargin: panel.showBack ? 0 : ShellStyle.iconColumn + ShellStyle.inlineGap
                    text: panel.subtitle
                    textFormat: Text.PlainText
                    visible: text !== ""
                    color: panel.muted
                    font.family: panel.fontFamily
                    font.pixelSize: ShellStyle.captionSize
                    elide: Text.ElideRight
                }
            }

            Switch {
                id: radioSwitch

                objectName: panel.objectName + "Toggle"
                visible: !panel.showBack
                checked: panel.radioEnabled
                enabled: panel.radioWritable
                opacity: enabled ? 1 : 0.6
                Accessible.name: panel.radioName
                onToggled: {
                    panel.powerRequested(checked)
                    // The backend remains authoritative even when a request fails.
                    checked = Qt.binding(() => panel.radioEnabled)
                }

                indicator: Rectangle {
                    implicitWidth: 38
                    implicitHeight: 20
                    radius: Math.min(height / 2, 2 * ShellStyle.controlRadius)
                    y: (radioSwitch.height - height) / 2
                    color: radioSwitch.checked ? panel.accent : panel.raised
                    border.color: radioSwitch.checked ? panel.foreground : panel.accent
                    border.width: radioSwitch.activeFocus ? 2 : 0

                    Rectangle {
                        objectName: "radioSwitchThumb"
                        x: radioSwitch.checked ? parent.width - width - 4 : 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: 12
                        height: width
                        radius: Math.min(height / 2, ShellStyle.controlRadius)
                        color: radioSwitch.checked ? DesktopTheme.colors.frame : DesktopTheme.colors.muted
                    }
                }
            }
        }

        PanelScroll {
            id: scroll

            objectName: panel.objectName + "Scroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealFocus: panel.opened
            revealLargeItemFromTop: panel.footer !== null
            body: panel.radioEnabled ? panel.body : disabledBody
        }

        Loader {
            id: footerLoader
            readonly property Item footerItem: item as Item
            readonly property real contentHeight: footerItem?.implicitHeight ?? 0
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            visible: panel.hasFooter
            active: panel.footer !== null
            sourceComponent: panel.footer
        }

        Text {
            id: status
            Layout.fillWidth: true
            visible: panel.statusMessage !== ""
            text: panel.statusMessage
            textFormat: Text.PlainText
            color: panel.muted
            font.family: panel.fontFamily
            font.pixelSize: ShellStyle.captionSize
            wrapMode: Text.Wrap
        }
    }

    Component {
        id: disabledBody

        Item {
            implicitHeight: 106
            objectName: panel.objectName + "Disabled"

            Column {
                anchors.centerIn: parent
                width: parent.width
                spacing: 6

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: panel.disabledGlyph
                    color: panel.accent
                    font.family: panel.iconFamily
                    font.pixelSize: 27
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: panel.disabledTitle
                    color: panel.foreground
                    font.family: panel.fontFamily
                    font.pixelSize: 13
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: panel.disabledMessage
                    color: panel.muted
                    font.family: panel.fontFamily
                    font.pixelSize: 11
                }
            }
        }
    }
}
