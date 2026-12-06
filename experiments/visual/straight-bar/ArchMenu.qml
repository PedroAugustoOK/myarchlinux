pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: menu

    required property string fontFamily
    signal openRequested(string target)

    readonly property var entries: [
        { title: qsTr("Aplicativos"), target: "launcher", shortcut: "F2" },
        { title: qsTr("Área de transferência"), target: "clipboard", shortcut: "F3" },
        { title: qsTr("Energia e bateria"), target: "energy", shortcut: "F4" },
        { title: qsTr("Emojis"), target: "emoji", shortcut: "F6" },
        { title: qsTr("Monitor de recursos"), target: "resources", shortcut: "F7" },
        { title: qsTr("Instalador de pacotes"), target: "packages", shortcut: "F8" },
        { title: qsTr("Temas"), target: "themes", shortcut: "F9" },
        { title: qsTr("Papéis de parede"), target: "wallpapers", shortcut: "F10" },
        { title: qsTr("Sessão"), target: "session", shortcut: "F5" }
    ]

    objectName: "archMenu"
    width: Math.min(272, parent.width - 16)
    height: Math.min(306, parent.height - y - 8)
    padding: 10
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        list.currentIndex = 0
        list.positionViewAtBeginning()
    }
    onOpened: list.forceActiveFocus()

    function openEntry(index: int) {
        if (entries[index]) {
            close()
            openRequested(entries[index].target)
        }
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 4

        Label {
            text: "MyArchLinux"
            color: "#e9e1f1"
            font.family: menu.fontFamily
            font.weight: Font.Medium
            font.pixelSize: 17
        }

        ListView {
            id: list

            objectName: "archMenuList"
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: menu.entries
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0
            Accessible.role: Accessible.List
            Accessible.name: qsTr("Menu MyArchLinux")
            Keys.onReturnPressed: menu.openEntry(currentIndex)
            Keys.onEnterPressed: menu.openEntry(currentIndex)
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
                implicitHeight: 28
                fontFamily: menu.fontFamily
                text: modelData.title
                trailing: modelData.shortcut
                trailingPixelSize: 11
                selected: ListView.isCurrentItem
                focusPolicy: Qt.NoFocus
                onClicked: menu.openEntry(index)
            }
        }
    }
}
