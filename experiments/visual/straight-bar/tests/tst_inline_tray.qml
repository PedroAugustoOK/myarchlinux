import QtQuick
import QtQuick.Window
import QtTest
import "../TrayNames.js" as TrayNames

TestCase {
    id: test
    name: "InlineTray"
    when: windowShown
    width: 500; height: 180

    Component { id: windowComponent; Window { width: 500; height: 180; visible: true } }

    function fixture() {
        const component = Qt.createComponent(Qt.resolvedUrl("../InlineTray.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const window = createTemporaryObject(windowComponent, test)
        verify(window)
        window.requestActivate()
        tryCompare(window, "active", true)
        const tray = createTemporaryObject(component, window.contentItem, {
            y: 20, maximumWidth: 112,
            items: [
                {id: "alpha", title: "Alpha", hasMenu: true, onlyMenu: false},
                {id: "beta", title: "Beta", hasMenu: true, onlyMenu: true},
                {id: "gamma", title: "Gamma", hasMenu: false, onlyMenu: false},
                {id: "delta", title: "Delta", hasMenu: false, onlyMenu: false}
            ]
        })
        verify(tray)
        tray.anchors.right = window.contentItem.right
        tray.anchors.rightMargin = 100
        return tray
    }
    function test_hover_and_actions() {
        const tray = fixture()
        const calls = []
        tray.activateRequested.connect(item => calls.push("activate:" + item.id))
        tray.menuRequested.connect((item, anchor) => calls.push("menu:" + item.id + ":" + anchor.objectName))
        mouseMove(tray.parent, 5, 5)
        tryCompare(tray, "expanded", false)
        const arrow = findChild(tray, "inlineTrayArrow")
        mouseMove(tray, tray.width - tray.cellWidth / 2, tray.height / 2)
        tryCompare(tray, "expanded", true)
        tryVerify(() => tray.viewportWidth > 0 && tray.viewportWidth < 84)
        tryCompare(tray, "width", 112)
        const list = findChild(tray, "inlineTrayIcons")
        tryVerify(() => list.itemAtIndex(0) !== null && list.itemAtIndex(1) !== null)
        const first = list.itemAtIndex(0)
        const second = list.itemAtIndex(1)
        mouseMove(first, first.width / 2, first.height / 2)
        tryCompare(tray, "expanded", true)
        mouseClick(first, first.width / 2, first.height / 2)
        mouseClick(first, first.width / 2, first.height / 2, Qt.RightButton)
        mouseMove(second, second.width / 2, second.height / 2)
        mouseClick(second, second.width / 2, second.height / 2)
        compare(calls, ["activate:alpha", "menu:alpha:inlineTrayItem-alpha", "menu:beta:inlineTrayItem-beta"])
        tray.menuOpen = true
        tryCompare(second, "menuActive", true)
        compare(first.menuActive, false)
        tray.menuOpen = false
        mouseWheel(list, list.width / 2, list.height / 2, 0, -120, Qt.NoButton, Qt.NoModifier)
        tryVerify(() => list.contentX > 0)
        tray.menuOpen = true
        mouseMove(tray.parent, 5, 5)
        wait(250)
        verify(tray.expanded)
        tray.menuOpen = false
        tryCompare(tray, "expanded", false)
    }

    function test_right_clicks_reach_host_while_menu_is_open() {
        const tray = fixture()
        const calls = []
        tray.menuRequested.connect(item => calls.push(item.id))
        mouseMove(tray, tray.width - tray.cellWidth / 2, tray.height / 2)
        tryCompare(tray, "expanded", true)
        tryCompare(tray, "width", 112)
        const list = findChild(tray, "inlineTrayIcons")
        tryVerify(() => list.itemAtIndex(0) && list.itemAtIndex(1))
        mouseClick(list.itemAtIndex(0), 14, 17, Qt.RightButton)
        tray.menuOpen = true
        mouseClick(list.itemAtIndex(0), 14, 17, Qt.RightButton)
        mouseClick(list.itemAtIndex(1), 14, 17, Qt.RightButton)
        compare(calls, ["alpha", "alpha", "beta"])
    }
    function test_keyboard_scroll_and_identity() {
        const tray = fixture()
        const calls = []
        tray.activateRequested.connect(item => calls.push(item.id))
        tray.menuRequested.connect((item, anchor) => calls.push("menu:" + item.id))
        tray.forceActiveFocus()
        tryCompare(tray, "expanded", true)
        keyClick(Qt.Key_Right)
        compare(tray.selectedId, "alpha")
        keyClick(Qt.Key_Right)
        compare(tray.selectedId, "beta")
        keyClick(Qt.Key_Return)
        compare(calls, ["menu:beta"])
        tray.items = [tray.items[1], tray.items[0], tray.items[2], tray.items[3]]
        compare(tray.selectedId, "beta")
        keyClick(Qt.Key_Right)
        compare(tray.selectedId, "alpha")
        keyClick(Qt.Key_F10, Qt.ShiftModifier)
        compare(calls, ["menu:beta", "menu:alpha"])
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Right)
        compare(tray.selectedId, "delta")
        const list = findChild(tray, "inlineTrayIcons")
        verify(list.contentX > 0)
        keyClick(Qt.Key_Return)
        compare(calls, ["menu:beta", "menu:alpha", "delta"])
        keyClick(Qt.Key_Escape)
        tryCompare(tray, "expanded", false)
    }
    function test_empty() {
        const tray = fixture()
        tray.items = []
        tray.forceActiveFocus()
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Return)
        compare(tray.selectedId, "")
        compare(tray.width, tray.cellWidth)
    }
    function test_app_names() {
        const apps = [
            {id: "upnote.desktop", name: "UpNote", icon: "upnote"},
            {id: "org.example.Editor.desktop", name: "Éditeur", icon: "editor"}
        ]
        compare(TrayNames.displayName({id: "UpNote_status_icon_1", title: ""}, apps), "UpNote")
        compare(TrayNames.displayName({id: "Editor-tray", title: ""}, apps), "Éditeur")
        compare(TrayNames.displayName({id: "foo_tray_1", title: "My App"}, apps), "My App")
        compare(TrayNames.displayName({id: "unknown_status_icon_3", title: ""}, apps), "unknown")
        compare(TrayNames.displayName({id: "upnote_status_icon_1", title: ""},
            apps.concat([{id: "com.example.upnote.desktop", name: "Different app"}])), "upnote")
    }
    function test_tooltip_uses_desktop_name() {
        const tray = fixture()
        tray.applications = [{id: "upnote.desktop", name: "UpNote", icon: "upnote"}]
        tray.items = [{id: "UpNote_status_icon_1", title: "", hasMenu: true}]
        tray.forceActiveFocus()
        const list = findChild(tray, "inlineTrayIcons")
        tryVerify(() => list.itemAtIndex(0) !== null)
        compare(list.itemAtIndex(0).tooltipText, "UpNote")
        compare(list.itemAtIndex(0).Accessible.name, "UpNote")
    }
    function test_reverses_motion_without_losing_actions() {
        const tray = fixture()
        let activated = ""
        tray.activateRequested.connect(item => activated = item.id)
        tray.forceActiveFocus()
        tryVerify(() => tray.viewportWidth > 0 && tray.viewportWidth < 84)
        tryCompare(tray, "viewportWidth", 84)
        tray.focus = false
        tryCompare(tray, "expanded", false)
        tryVerify(() => tray.viewportWidth > 0 && tray.viewportWidth < 84)
        tray.forceActiveFocus()
        tryCompare(tray, "expanded", true)
        tray.select(0)
        tray.activateSelected(false)
        compare(activated, "alpha")
        tryCompare(tray, "viewportWidth", 84)
    }
    function test_bar_geometry_data() {
        return [{tag: "compact", width: 320}, {tag: "regular", width: 1100}]
    }
    function test_bar_geometry(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../TopBar.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const window = createTemporaryObject(windowComponent, test, {width: data.width})
        verify(window)
        window.requestActivate()
        tryCompare(window, "active", true)
        const bar = createTemporaryObject(component, window.contentItem, {
            width: data.width, height: 34, inlineTrayEnabled: true,
            trayItems: Array.from({length: 12}, (_, index) => ({id: String(index), title: "App " + index}))
        })
        verify(bar)
        const tray = findChild(bar, "systemTray")
        const arrow = findChild(tray, "inlineTrayArrow")
        wait(50)
        const before = arrow.mapToItem(bar, 0, 0).x
        mouseMove(window.contentItem, 5, 100)
        mouseMove(arrow, arrow.width / 2, arrow.height / 2)
        tryCompare(tray, "expanded", true)
        wait(300)
        verify(tray.expanded)
        compare(arrow.mapToItem(bar, 0, 0).x, before)
        const status = findChild(bar, "statusItems")
        const resources = findChild(bar, "resources")
        verify(resources.x + resources.width <= status.x + 0.01)
        verify(status.x >= 0)
    }
}
