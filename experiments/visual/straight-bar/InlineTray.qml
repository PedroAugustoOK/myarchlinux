pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "appearance"

// Standalone design fixture. The host supplies items and handles their actions.
FocusScope {
    id: tray
    property var items: []
    property int maximumWidth: 180
    property int cellWidth: 28
    property color focusColor: DesktopTheme.colors.barText
    property bool menuOpen: false
    property bool dismissed: false
    property string selectedId: ""
    readonly property bool expanded: !dismissed && (pointer.hovered || activeFocus || menuOpen || closeDelay.running)
    readonly property real viewportWidth: expanded ? Math.max(0, Math.min(items.length * cellWidth, maximumWidth - cellWidth)) : 0
    signal activateRequested(var item)
    signal menuRequested(var item, Item anchor)

    objectName: "inlineTray"
    width: cellWidth + viewportWidth
    height: 34
    activeFocusOnTab: true
    Accessible.role: Accessible.ToolBar
    Accessible.name: qsTr("Aplicativos na bandeja")
    Accessible.description: items.length ? qsTr("%1 aplicativos").arg(items.length) : qsTr("Nenhum aplicativo na bandeja")

    function indexForId(id) {
        return items.findIndex(item => item.id === id)
    }
    function select(index) {
        if (!items.length) { selectedId = ""; return }
        const safe = Math.max(0, Math.min(items.length - 1, index))
        selectedId = items[safe].id
        icons.positionViewAtIndex(safe, ListView.Contain)
    }
    function move(direction) {
        const index = indexForId(selectedId)
        select(index < 0 ? (direction > 0 ? 0 : items.length - 1) : index + direction)
    }
    function invoke(item, menu, anchor) {
        if (!item) return
        const exact = items.indexOf(item)
        const matches = items.filter(entry => entry.id === item.id)
        const entry = exact >= 0 ? items[exact] : matches.length === 1 ? matches[0] : null
        if (!entry) return
        selectedId = entry.id
        if (menu || entry.onlyMenu) {
            if (entry.hasMenu && anchor) menuRequested(entry, anchor)
        } else {
            activateRequested(entry)
        }
    }
    onItemsChanged: {
        if (indexForId(selectedId) < 0) selectedId = ""
    }
    onActiveFocusChanged: {
        if (activeFocus) { dismissed = false; closeDelay.stop() }
        else if (!pointer.hovered && !menuOpen) closeDelay.restart()
    }
    onMenuOpenChanged: {
        if (menuOpen) closeDelay.stop()
        else if (!pointer.hovered && !activeFocus) closeDelay.restart()
    }
    Keys.onLeftPressed: move(-1)
    Keys.onRightPressed: move(1)
    Keys.onReturnPressed: activateSelected(false)
    Keys.onEnterPressed: activateSelected(false)
    Keys.onSpacePressed: activateSelected(false)
    Keys.onEscapePressed: { dismissed = true; focus = false }
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Menu || (event.key === Qt.Key_F10 && (event.modifiers & Qt.ShiftModifier))) {
            activateSelected(true)
            event.accepted = true
        }
    }
    function activateSelected(menu) {
        const index = indexForId(selectedId)
        if (index < 0) { select(0); return }
        icons.positionViewAtIndex(index, ListView.Contain)
        icons.forceLayout()
        invoke(items[index], menu, icons.itemAtIndex(index))
    }

    Timer { id: closeDelay; interval: 180 }
    HoverHandler {
        id: pointer
        onHoveredChanged: {
            if (hovered) { tray.dismissed = false; closeDelay.stop() }
            else if (!tray.activeFocus && !tray.menuOpen) { tray.dismissed = false; closeDelay.restart() }
        }
    }
    ListView {
        id: icons
        objectName: "inlineTrayIcons"
        anchors.left: parent.left
        width: tray.viewportWidth
        height: parent.height
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        model: tray.items
        interactive: contentWidth > width
        WheelHandler {
            onWheel: event => {
                const delta = event.angleDelta.y || event.angleDelta.x
                icons.contentX = Math.max(0, Math.min(icons.contentWidth - icons.width,
                    icons.contentX - Math.sign(delta) * tray.cellWidth))
            }
        }
        delegate: Item {
            id: app
            required property var modelData
            required property int index
            objectName: "inlineTrayItem-" + modelData.id
            width: tray.cellWidth
            height: tray.height
            Accessible.role: Accessible.Button
            Accessible.name: modelData.title || modelData.id
            Accessible.description: modelData.hasMenu ? qsTr("Menu disponível") : ""
            Accessible.onPressAction: tray.invoke(modelData, false, app)
            ToolTip.visible: appHover.hovered
            ToolTip.delay: 600
            ToolTip.text: modelData.title || modelData.id
            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                color: appHover.hovered ? Qt.rgba(tray.focusColor.r, tray.focusColor.g, tray.focusColor.b, 0.08) : "transparent"
                border.width: tray.activeFocus && tray.selectedId === app.modelData.id ? 2 : 0
                border.color: tray.focusColor
            }
            Image {
                id: icon
                anchors.centerIn: parent
                width: 18; height: 18
                source: app.modelData.icon || ""
                sourceSize.width: 18; sourceSize.height: 18
                fillMode: Image.PreserveAspectFit
                visible: status === Image.Ready
            }
            Text {
                visible: !icon.visible
                anchors.centerIn: parent
                text: app.modelData.glyph || (app.modelData.title || app.modelData.id || "?").charAt(0).toUpperCase()
                color: DesktopTheme.colors.barText
                font.family: ShellStyle.monoFamily
                font.pixelSize: 13
            }
            HoverHandler { id: appHover }
            TapHandler {
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onTapped: (point, button) => tray.invoke(app.modelData, button === Qt.RightButton, app)
            }
        }
    }
    Item {
        id: arrow
        objectName: "inlineTrayArrow"
        anchors.right: parent.right
        width: tray.cellWidth
        height: parent.height
        Text {
            anchors.centerIn: parent
            text: tray.expanded ? "›" : "‹"
            color: DesktopTheme.colors.barText
            font.family: ShellStyle.monoFamily
            font.pixelSize: 19
        }
        Rectangle {
            anchors.right: parent.right; anchors.bottom: parent.bottom
            anchors.rightMargin: 3; anchors.bottomMargin: 6
            width: 4; height: 4; radius: 2
            visible: tray.items.length > 0
            color: tray.focusColor
        }
        TapHandler { onTapped: { tray.dismissed = false; tray.forceActiveFocus(); tray.select(0) } }
    }
}
