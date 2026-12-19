import QtQuick
import QtTest
import "../appearance" as Appearance

TestCase {
    id: review
    name: "StraightBarSurfaceMatrix"
    when: windowShown

    function test_surfaces_data() {
        const layouts = []
        for (const theme of ["lula-light", "lula-dark", "oraculo-light", "oraculo-dark", "veredas-light", "veredas-dark"]) {
            for (const width of [1100, 320]) {
                for (const radius of [0, 12])
                    layouts.push({ tag: theme + "-" + width + "-r" + radius, theme, width, radius })
            }
        }
        return layouts
    }

    function test_surfaces(data) {
        Appearance.DesktopTheme.current = data.theme
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, review, {
            width: data.width, height: data.width === 320 ? 220 : 620
        })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        Appearance.DesktopTheme.cornerStyle = data.radius === 12 ? "rounded" : "sharp"
        compare(Appearance.DesktopTheme.windowRadius, data.radius)
        compare(findChild(preview.contentItem, "topBar").radius, data.radius ? 8 : 0)

        const surfaces = Object.keys(preview.panels)
        compare(surfaces.length, 22)
        for (const name of surfaces) {
            preview.togglePanel(name)
            checkSurface(preview, preview.panels[name], name, data.radius)
        }
        preview.openLauncher()
        checkSurface(preview, findChild(preview, "straightBarLauncher"), "launcher")
        preview.close()
    }

    function checkSurface(preview, panel, name, radius) {
        verify(panel, name)
        tryVerify(() => panel.opened, 800, name + " opens")
        tryVerify(() => panel.width > 0 && panel.height > 0 && panel.x >= 0 && panel.y >= 0
            && panel.x + panel.width <= preview.width + 1 && panel.y + panel.height <= preview.height + 1,
            800, name + " fits within the preview")
        if (name === "wifi" || name === "bluetooth") {
            const toggle = findChild(panel.contentItem, name + "PanelToggle")
            verify(toggle && toggle.visible, name + " exposes the radio switch")
            compare(toggle.indicator.radius, radius ? 10 : 0)
            compare(findChild(toggle.indicator, "radioSwitchThumb").radius, radius ? 6 : 0)
        } else if (name === "calendar") {
            const day = findChild(panel.contentItem, "calendarDay" + panel.selectedIndex)
            verify(day)
            compare(day.background.radius, radius ? 6 : 0)
        }
        keyClick(Qt.Key_Escape)
        tryVerify(() => !panel.visible, 800, name + " closes on Escape")
    }
}
