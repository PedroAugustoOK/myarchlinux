pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"
import "ShellIcons.js" as Icons

Popup {
    id: menu

    required property string fontFamily
    required property string iconFamily
    property var availableTargets: null
    property bool showPreviewShortcuts: true
    property bool captureMode: false
    property bool allowCornerStyle: false
    property bool cornerStyleBusy: false
    property string cornerStyleError: ""
    property bool allowAnimationControl: false
    property bool animationsBusy: false
    property string animationsError: ""
    property var defaultApps: null
    property bool defaultAppsBusy: false
    property string defaultAppsError: ""
    signal openRequested(string target, string packageTarget)
    signal cornerStyleRequested(string style)
    signal animationsRequested(bool enabled)
    signal defaultAppsRequested()
    signal defaultAppRequested(string role, string desktopId)

    readonly property var packageTargets: ["packages", "aur", "flatpak", "removePackages", "removeFlatpaks", "update"]
    readonly property bool roundedCorners: DesktopTheme.windowRadius > 0
    readonly property var menuEntries: captureMode ? [
        { title: qsTr("Capturar tela"), detail: qsTr("Selecionar e editar uma imagem"), glyph: Icons.screenshot, target: "screenshot" },
        { title: qsTr("Gravar tela"), detail: qsTr("Escolher o áudio e a região"), glyph: Icons.record, target: "record" },
        { title: qsTr("Copiar texto"), detail: qsTr("Reconhecer texto na tela"), glyph: Icons.scanText, target: "text" },
        { title: qsTr("Selecionar cor"), detail: qsTr("Copiar o código hexadecimal"), glyph: Icons.colorPicker, target: "color" }
    ] : [
        { title: qsTr("Aplicativos"), glyph: Icons.apps, target: "launcher" },
        { title: qsTr("Aparência"), glyph: Icons.palette, separator: true, children: [
            { title: qsTr("Temas"), glyph: Icons.theme, target: "themes" },
            { title: qsTr("Papéis de parede"), glyph: Icons.wallpaper, target: "wallpapers" },
            ...(menu.allowAnimationControl ? [{ title: qsTr("Animações"), glyph: Icons.palette, target: "animations" }] : []),
            ...(menu.allowCornerStyle ? [{ title: qsTr("Cantos"), glyph: Icons.palette, target: "cornerStyle" }] : [])
        ] },
        { title: qsTr("Acionar"), glyph: Icons.actions, children: [
            { title: qsTr("Área de transferência"), glyph: Icons.clipboard, target: "clipboard", shortcut: "F3" },
            { title: qsTr("Emojis"), glyph: Icons.emoji, target: "emoji", shortcut: "F6" },
            { title: qsTr("Calendário"), glyph: Icons.calendar, target: "calendar" },
            { title: qsTr("Notificações"), glyph: Icons.notifications, target: "notifications" },
            { title: qsTr("Captura"), glyph: Icons.capture, target: "capture" }
        ] },
        { title: qsTr("Configuração"), glyph: Icons.settings, children: [
            { title: qsTr("Monitor de recursos"), glyph: Icons.resources, target: "resources" },
            { title: "Wi-Fi", glyph: Icons.wifi, target: "wifi" },
            { title: "Bluetooth", glyph: Icons.bluetooth, target: "bluetooth" },
            { title: qsTr("Volume"), glyph: Icons.volume, target: "volume" },
            { title: qsTr("Monitores"), glyph: Icons.monitor, target: "monitor" },
            { title: qsTr("Energia e bateria"), glyph: Icons.battery, target: "energy" },
            ...(menu.defaultApps === null ? [] : [
                { title: qsTr("Aplicativos padrão"), glyph: Icons.apps, defaultAppsGroup: true, children: [
                    defaultAppGroup(qsTr("Navegador"), Icons.publicWeb, "browser"),
                    defaultAppGroup(qsTr("Editor de texto"), Icons.document, "editor"),
                    defaultAppGroup(qsTr("Gerenciador de arquivos"), Icons.folder, "files"),
                    defaultAppGroup(qsTr("Música"), Icons.volume, "music"),
                    defaultAppGroup(qsTr("Terminal"), Icons.terminal, "terminal")
                ] }
            ]),
            { title: qsTr("Atalhos de teclado"), glyph: Icons.shortcuts, separator: true, target: "shortcuts" }
        ] },
        { title: qsTr("Instalar"), glyph: Icons.install, separator: true, children: [
            { title: qsTr("Navegadores"), glyph: Icons.publicWeb, children: [
                packageEntry("Chromium", Icons.publicWeb, "extra/chromium"),
                packageEntry("Firefox", Icons.publicWeb, "extra/firefox"),
                packageEntry("Brave", Icons.publicWeb, "aur/brave-bin"),
                packageEntry("Google Chrome", Icons.publicWeb, "aur/google-chrome"),
                packageEntry("Helium", Icons.publicWeb, "aur/helium-browser-bin")
            ] },
            { title: qsTr("Editores de texto"), glyph: Icons.document, children: [
                packageEntry("Visual Studio Code", Icons.document, "aur/visual-studio-code-bin"),
                packageEntry("VSCodium", Icons.document, "aur/vscodium-bin"),
                packageEntry("Neovim", Icons.terminal, "extra/neovim"),
                packageEntry("Zed", Icons.document, "extra/zed"),
                packageEntry("Code - OSS", Icons.document, "extra/code"),
                packageEntry("Helix", Icons.terminal, "extra/helix")
            ] },
            { title: qsTr("Pacotes oficiais"), glyph: Icons.packageBox, target: "packages", shortcut: "F8" },
            { title: "AUR", glyph: Icons.aur, target: "aur", shortcut: "F9" },
            { title: "Flatpak", glyph: Icons.flatpak, target: "flatpak", shortcut: "F10" }
        ] },
        { title: qsTr("Remover"), glyph: Icons.remove, children: [
            { title: qsTr("Pacotes (Arch e AUR)"), glyph: Icons.packageBox, target: "removePackages" },
            { title: qsTr("Flatpaks"), glyph: Icons.packageBox, target: "removeFlatpaks" }
        ] },
        { title: qsTr("Atualizar"), glyph: Icons.update, target: "update" },
        { title: qsTr("Sistema"), glyph: Icons.system, separator: true, children: [
            { title: qsTr("Proteção de tela"), glyph: Icons.screensaver, target: "screensaver", unavailable: menu.availableTargets === null },
            { title: qsTr("Bloquear"), glyph: Icons.lock, target: "lock", unavailable: menu.availableTargets === null },
            { title: qsTr("Suspender"), glyph: Icons.suspend, separator: true, target: "suspend", unavailable: menu.availableTargets === null },
            { title: qsTr("Hibernar"), glyph: Icons.hibernate, target: "hibernate", unavailable: menu.availableTargets === null },
            { title: qsTr("Sair"), glyph: Icons.logout, separator: true, target: "logout", unavailable: menu.availableTargets === null },
            { title: qsTr("Reiniciar"), glyph: Icons.reboot, target: "reboot", unavailable: menu.availableTargets === null },
            { title: qsTr("Desligar"), glyph: Icons.poweroff, target: "poweroff", unavailable: menu.availableTargets === null }
        ] }
    ]
    readonly property var rootEntries: menuEntries

    function packageEntry(title: string, glyph: string, packageTarget: string): var {
        const aur = packageTarget.startsWith("aur/")
        return { title, glyph, packageTarget, target: aur ? "aur" : "packages", sourceLabel: aur ? "AUR" : qsTr("Oficial") }
    }

    function defaultAppGroup(title: string, glyph: string, role: string): var {
        const preference = defaultApps?.[role]
        const names = preference?.options ?? []
        const options = names.map(option => ({
            title: names.some(other => other.id !== option.id && other.name === option.name)
                ? option.name + " (" + option.id.replace(/\.desktop$/, "") + ")" : option.name,
            glyph, appRole: role, desktopId: option.id, applied: option.id === preference.selected
        }))
        if (preference?.override)
            options.push({ title: qsTr("Usar padrão do sistema"), glyph, appRole: role, desktopId: "" })
        if (!options.length && !defaultAppsBusy)
            options.push({ title: qsTr("Nenhum aplicativo disponível"), glyph, unavailable: true })
        return { title, glyph, defaultAppRole: role, children: options }
    }

    function focusDefaultApp() {
        if (!opened || searching || !currentGroup?.defaultAppRole)
            return
        const index = entries.findIndex(entry => entry.applied)
        if (index >= 0)
            list.currentIndex = index
        else
            list.moveAvailable(-1, 1)
    }

    function isAvailable(entry): bool {
        return !!entry && !entry.unavailable && !(entry.target === "animations" && animationsBusy)
            && !(entry.target === "cornerStyle" && cornerStyleBusy)
            && !(entry.appRole && defaultAppsBusy)
            && (!!entry.children || !!entry.appRole || (entry.target === "cornerStyle" && allowCornerStyle)
                || (entry.target === "animations" && allowAnimationControl)
                || availableTargets === null || availableTargets.includes(entry.target))
    }
    function normalize(text: string): string {
        return text.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLocaleLowerCase()
    }

    function searchEntries(text: string): var {
        const query = normalize(text).trim().replace(/\s+/g, " ")
        if (!query)
            return []
        const terms = query.split(" ")
        const matches = []
        function visit(entries, parentPath, parents) {
            for (let index = 0; index < entries.length; ++index) {
                const entry = entries[index]
                if (!entry.children && !entry.target && !entry.appRole)
                    continue
                const path = [...parentPath, index]
                const title = normalize(entry.title)
                const detail = parents.join(" › ")
                const keywords = normalize([entry.title, detail, entry.packageTarget ?? ""].join(" "))
                if (terms.every(term => keywords.includes(term))) {
                    const rank = title === query ? 0 : title.startsWith(query) ? 1 : title.includes(query) ? 2 : 3
                    const titleMatches = terms.filter(term => title.includes(term)).length
                    matches.push(Object.assign({}, entry, {
                        searchPath: path, detail, separator: false, rank, titleMatches, order: matches.length
                    }))
                }
                if (entry.children)
                    visit(entry.children, path, [...parents, entry.title])
            }
        }
        visit(rootEntries, [], [])
        return matches.sort((a, b) => a.rank - b.rank || b.titleMatches - a.titleMatches || a.order - b.order)
    }

    readonly property var currentGroup: groupPath.reduce((parent, index) =>
        (parent ? parent.children : rootEntries)[index], null)
    readonly property bool searching: !captureMode && search.length > 0
    readonly property var entries: searching ? searchEntries(search.text) : currentGroup?.children ?? rootEntries
    readonly property int groupIndex: groupPath.length ? groupPath[groupPath.length - 1] : -1
    readonly property int preferredWidth: 320
    readonly property bool compactCapture: captureMode && compact
    readonly property int rowHeight: captureMode ? (compact ? 38 : 46)
        : compact ? ShellStyle.compactMenuRowHeight : ShellStyle.menuRowHeight
    readonly property int groupGap: ShellStyle.inlineGap
    readonly property int headingHeight: compactCapture ? 26 : ShellStyle.headingHeight
    readonly property int headingGap: compactCapture ? 4 : ShellStyle.inlineGap
    readonly property int rowGap: compactCapture ? 1 : ShellStyle.rowGap
    // Keep the window steady when switching between the root and submenus.
    readonly property int preferredHeight: 2 * padding + headingHeight + headingGap
        + rootEntries.length * rowHeight + (rootEntries.length - 1) * rowGap
        + rootEntries.filter(entry => entry.separator).length * groupGap
    property bool compact: (parent?.height ?? 600) < 260
    property var groupPath: []
    property int indexBeforeSearch: -1

    objectName: "archMenu"
    width: Math.min(preferredWidth, (parent?.width ?? preferredWidth + 16) - 16)
    height: Math.min(preferredHeight, (parent?.height ?? preferredHeight + 16) - 16)
    padding: compactCapture ? 9
        : compact || captureMode || width < preferredWidth ? ShellStyle.compactInset : ShellStyle.panelInset
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        search.clear()
        groupPath = []
        list.moveAvailable(-1, 1)
        list.positionViewAtBeginning()
    }
    onOpened: list.forceActiveFocus()
    onClosed: search.clear()
    onSearchingChanged: {
        if (searching || !opened)
            return
        list.forceActiveFocus()
        const previousPath = groupPath
        Qt.callLater(() => {
            if (menu.searching || !menu.opened || menu.groupPath !== previousPath)
                return
            if (menu.isAvailable(menu.entries[menu.indexBeforeSearch]))
                list.currentIndex = menu.indexBeforeSearch
            else
                list.moveAvailable(-1, 1)
        })
    }
    onDefaultAppsChanged: Qt.callLater(focusDefaultApp)
    onDefaultAppsBusyChanged: if (!defaultAppsBusy) Qt.callLater(focusDefaultApp)
    onAvailableTargetsChanged: {
        if (opened && !isAvailable(entries[list.currentIndex]))
            list.moveAvailable(list.currentIndex, 1)
    }

    function openEntry(index: int) {
        const entry = entries[index]
        if (!entry || !isAvailable(entry))
            return
        if (entry.children) {
            const loadDefaultApps = entry.defaultAppsGroup || (searching && entry.defaultAppRole)
            const path = searching ? entry.searchPath : [...groupPath, index]
            search.clear()
            groupPath = path
            list.moveAvailable(-1, 1)
            list.positionViewAtBeginning()
            list.forceActiveFocus()
            if (loadDefaultApps)
                defaultAppsRequested()
            if (entry.defaultAppRole)
                Qt.callLater(focusDefaultApp)
        } else if (entry.appRole) {
            defaultAppRequested(entry.appRole, entry.desktopId)
        } else if (entry.target === "cornerStyle") {
            list.currentIndex = index
            list.forceActiveFocus()
            cornerStyleRequested(roundedCorners ? "sharp" : "rounded")
        } else if (entry.target === "animations") {
            list.currentIndex = index
            list.forceActiveFocus()
            animationsRequested(!ShellStyle.animationsEnabled)
        } else if (captureMode) {
            close()
            Qt.callLater(() => menu.openRequested(entry.target, ""))
        } else if (entry.packageTarget || (!showPreviewShortcuts && packageTargets.includes(entry.target))) {
            openPackageRoute(entry.target, entry.packageTarget ?? "")
        } else {
            openRequested(entry.target, "")
            close()
        }
    }

    function openPackageRoute(target: string, packageTarget: string) {
        if (availableTargets === null || availableTargets.includes(target)) {
            close()
            // Let the exclusive menu surface release the keyboard before opening an installer.
            Qt.callLater(() => menu.openRequested(target, packageTarget))
        }
    }

    Shortcut {
        sequence: "F8"
        enabled: menu.opened && !menu.captureMode && !menu.showPreviewShortcuts
            && menu.availableTargets?.includes("packages") === true
        onActivated: menu.openPackageRoute("packages", "")
    }

    Shortcut {
        sequence: "F9"
        enabled: menu.opened && !menu.captureMode && !menu.showPreviewShortcuts
            && menu.availableTargets?.includes("aur") === true
        onActivated: menu.openPackageRoute("aur", "")
    }

    Shortcut {
        sequence: "F10"
        enabled: menu.opened && !menu.captureMode && !menu.showPreviewShortcuts
            && menu.availableTargets?.includes("flatpak") === true
        onActivated: menu.openPackageRoute("flatpak", "")
    }

    function goBack() {
        const previousGroup = groupIndex
        groupPath = groupPath.slice(0, -1)
        list.currentIndex = previousGroup
        list.forceActiveFocus()
    }

    function startTyping(text: string) {
        if (!searching)
            indexBeforeSearch = list.currentIndex
        search.text += text
        search.cursorPosition = search.length
        search.forceActiveFocus()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: menu.headingGap

        Keys.onEscapePressed: {
            if (menu.searching)
                search.clear()
            else if (menu.groupIndex >= 0)
                menu.goBack()
            else
                menu.close()
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: ShellStyle.inlineGap

            RadioRow {
                objectName: "archMenuBack"
                visible: !menu.searching && menu.groupIndex >= 0
                Layout.preferredWidth: ShellStyle.headingHeight
                Layout.preferredHeight: ShellStyle.headingHeight
                padding: 0
                textAlignment: Text.AlignHCenter
                fontFamily: menu.fontFamily
                text: "←"
                Accessible.name: qsTr("Voltar")
                onClicked: menu.goBack()
                Keys.onReturnPressed: menu.goBack()
                Keys.onEnterPressed: menu.goBack()
            }

            PanelTitle {
                objectName: "archMenuHeading"
                visible: !menu.searching
                Layout.fillWidth: true
                implicitHeight: menu.headingHeight
                title: menu.currentGroup?.title ?? (menu.captureMode ? qsTr("Captura") : "MyArch")
                glyph: menu.captureMode ? Icons.capture : ""
                fontFamily: menu.fontFamily
                iconFamily: menu.iconFamily
            }

            PanelSearch {
                id: search
                objectName: "archMenuSearch"
                visible: menu.searching
                Layout.fillWidth: true
                Layout.preferredHeight: menu.headingHeight
                filled: true
                framed: true
                selectByMouse: true
                placeholderText: qsTr("Buscar no menu")
                selectionColor: DesktopTheme.colors.selected
                selectedTextColor: DesktopTheme.colors.foreground
                textFamily: menu.fontFamily
                iconFamily: menu.iconFamily
                onTextChanged: {
                    if (menu.searching) {
                        list.forceLayout()
                        list.moveAvailable(-1, 1)
                        list.positionViewAtBeginning()
                    }
                }
                Keys.onUpPressed: list.moveAvailable(list.currentIndex, -1)
                Keys.onDownPressed: list.moveAvailable(list.currentIndex, 1)
                Keys.onEscapePressed: clear()
                onAccepted: menu.openEntry(list.currentIndex)
            }
        }

        Text {
            Layout.fillWidth: true
            visible: !menu.searching && Boolean((menu.currentGroup?.defaultAppsGroup || menu.currentGroup?.defaultAppRole) && text)
            text: menu.defaultAppsBusy ? qsTr("Consultando aplicativos…") : menu.defaultAppsError
            wrapMode: Text.Wrap
            color: menu.defaultAppsError ? DesktopTheme.colors.error : DesktopTheme.colors.muted
            font.family: menu.fontFamily
            font.pixelSize: ShellStyle.captionSize
            textFormat: Text.PlainText
        }

        Text {
            objectName: "archMenuSearchEmpty"
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: menu.searching && menu.entries.length === 0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Nenhum resultado")
            color: DesktopTheme.colors.muted
            font.family: menu.fontFamily
            font.pixelSize: ShellStyle.textSize
        }

        ListView {
            id: list

            objectName: "archMenuList"
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !menu.searching || menu.entries.length > 0
            model: menu.entries
            spacing: menu.rowGap
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0
            keyNavigationEnabled: false
            Accessible.role: Accessible.List
            Accessible.name: menu.captureMode ? qsTr("Ações de captura") : qsTr("Menu MyArchLinux")
            Keys.onReturnPressed: menu.openEntry(currentIndex)
            Keys.onEnterPressed: menu.openEntry(currentIndex)
            Keys.onRightPressed: menu.openEntry(currentIndex)
            Keys.onSpacePressed: menu.openEntry(currentIndex)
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
                if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                    return
                if (!menu.captureMode && /[^\s\u0000-\u001f\u007f-\u009f]/.test(event.text)) {
                    menu.startTyping(event.text)
                    event.accepted = true
                    return
                }
                if (!menu.captureMode || event.text.length !== 1 || event.text.toUpperCase() === event.text.toLowerCase())
                    return
                const initial = menu.normalize(event.text).charAt(0)
                for (let step = 1; step <= count; ++step) {
                    const index = (currentIndex + step + count) % count
                    const entry = menu.entries[index]
                    if (menu.isAvailable(entry) && menu.normalize(entry.title).charAt(0) === initial) {
                        currentIndex = index
                        event.accepted = true
                        return
                    }
                }
            }
            Keys.onLeftPressed: {
                if (menu.searching)
                    search.clear()
                else if (menu.groupIndex >= 0)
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
                currentIndex = -1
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
                readonly property bool available: menu.isAvailable(modelData)
                readonly property int contentHeight: menu.searching && modelData.detail
                    ? Math.max(menu.rowHeight, Math.ceil(itemButton.contentItem.implicitHeight)
                        + itemButton.topPadding + itemButton.bottomPadding) : menu.rowHeight
                width: list.width
                height: contentHeight + (modelData.separator ? menu.groupGap : 0)
                Rectangle {
                    visible: entryRow.modelData.separator === true
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: ShellStyle.rowInset
                    anchors.rightMargin: ShellStyle.rowInset
                    height: 1
                    color: DesktopTheme.colors.divider
                }
                RadioRow {
                    id: itemButton
                    objectName: "archMenuRow"
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: entryRow.contentHeight
                    topPadding: menu.compactCapture ? 2 : 4
                    bottomPadding: topPadding
                    fontFamily: menu.fontFamily
                    iconFamily: menu.iconFamily
                    text: entryRow.modelData.title
                    detail: entryRow.modelData.detail ?? ""
                    glyph: entryRow.modelData.glyph
                    enabled: entryRow.available
                    selected: entryRow.modelData.applied ?? false
                    textColor: enabled ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
                    glyphColor: enabled ? DesktopTheme.colors.accent : DesktopTheme.colors.muted
                    trailingColor: enabled && entryRow.modelData.children ? DesktopTheme.colors.accent
                        : outlineFocused ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
                    trailing: entryRow.modelData.target === "animations"
                        ? (menu.animationsBusy ? qsTr("Aplicando…") : menu.animationsError ? qsTr("Falhou")
                           : ShellStyle.animationsEnabled ? qsTr("Ativadas") : qsTr("Desativadas"))
                        : entryRow.modelData.target === "cornerStyle"
                        ? (menu.cornerStyleBusy ? qsTr("Aplicando…") : menu.cornerStyleError ? qsTr("Falhou")
                           : menu.roundedCorners ? "Rounded" : "Sharp")
                        : selected ? "✓"
                        : entryRow.modelData.appRole || (entryRow.modelData.unavailable && menu.currentGroup?.defaultAppRole) ? ""
                        : !enabled ? (entryRow.modelData.unavailable && !entryRow.modelData.target
                        ? qsTr("Em breve") : qsTr("Indisponível"))
                        : entryRow.modelData.children ? "›"
                        : entryRow.modelData.sourceLabel ? entryRow.modelData.sourceLabel
                        : menu.showPreviewShortcuts || menu.packageTargets.includes(entryRow.modelData.target)
                        ? entryRow.modelData.shortcut ?? "" : ""
                    trailingPixelSize: entryRow.modelData.children ? ShellStyle.iconSize : ShellStyle.captionSize
                    outlineFocused: enabled && (list.activeFocus || search.activeFocus) && entryRow.ListView.isCurrentItem
                    focusPolicy: Qt.NoFocus
                    Accessible.role: Accessible.MenuItem
                    Accessible.checkable: Boolean(entryRow.modelData.appRole && entryRow.modelData.desktopId)
                    Accessible.checked: selected
                    Accessible.description: entryRow.modelData.target === "animations"
                        ? (menu.animationsError || qsTr("%1. Ative para alternar.").arg(trailing))
                        : entryRow.modelData.target === "cornerStyle"
                        ? (menu.cornerStyleError || qsTr("Estilo %1. Ative para alternar.").arg(trailing))
                        : detail || (trailing === "›" ? qsTr("Abrir submenu") : trailing)
                    onClicked: menu.openEntry(entryRow.index)
                }
            }
        }
    }
}
