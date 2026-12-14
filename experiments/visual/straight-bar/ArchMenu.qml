pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: menu

    required property string fontFamily
    required property string iconFamily
    property var availableTargets: null
    property bool showPreviewShortcuts: true
    property bool captureMode: false
    property bool extraStatusRoutes: false
    signal openRequested(string target)

    readonly property var packageTargets: ["packages", "aur", "flatpak"]
    readonly property var menuEntries: captureMode ? [
        { title: qsTr("Capturar tela"), glyph: "\uf030", nerd: true, target: "screenshot" },
        { title: qsTr("Gravar tela"), glyph: "\uf03d", nerd: true, target: "record" },
        { title: qsTr("Copiar texto"), glyph: "\uf15c", nerd: true, target: "text" },
        { title: qsTr("Selecionar cor"), glyph: "\uf1fb", nerd: true, target: "color" }
    ] : [
        { title: qsTr("Aplicativos"), glyph: "\uf009", nerd: true, target: "launcher" },
        { title: qsTr("Aparência"), glyph: "\uf1fc", nerd: true, separator: true, children: [
            { title: qsTr("Temas"), glyph: "\ue3f4", target: "themes" },
            { title: qsTr("Papéis de parede"), glyph: "\ue3f4", target: "wallpapers" }
        ] },
        { title: qsTr("Acionar"), glyph: "\uf0e7", nerd: true, children: [
            { title: qsTr("Área de transferência"), glyph: "\ue873", target: "clipboard", shortcut: "F3" },
            { title: qsTr("Emojis"), glyph: "\uea22", target: "emoji", shortcut: "F6" },
            { title: qsTr("Calendário"), glyph: "\ue878", target: "calendar" },
            { title: qsTr("Notificações"), glyph: "\ue7f5", target: "notifications" },
            { title: qsTr("Captura"), glyph: "\ue3f4", target: "capture" }
        ].concat(menu.extraStatusRoutes ? [
            { title: qsTr("Bandeja do sistema"), glyph: "\ue5cc", target: "systemTray" },
            { title: qsTr("IA, agente e assinatura"), glyph: "\ue65f", target: "ai" }
        ] : []) },
        { title: qsTr("Configuração"), glyph: "\uf013", nerd: true, children: [
            { title: "Wi-Fi", glyph: "\ue63e", target: "wifi" },
            { title: "Bluetooth", glyph: "\ue1a7", target: "bluetooth" },
            { title: qsTr("Volume"), glyph: "\ue050", target: "volume" },
            { title: qsTr("Monitores"), glyph: "\uef5b", target: "monitor" },
            { title: qsTr("Monitor de recursos"), glyph: "\uf2db", nerd: true, target: "resources" },
            { title: qsTr("Atalhos de teclado"), glyph: "\ue312", target: "shortcuts" },
            { title: qsTr("Energia e bateria"), glyph: "\ue1a3", target: "energy" }
        ] },
        { title: qsTr("Instalar"), glyph: "\uf090", separator: true, children: [
            { title: qsTr("Pacotes oficiais"), glyph: "\uf090", target: "packages", shortcut: "F8" },
            { title: "AUR", glyph: "\ue873", target: "aur", shortcut: "F9" },
            { title: "Flatpak", glyph: "\ue30c", target: "flatpak", shortcut: "F10" }
        ] },
        { title: qsTr("Remover"), glyph: "\uf1f8", nerd: true, unavailable: true },
        { title: qsTr("Atualizar"), glyph: "\uf053", unavailable: true },
        { title: qsTr("Sistema"), glyph: "\uf8c7", separator: true, children: [
            { title: qsTr("Proteção de tela"), glyph: "\uef5b", target: "screensaver", unavailable: menu.availableTargets === null },
            { title: qsTr("Bloquear"), glyph: "\ue899", target: "lock", unavailable: menu.availableTargets === null },
            { title: qsTr("Suspender"), glyph: "\ue1a3", separator: true, target: "suspend", unavailable: menu.availableTargets === null },
            { title: menu.availableTargets && !menu.availableTargets.includes("hibernate") ? qsTr("Hibernar · sem retomada") : qsTr("Hibernar"), glyph: "\ue1a3", target: "hibernate", unavailable: menu.availableTargets === null },
            { title: qsTr("Sair"), glyph: "\ue9ba", separator: true, target: "logout", unavailable: menu.availableTargets === null },
            { title: qsTr("Reiniciar"), glyph: "\uf053", target: "reboot", unavailable: menu.availableTargets === null },
            { title: qsTr("Desligar"), glyph: "\uf8c7", target: "poweroff", unavailable: menu.availableTargets === null }
        ] }
    ]
    readonly property var rootEntries: menuEntries
    function isAvailable(entry): bool {
        return !entry.unavailable && (!!entry.children || availableTargets === null || availableTargets.includes(entry.target))
    }
    readonly property var entries: groupIndex < 0 ? rootEntries : rootEntries[groupIndex].children
    readonly property int preferredWidth: 308
    readonly property int rowHeight: compact ? 27 : 38
    // Keep the window steady when switching between the root and submenus.
    readonly property int preferredHeight: captureMode ? 52 + 4 * (rowHeight + 2) : 52 + 8 * (rowHeight + 2) + 3 * 7
    property bool compact: (parent?.height ?? 600) < 260
    property int groupIndex: -1

    objectName: "archMenu"
    width: Math.min(preferredWidth, (parent?.width ?? preferredWidth + 16) - 16)
    height: Math.min(preferredHeight, (parent?.height ?? preferredHeight + 16) - 16)
    padding: 12
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        groupIndex = -1
        list.currentIndex = 0
        list.positionViewAtBeginning()
    }
    onOpened: list.forceActiveFocus()

    function openEntry(index: int) {
        const entry = entries[index]
        if (!entry || !isAvailable(entry))
            return
        if (entry.children) {
            groupIndex = index
            list.moveAvailable(-1, 1)
            list.positionViewAtBeginning()
        } else if (!showPreviewShortcuts && packageTargets.includes(entry.target)) {
            openPackageRoute(entry.target)
        } else {
            openRequested(entry.target)
            close()
        }
    }

    function openPackageRoute(target: string) {
        if (availableTargets?.includes(target)) {
            close()
            // Let the exclusive menu surface release the keyboard before opening an installer.
            Qt.callLater(() => menu.openRequested(target))
        }
    }

    Shortcut {
        sequence: "F8"
        enabled: menu.opened && !menu.captureMode && !menu.showPreviewShortcuts
            && menu.availableTargets?.includes("packages") === true
        onActivated: menu.openPackageRoute("packages")
    }

    Shortcut {
        sequence: "F9"
        enabled: menu.opened && !menu.captureMode && !menu.showPreviewShortcuts
            && menu.availableTargets?.includes("aur") === true
        onActivated: menu.openPackageRoute("aur")
    }

    Shortcut {
        sequence: "F10"
        enabled: menu.opened && !menu.captureMode && !menu.showPreviewShortcuts
            && menu.availableTargets?.includes("flatpak") === true
        onActivated: menu.openPackageRoute("flatpak")
    }

    function goBack() {
        const previousGroup = groupIndex
        groupIndex = -1
        list.currentIndex = previousGroup
        list.forceActiveFocus()
    }

    background: PanelFrame {}
    FontLoader {
        id: nerdSymbols
        source: "file:///usr/share/fonts/TTF/SymbolsNerdFontMono-Regular.ttf"
    }

    contentItem: ColumnLayout {
        spacing: 7

        Keys.onEscapePressed: {
            if (menu.groupIndex >= 0)
                menu.goBack()
            else
                menu.close()
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            RadioRow {
                objectName: "archMenuBack"
                visible: menu.groupIndex >= 0
                implicitHeight: 24
                fontFamily: menu.fontFamily
                text: "←"
                Accessible.name: qsTr("Voltar")
                onClicked: menu.goBack()
                Keys.onReturnPressed: menu.goBack()
            }

            Label {
                objectName: "archMenuHeading"
                Layout.fillWidth: true
                text: menu.groupIndex < 0 ? (menu.captureMode ? qsTr("Captura") : qsTr("Ir…")) : menu.rootEntries[menu.groupIndex].title + "…"
                color: DesktopTheme.colors.muted
                font.family: menu.fontFamily
                font.weight: Font.Normal
                font.pixelSize: 13
            }
        }

        ListView {
            id: list

            objectName: "archMenuList"
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: menu.entries
            spacing: 2
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0
            keyNavigationEnabled: false
            Accessible.role: Accessible.List
            Accessible.name: qsTr("Menu MyArchLinux")
            Keys.onReturnPressed: menu.openEntry(currentIndex)
            Keys.onEnterPressed: menu.openEntry(currentIndex)
            Keys.onRightPressed: menu.openEntry(currentIndex)
            Keys.onUpPressed: moveAvailable(currentIndex, -1)
            Keys.onDownPressed: moveAvailable(currentIndex, 1)
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
                    if (event.key === Qt.Key_Home)
                        moveAvailable(-1, 1)
                    else
                        moveAvailable(0, -1)
                    event.accepted = true
                    return
                }
                if (event.text.length !== 1 || event.text.toUpperCase() === event.text.toLowerCase()
                        || (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)))
                    return
                const initial = event.text.toLocaleLowerCase()
                for (let step = 1; step <= count; ++step) {
                    const index = (currentIndex + step + count) % count
                    const entry = menu.entries[index]
                    if (menu.isAvailable(entry) && entry.title.toLocaleLowerCase().startsWith(initial)) {
                        currentIndex = index
                        event.accepted = true
                        return
                    }
                }
            }
            Keys.onLeftPressed: {
                if (menu.groupIndex >= 0)
                    menu.goBack()
                else
                    menu.close()
            }
            ScrollBar.vertical: ScrollBar {}
            onCurrentIndexChanged: Qt.callLater(revealSelection)
            onHeightChanged: Qt.callLater(revealSelection)

            function moveAvailable(from: int, step: int) {
                for (let offset = 1; offset <= count; ++offset) {
                    const candidate = (from + step * offset + count * 2) % count
                    if (menu.isAvailable(menu.entries[candidate])) {
                        currentIndex = candidate
                        return
                    }
                }
            }

            function revealSelection() {
                if (currentIndex >= 0 && visible) {
                    positionViewAtIndex(currentIndex, ListView.Contain)
                }
            }

            delegate: Item {
                id: entryRow
                required property int index
                required property var modelData
                width: list.width
                height: menu.rowHeight + (modelData.separator ? 7 : 0)
                Rectangle {
                    visible: entryRow.modelData.separator === true
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    height: 1
                    color: DesktopTheme.colors.divider
                }
                RadioRow {
                    objectName: "archMenuRow"
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: menu.rowHeight
                    fontFamily: menu.fontFamily
                    iconFamily: entryRow.modelData.nerd ? (nerdSymbols.name || "Symbols Nerd Font Mono") : menu.iconFamily
                    text: entryRow.modelData.title
                    glyph: entryRow.modelData.glyph
                    textPixelSize: 14
                    glyphPixelSize: 19
                    showFocusOutline: false
                    trailing: !menu.isAvailable(entryRow.modelData) ? (entryRow.modelData.unavailable ? qsTr("Em breve") : qsTr("Indisponível"))
                        : entryRow.modelData.children ? "›"
                        : menu.showPreviewShortcuts || menu.packageTargets.includes(entryRow.modelData.target)
                        ? entryRow.modelData.shortcut ?? "" : ""
                    trailingPixelSize: entryRow.modelData.children ? 17 : 11
                    selected: entryRow.ListView.isCurrentItem
                    opacity: menu.isAvailable(entryRow.modelData) ? 1 : 0.5
                    focusPolicy: Qt.NoFocus
                    onClicked: menu.openEntry(entryRow.index)
                }
            }
        }
    }
}
