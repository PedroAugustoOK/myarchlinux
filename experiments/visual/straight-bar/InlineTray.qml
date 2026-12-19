pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "appearance"
import "TrayNames.js" as TrayNames

// The host supplies tray items and handles primary and menu actions.
FocusScope {
    id: tray
    property var items: []
    property var applications: []
    property int maximumWidth: 180
    property int cellWidth: 28
    property int arrowWidth: cellWidth
    property bool nativeHints: false
    property bool arrowOpensPanel: false
    property color focusColor: DesktopTheme.colors.barText
    property bool menuOpen: false
    property bool dismissed: false
    property string selectedId: ""
    property var selectedItem: null
    readonly property bool expanded: !dismissed && (pointer.hovered || activeFocus || menuOpen || closeDelay.running)
    property real viewportWidth: expanded ? Math.max(0, Math.min(items.length * cellWidth, maximumWidth - arrowWidth)) : 0
    signal activateRequested(var item)
    signal menuRequested(var item, Item anchor)
    signal arrowRequested()
    signal hoverItemChanged(var item, bool hovered)

    objectName: "inlineTray"
    width: visible ? arrowWidth + viewportWidth : 0
    height: 34
    activeFocusOnTab: true
    Accessible.role: Accessible.ToolBar
    Accessible.name: qsTr("Aplicativos na bandeja")
    Accessible.description: items.length ? qsTr("%1 aplicativos").arg(items.length) : qsTr("Nenhum aplicativo na bandeja")

    Behavior on viewportWidth {
        enabled: ShellStyle.animationsEnabled
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    function indexForId(id) {
        const matches = items.filter(item => item.id === id)
        return matches.length === 1 ? items.indexOf(matches[0]) : -1
    }
    function selectedIndex() {
        const exact = items.indexOf(selectedItem)
        return exact >= 0 ? exact : indexForId(selectedId)
    }
    function select(index) {
        if (!items.length) { selectedId = ""; selectedItem = null; return }
        const safe = Math.max(0, Math.min(items.length - 1, index))
        selectedItem = items[safe]
        selectedId = selectedItem.id
        icons.positionViewAtIndex(safe, ListView.Contain)
    }
    function move(direction) {
        const index = selectedIndex()
        select(index < 0 ? (direction > 0 ? 0 : items.length - 1) : index + direction)
    }
    function invoke(item, menu, anchor) {
        if (!item) return
        const exact = items.indexOf(item)
        const matches = items.filter(entry => entry.id === item.id)
        const entry = exact >= 0 ? items[exact] : matches.length === 1 ? matches[0] : null
        if (!entry) return
        selectedId = entry.id
        selectedItem = entry
        if (menu || entry.onlyMenu) {
            if (entry.hasMenu && anchor) menuRequested(entry, anchor)
        } else {
            activateRequested(entry)
        }
    }
    onItemsChanged: {
        const index = selectedIndex()
        if (index < 0) { selectedId = ""; selectedItem = null }
        else selectedItem = items[index]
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
        const index = selectedIndex()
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
        opacity: tray.expanded ? 1 : 0
        Behavior on opacity { enabled: ShellStyle.animationsEnabled; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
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
            readonly property bool menuActive: tray.menuOpen && tray.selectedIndex() === index
            objectName: "inlineTrayItem-" + modelData.id
            width: tray.cellWidth
            height: tray.height
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText
            Accessible.description: modelData.hasMenu ? qsTr("Menu disponível") : ""
            Accessible.onPressAction: tray.invoke(modelData, false, app)
            readonly property string tooltipText: TrayNames.displayName(modelData, tray.applications)
            ToolTip.visible: !tray.nativeHints && appHover.hovered
            ToolTip.delay: 600
            ToolTip.text: tooltipText
            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                color: appTap.pressed || app.menuActive
                    ? Qt.rgba(tray.focusColor.r, tray.focusColor.g, tray.focusColor.b, 0.14)
                    : appHover.hovered ? Qt.rgba(tray.focusColor.r, tray.focusColor.g, tray.focusColor.b, 0.08) : "transparent"
                radius: ShellStyle.controlRadius
                Behavior on color { enabled: ShellStyle.animationsEnabled; ColorAnimation { duration: 120 } }
                border.width: tray.activeFocus && tray.selectedIndex() === app.index ? 2 : 0
                border.color: tray.focusColor
            }
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottomMargin: 3
                width: 12; height: 2
                color: tray.focusColor
                opacity: app.menuActive ? 1 : 0
                Behavior on opacity { enabled: ShellStyle.animationsEnabled; NumberAnimation { duration: 120 } }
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
            HoverHandler {
                id: appHover
                onHoveredChanged: tray.hoverItemChanged(app, hovered)
            }
            TapHandler {
                id: appTap
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onTapped: (point, button) => tray.invoke(app.modelData, button === Qt.RightButton, app)
            }
        }
    }
    Item {
        id: arrow
        objectName: "inlineTrayArrow"
        anchors.right: parent.right
        width: tray.arrowWidth
        height: parent.height
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: ShellStyle.controlRadius
            color: arrowHover.hovered || tray.menuOpen
                ? Qt.rgba(tray.focusColor.r, tray.focusColor.g, tray.focusColor.b, 0.08) : "transparent"
            Behavior on color { enabled: ShellStyle.animationsEnabled; ColorAnimation { duration: 120 } }
        }
        Text {
            anchors.centerIn: parent
            text: "‹"
            color: DesktopTheme.colors.barText
            font.family: ShellStyle.monoFamily
            font.pixelSize: 19
            rotation: tray.expanded ? 180 : 0
            Behavior on rotation { enabled: ShellStyle.animationsEnabled; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }
        Rectangle {
            anchors.right: parent.right; anchors.bottom: parent.bottom
            anchors.rightMargin: 3; anchors.bottomMargin: 6
            width: 4; height: 4; radius: 2
            visible: tray.items.length > 0 || opacity > 0
            opacity: tray.items.length > 0 && !tray.expanded ? 1 : 0
            color: tray.focusColor
            Behavior on opacity { enabled: ShellStyle.animationsEnabled; NumberAnimation { duration: 120 } }
        }
        HoverHandler { id: arrowHover }
        TapHandler {
            onTapped: {
                if (tray.arrowOpensPanel) tray.arrowRequested()
                else { tray.dismissed = false; tray.forceActiveFocus(); tray.select(0) }
            }
        }
    }
}
