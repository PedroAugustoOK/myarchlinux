pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

ColumnLayout {
    id: settings

    required property var info
    required property string fontFamily
    required property string iconFamily
    signal requested(string action)
    spacing: ShellStyle.rowGap

    function duration(seconds: int): string {
        if (!seconds) return qsTr("Nunca")
        const minutes = Math.floor(seconds / 60)
        const rest = seconds % 60
        if (!rest && !(minutes % 60)) return (minutes / 60) + " h"
        return (minutes ? minutes + " min" : "") + (rest ? (minutes ? " " : "") + rest + " s" : "")
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        Layout.topMargin: 4
        Layout.bottomMargin: 6
        color: DesktopTheme.colors.divider
    }
    PanelTitle {
        Layout.fillWidth: true
        title: qsTr("Proteção de tela")
        glyph: Icons.screensaver
        fontFamily: settings.fontFamily
        iconFamily: settings.iconFamily
    }

    Text {
        Layout.fillWidth: true
        Layout.bottomMargin: 4
        visible: !!settings.info.awake || !!settings.info.inhibited
        color: DesktopTheme.colors.muted
        font.family: settings.fontFamily
        font.pixelSize: ShellStyle.captionSize
        wrapMode: Text.Wrap
        text: settings.info.awake ? qsTr("Temporizadores pausados · Manter acordado")
            : qsTr("Temporizadores pausados por um aplicativo")
    }

    component Step: ToolButton {
        focusPolicy: Qt.NoFocus
        Layout.preferredWidth: 28
        Layout.preferredHeight: 30
        background: Rectangle {
            radius: ShellStyle.controlRadius
            color: parent.hovered ? DesktopTheme.colors.selected : "transparent"
        }
        contentItem: Text {
            text: parent.text
            color: DesktopTheme.colors.foreground
            opacity: enabled ? 1 : 0.3
            font.pixelSize: 20
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    component Setting: Button {
        id: row
        required property string field
        property bool timer: false
        readonly property var value: settings.info[field] ?? 0
        readonly property int lower: field === "off" ? (settings.info.lock || settings.info.saver || 0)
            : field === "lock" ? (settings.info.saver || 0) : 0
        readonly property int upper: field === "saver" ? (settings.info.lock || settings.info.off || 86401)
            : field === "lock" ? (settings.info.off || 86401) : 86401
        readonly property var choices: field === "lockedHibernate"
            ? [0, 300, 600, 900, 1800, 2700, 3600, 7200, 14400]
            : timer
            ? [0, 30, 60, 90, 120, 150, 180, 240, 300, 450, 600, 900, 1200, 1800, 2700, 3600, 7200, 14400]
                .filter(t => t === 0 || (t > lower && t < upper)) : []
        readonly property int previous: choices.filter(t => t < value).pop() ?? -1
        readonly property int next: choices.find(t => t > value) ?? -1
        function setValue(v: int): void {
            if (v >= 0 && v !== Number(value)) settings.requested("idle:" + field + ":" + v)
        }
        objectName: "idle-" + field
        Layout.fillWidth: true
        implicitHeight: Math.max(34, label.implicitHeight + 8)
        padding: 0
        leftPadding: 8
        Accessible.name: text
        Accessible.description: reading.text
        Accessible.checkable: !timer
        Accessible.checked: !timer && !!value
        Keys.onLeftPressed: event => { if (!event.isAutoRepeat) setValue(timer ? previous : 0) }
        Keys.onRightPressed: event => { if (!event.isAutoRepeat) setValue(timer ? next : 1) }
        Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus()
        Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus()
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
        onClicked: setValue(timer ? next : value ? 0 : 1)
        background: Rectangle {
            color: row.hovered ? DesktopTheme.colors.tile : "transparent"
            border.width: row.activeFocus ? ShellStyle.focusStroke : 0
            border.color: ShellStyle.menuFocusInk
            radius: ShellStyle.controlRadius
        }
        contentItem: RowLayout {
            spacing: 2
            Text {
                id: label
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: row.text
                color: DesktopTheme.colors.foreground
                font.family: settings.fontFamily
                font.pixelSize: 13
                wrapMode: Text.Wrap
            }
            Step {
                visible: row.timer
                enabled: row.previous >= 0
                text: "‹"
                Accessible.name: qsTr("Diminuir · %1").arg(row.text)
                onClicked: row.setValue(row.previous)
            }
            Text {
                id: reading
                Layout.preferredWidth: row.timer ? Math.max(78, implicitWidth) : implicitWidth
                Layout.rightMargin: row.timer ? 0 : 10
                horizontalAlignment: Text.AlignHCenter
                text: row.timer ? settings.duration(row.value) : row.value ? qsTr("Ativado") : qsTr("Desativado")
                color: row.value ? DesktopTheme.colors.accent : DesktopTheme.colors.muted
                font.family: settings.fontFamily
                font.pixelSize: ShellStyle.captionSize
            }
            Step {
                visible: row.timer
                enabled: row.next >= 0
                text: "›"
                Accessible.name: qsTr("Aumentar · %1").arg(row.text)
                onClicked: row.setValue(row.next)
            }
        }
    }

    Setting { field: "saver"; timer: true; text: qsTr("Ativar após") }
    Setting { field: "lock"; timer: true; text: qsTr("Bloquear após") }
    Setting { field: "off"; timer: true; text: qsTr("Apagar telas após") }
    Setting { field: "lockedHibernate"; timer: true; text: qsTr("Hibernar após bloqueio") }
    Text {
        Layout.fillWidth: true
        Layout.leftMargin: 8
        Layout.bottomMargin: 4
        visible: !!settings.info.lockedHibernate
        color: DesktopTheme.colors.muted
        font.family: settings.fontFamily
        font.pixelSize: ShellStyle.captionSize
        wrapMode: Text.Wrap
        text: settings.info.hibernateReason || qsTr("Conta só o tempo ocioso na tela bloqueada.")
    }
    Setting { field: "motion"; text: qsTr("Mover relógio") }
    Setting { field: "battery"; text: qsTr("Exibir bateria"); visible: settings.info.percent !== undefined }

    Button {
        id: preview
        objectName: "idle-preview"
        Layout.fillWidth: true
        Layout.topMargin: 6
        implicitHeight: 36
        text: qsTr("Pré-visualizar")
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
        Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus()
        onClicked: settings.requested("screensaver")
        background: Rectangle {
            color: preview.hovered ? DesktopTheme.colors.selected : DesktopTheme.colors.tile
            radius: ShellStyle.controlRadius
            border.color: ShellStyle.menuFocusInk
            border.width: preview.activeFocus ? ShellStyle.focusStroke : 0
        }
        contentItem: Text {
            text: preview.text
            color: DesktopTheme.colors.foreground
            font.family: settings.fontFamily
            font.pixelSize: ShellStyle.textSize
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }
}
