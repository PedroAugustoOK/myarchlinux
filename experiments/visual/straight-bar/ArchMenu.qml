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
    signal openRequested(string target)

    readonly property var menuEntries: [
        { title: qsTr("Aplicativos"), glyph: "\ue30c", target: "launcher" },
        { title: qsTr("Instalar"), glyph: "\uf090", children: [
            { title: qsTr("Pacotes oficiais"), glyph: "\uf090", target: "packages", shortcut: "F8" },
            { title: "AUR", glyph: "\ue873", target: "aur", shortcut: "F9" },
            { title: "Flatpak", glyph: "\ue30c", target: "flatpak", shortcut: "F10" }
        ] },
        { title: qsTr("Ferramentas"), glyph: "\ue65f", children: [
            { title: qsTr("Área de transferência"), glyph: "\ue873", target: "clipboard", shortcut: "F3" },
            { title: qsTr("Emojis"), glyph: "\uea22", target: "emoji", shortcut: "F6" },
            { title: qsTr("Monitor de recursos"), glyph: "\uef5b", target: "resources", shortcut: "F7" },
            { title: qsTr("Calendário"), glyph: "\ue878", target: "calendar" }
        ] },
        { title: qsTr("Conexões e dispositivos"), glyph: "\ue63e", children: [
            { title: "Wi-Fi", glyph: "\ue63e", target: "wifi" },
            { title: "Bluetooth", glyph: "\ue1a7", target: "bluetooth" },
            { title: qsTr("Volume"), glyph: "\ue050", target: "volume" },
            { title: qsTr("Monitores"), glyph: "\uef5b", target: "monitor" }
        ] },
        { title: qsTr("Sistema"), glyph: "\uf8c7", children: [
            { title: qsTr("Energia e bateria"), glyph: "\ue1a3", target: "energy", shortcut: "F4" },
            { title: qsTr("Sessão"), glyph: "\ue9ba", target: "session", shortcut: "F5" }
        ] },
        { title: qsTr("Aparência"), glyph: "\ue3ae", children: [
            { title: qsTr("Temas"), glyph: "\ue40a", target: "themes" },
            { title: qsTr("Papéis de parede"), glyph: "\ue3f4", target: "wallpapers" }
        ] }
    ]
    readonly property var rootEntries: {
        if (availableTargets === null)
            return menuEntries
        return menuEntries.map(entry => entry.children ? ({
            title: entry.title,
            glyph: entry.glyph,
            children: entry.children.filter(child => availableTargets.includes(child.target))
        }) : entry).filter(entry => entry.children ? entry.children.length > 0 : availableTargets.includes(entry.target))
    }
    readonly property var entries: groupIndex < 0 ? rootEntries : rootEntries[groupIndex].children
    readonly property int preferredWidth: 308
    readonly property int preferredHeight: 60 + entries.length * (compact ? 29 : 34)
    property bool compact: parent.height < 260
    property int groupIndex: -1

    objectName: "archMenu"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - 16)
    padding: 12
    focus: true
    closePolicy: groupIndex < 0 ? Popup.CloseOnEscape : Popup.NoAutoClose

    onAboutToShow: {
        groupIndex = -1
        list.currentIndex = 0
        list.positionViewAtBeginning()
    }
    onOpened: list.forceActiveFocus()

    function openEntry(index: int) {
        const entry = entries[index]
        if (!entry)
            return
        if (entry.children) {
            groupIndex = index
            list.currentIndex = 0
            list.positionViewAtBeginning()
        } else {
            close()
            openRequested(entry.target)
        }
    }

    function goBack() {
        const previousGroup = groupIndex
        groupIndex = -1
        list.currentIndex = previousGroup
        list.forceActiveFocus()
    }

    background: PanelFrame {}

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
                text: menu.groupIndex < 0 ? "MyArchLinux" : menu.rootEntries[menu.groupIndex].title
                color: DesktopTheme.colors.foreground
                font.family: menu.fontFamily
                font.weight: Font.Medium
                font.pixelSize: 17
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
            Accessible.role: Accessible.List
            Accessible.name: qsTr("Menu MyArchLinux")
            Keys.onReturnPressed: menu.openEntry(currentIndex)
            Keys.onEnterPressed: menu.openEntry(currentIndex)
            Keys.onRightPressed: {
                if (menu.entries[currentIndex]?.children)
                    menu.openEntry(currentIndex)
            }
            Keys.onLeftPressed: {
                if (menu.groupIndex >= 0)
                    menu.goBack()
            }
            ScrollBar.vertical: ScrollBar {}
            onCurrentIndexChanged: Qt.callLater(revealSelection)
            onHeightChanged: Qt.callLater(revealSelection)

            function revealSelection() {
                if (currentIndex >= 0 && visible) {
                    forceLayout()
                    positionViewAtIndex(currentIndex, ListView.Contain)
                }
            }

            delegate: RadioRow {
                required property int index
                required property var modelData

                width: list.width
                implicitHeight: menu.compact ? 27 : 32
                fontFamily: menu.fontFamily
                iconFamily: menu.iconFamily
                text: modelData.title
                glyph: modelData.glyph
                trailing: modelData.children ? "›" : menu.showPreviewShortcuts ? modelData.shortcut ?? "" : ""
                trailingPixelSize: modelData.children ? 17 : 11
                selected: ListView.isCurrentItem
                focusPolicy: Qt.NoFocus
                onClicked: menu.openEntry(index)
            }
        }
    }
}
