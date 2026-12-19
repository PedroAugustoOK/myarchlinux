import QtQuick
import QtQuick.Window
import QtTest
import "../appearance" as Appearance

TestCase {
    id: test
    name: "TrayAppMenu"
    when: windowShown
    Component { id: windowComponent; Window { width: 360; height: 280; visible: true } }
    Component {
        id: entryComponent
        QtObject {
            property string text: ""
            property bool enabled: true
            property bool isSeparator: false
            property bool hasChildren: false
            property int buttonType: 0
            property int checkState: Qt.Unchecked
            property string icon: ""
        }
    }
    function entry(properties) {
        return createTemporaryObject(entryComponent, test, properties)
    }
    function fixture() {
        const component = Qt.createComponent(Qt.resolvedUrl("../TrayAppMenu.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const window = createTemporaryObject(windowComponent, test)
        verify(window)
        window.requestActivate()
        tryCompare(window, "active", true)
        const panel = createTemporaryObject(component, window.contentItem, {
            width: 256, height: 260, fontFamily: "sans", appName: "App",
            entries: [
                entry({text: "Open"}),
                entry({isSeparator: true}),
                entry({text: "Unavailable", enabled: false}),
                entry({text: "Enabled option", buttonType: 1, checkState: Qt.Checked}),
                entry({text: "Advanced", hasChildren: true})
            ]
        })
        verify(panel)
        panel.open()
        tryCompare(panel, "opened", true)
        const list = findChild(panel.contentItem, "trayMenuEntries")
        tryCompare(list, "activeFocus", true)
        return panel
    }
    function test_keyboard_and_updates() {
        const panel = fixture()
        const requests = []
        panel.entryRequested.connect(entry => requests.push(entry.text))
        compare(panel.selectedEntry.text, "Open")
        keyClick(Qt.Key_Down)
        compare(panel.selectedEntry.text, "Enabled option")
        keyClick(Qt.Key_Right)
        compare(requests, [])
        keyClick(Qt.Key_Return)
        compare(requests, ["Enabled option"])
        keyClick(Qt.Key_End)
        compare(panel.selectedEntry.text, "Advanced")
        keyClick(Qt.Key_Right)
        compare(requests, ["Enabled option", "Advanced"])
        const chosen = panel.selectedEntry
        panel.entries = [chosen, entry({text: "Other"})]
        tryCompare(panel, "selectedEntry", chosen)
        panel.entries = [entry({text: "Only"})]
        tryVerify(() => panel.selectedEntry?.text === "Only")
    }
    function test_mouse_and_back() {
        const panel = fixture()
        let request = ""
        let backs = 0
        panel.entryRequested.connect(entry => request = entry.text)
        panel.backRequested.connect(() => backs++)
        const list = findChild(panel.contentItem, "trayMenuEntries")
        tryVerify(() => list.itemAtIndex(2) !== null && list.itemAtIndex(4) !== null)
        mouseClick(list.itemAtIndex(2))
        compare(request, "")
        mouseClick(list.itemAtIndex(4))
        compare(request, "Advanced")
        panel.depth = 1
        tryCompare(findChild(panel.contentItem, "trayMenuBack"), "visible", true)
        keyClick(Qt.Key_Left)
        compare(backs, 1)
        keyClick(Qt.Key_Escape)
        compare(backs, 2)
        verify(panel.opened)
    }
    function test_empty_menu_escape() {
        const panel = fixture()
        panel.entries = []
        tryCompare(panel.contentItem, "activeFocus", true)
        keyClick(Qt.Key_Escape)
        tryCompare(panel, "opened", false)
    }
    function test_root_menu_escape() {
        const panel = fixture()
        keyClick(Qt.Key_Escape)
        tryCompare(panel, "opened", false)
    }
    function test_motion_preference() {
        const previous = Appearance.ShellStyle.animationsEnabled
        const previousTheme = Appearance.DesktopTheme.current
        try {
            Appearance.ShellStyle.animationsEnabled = true
            const panel = fixture()
            const trail = findChild(panel.contentItem, "trayMenuMotionTrail")
            verify(trail)
            panel.depth = 1
            verify(panel.listOffset > 0)
            verify(panel.listOpacity < 1)
            verify(trail.visible)
            compare(trail.gradient.stops[1].color, Appearance.DesktopTheme.colors.accent)
            panel.trailProgress = 0.4
            verify(trail.opacity >= 0.59)
            Appearance.DesktopTheme.current = "veredas-light"
            compare(trail.gradient.stops[1].color, Appearance.DesktopTheme.colors.accent)
            Appearance.ShellStyle.animationsEnabled = false
            compare(panel.listOffset, 0)
            compare(panel.listOpacity, 1)
            compare(panel.trailProgress, 1)
            verify(!trail.visible)
            panel.depth = 0
            compare(panel.listOffset, 0)
            compare(panel.listOpacity, 1)
            Appearance.ShellStyle.animationsEnabled = true
            panel.depth = 1
            panel.depth = 0
            compare(panel.trailDirection, -1)
            compare(trail.gradient.stops[0].color, Appearance.DesktopTheme.colors.accent)
            tryCompare(panel, "trailProgress", 1, 300)
            verify(!trail.visible)
        } finally {
            Appearance.ShellStyle.animationsEnabled = previous
            Appearance.DesktopTheme.current = previousTheme
        }
    }
    function test_themes_data() {
        return ["lula-light", "lula-dark", "oraculo-light", "oraculo-dark", "veredas-light", "veredas-dark"]
            .map(name => ({tag: name, theme: name}))
    }
    function test_themes(data) {
        const old = Appearance.DesktopTheme.current
        Appearance.DesktopTheme.current = data.theme
        const panel = fixture()
        compare(panel.background.color, Appearance.DesktopTheme.colors.frame)
        const list = findChild(panel.contentItem, "trayMenuEntries")
        tryVerify(() => list.itemAtIndex(0) && list.itemAtIndex(3))
        compare(findChild(list.itemAtIndex(0), "trayMenuText-0").color, Appearance.DesktopTheme.colors.foreground)
        verify(findChild(list.itemAtIndex(3), "trayMenuToggle-3").visible)
        verify(list.itemAtIndex(3).Accessible.checkable)
        verify(list.itemAtIndex(3).Accessible.checked)
        verify(list.x >= 0 && list.width <= panel.width)
        Appearance.DesktopTheme.current = old
    }
}
