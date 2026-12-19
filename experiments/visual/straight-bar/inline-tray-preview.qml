import QtQuick
import QtQuick.Controls
import "appearance"

ApplicationWindow {
    id: preview
    visible: true
    width: 850; height: 350
    title: "MyArch · prévia da bandeja"
    color: DesktopTheme.colors.desktop
    property string feedback: "Passe o mouse sobre a seta ou navegue pelo teclado."

    Rectangle {
        id: bar
        x: 10; y: 10; width: parent.width - 20; height: 34
        color: DesktopTheme.colors.bar
        Text {
            anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter
            text: "◈   1   2   3"; color: DesktopTheme.colors.barText
            font.family: ShellStyle.monoFamily; font.pixelSize: 13
        }
        Text {
            anchors.centerIn: parent
            text: "23:27"; color: DesktopTheme.colors.barText
            font.family: ShellStyle.monoFamily; font.pixelSize: 13
        }
        Text {
            id: status
            anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
            text: "◌    ◇    ▰"; color: DesktopTheme.colors.barText
            font.family: ShellStyle.monoFamily; font.pixelSize: 13
        }
        InlineTray {
            id: tray
            anchors.right: status.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            maximumWidth: Math.max(cellWidth, Math.min(180, bar.width / 3))
            menuOpen: menu.opened
            items: [
                { id: "sync", title: "Sincronização", glyph: "↻", hasMenu: true, onlyMenu: false },
                { id: "notes", title: "Notas", glyph: "▣", hasMenu: true, onlyMenu: false },
                { id: "utility", title: "Utilitário", glyph: "◆", hasMenu: true, onlyMenu: true },
                { id: "music", title: "Música", glyph: "♪", hasMenu: false, onlyMenu: false }
            ]
            onActivateRequested: item => preview.feedback = "Ação principal simulada: " + item.title
            onMenuRequested: (item, anchor) => {
                preview.feedback = "Menu simulado: " + item.title
                const point = anchor.mapToItem(preview.contentItem, 0, anchor.height)
                menu.x = Math.max(4, Math.min(preview.width - menu.width - 4, point.x))
                menu.y = point.y
                menu.open()
            }
        }
    }
    Popup {
        id: menu
        width: 210; height: 75
        padding: 12
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: DesktopTheme.colors.frame; border.color: DesktopTheme.colors.accent; radius: ShellStyle.controlRadius }
        contentItem: Text {
            text: "Menu do aplicativo\n(opções simuladas)"
            color: DesktopTheme.colors.foreground
            font.family: ShellStyle.monoFamily; font.pixelSize: 12
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter; anchors.verticalCenter: parent.verticalCenter
        text: preview.feedback
        color: DesktopTheme.colors.foreground
        font.family: ShellStyle.monoFamily; font.pixelSize: 13
    }
    footer: ToolBar {
        Row {
            anchors.centerIn: parent; spacing: 6
            Repeater {
                model: ["lula-light", "lula-dark", "oraculo-light", "oraculo-dark", "veredas-light", "veredas-dark"]
                Button {
                    required property string modelData
                    text: modelData
                    onClicked: DesktopTheme.current = modelData
                }
            }
        }
    }
}
