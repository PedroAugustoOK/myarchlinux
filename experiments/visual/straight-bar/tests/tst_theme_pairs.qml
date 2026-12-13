import QtQuick
import QtTest
import "../appearance" as Appearance

TestCase {
    id: test
    name: "ThemePairs"
    when: windowShown

    function test_pair_selection() {
        Appearance.DesktopTheme.current = "oraculo-dark"
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test)
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        preview.togglePanel("themes")
        const picker = findChild(preview, "themePicker")
        tryCompare(picker, "opened", true)
        compare(picker.choices.map(entry => entry.name).sort(), ["Lula", "Oráculo", "Veredas"])
        compare(picker.choices.length, 3)
        const light = findChild(picker.contentItem, "appearanceLightMode")
        const dark = findChild(picker.contentItem, "appearanceDarkMode")
        verify(light && dark)
        mouseClick(light)
        tryCompare(Appearance.DesktopTheme, "current", "oraculo-light")
        compare(Appearance.DesktopTheme.colors.mode, "light")
        compare(picker.choices.map(entry => entry.name).sort(), ["Lula", "Oráculo", "Veredas"])
        const search = findChild(picker.contentItem, "appearanceSearch")
        search.text = "Lula"
        picker.activateSelection()
        tryCompare(Appearance.DesktopTheme, "current", "lula-light")
        mouseClick(dark)
        tryCompare(Appearance.DesktopTheme, "current", "lula-dark")
        compare(Appearance.DesktopTheme.colors.mode, "dark")
        search.text = "Veredas"
        picker.activateSelection()
        tryCompare(Appearance.DesktopTheme, "current", "veredas-dark")
        Appearance.DesktopTheme.current = "oraculo-dark"
    }
}
