import QtQuick
import QtTest
import ".." as MyArch

TestCase {
    id: test
    name: "PickerNavigation"
    when: windowShown
    width: 1100
    height: 700

    function entries(count) {
        return Array.from({length: count}, (_, index) => ({
            key: String(index), name: "Item " + index, source: "", desktop: "#222222"
        }))
    }

    function picker(wallpaper, width, count) {
        const component = Qt.createComponent(Qt.resolvedUrl("../AppearanceGallery.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const result = createTemporaryObject(component, test, {
            parent: test, fontFamily: "sans", iconFamily: "sans",
            wallpaperMode: wallpaper, width: width, entries: entries(count), appliedKey: "0"
        })
        verify(result)
        result.open()
        tryCompare(result, "opened", true)
        return result
    }

    function test_one_row_geometry_and_theme_search_keys() {
        const themes = picker(false, 680, 3)
        const grid = findChild(themes.contentItem, "appearanceGallery")
        const search = findChild(themes.contentItem, "appearanceSearch")
        tryCompare(search, "activeFocus", true)
        compare(themes.preferredHeight, themes.height)
        verify(Math.abs(grid.height - grid.cellHeight) <= 2)
        compare(grid.currentIndex, 0)
        keyClick(Qt.Key_Up)
        compare(grid.currentIndex, 0)
        keyClick(Qt.Key_Down)
        compare(grid.currentIndex, 1)
        keyClick(Qt.Key_Down)
        compare(grid.currentIndex, 2)
        keyClick(Qt.Key_Down)
        compare(grid.currentIndex, 2)
        keyClick(Qt.Key_Up)
        compare(grid.currentIndex, 1)
        keyClick(Qt.Key_Right)
        compare(grid.currentIndex, 2)
        keyClick(Qt.Key_Left)
        compare(grid.currentIndex, 1)
        search.text = "Item 2"
        compare(grid.count, 1)
        compare(grid.currentIndex, 0)
        search.cursorPosition = search.length
        keyClick(Qt.Key_Left, Qt.ControlModifier)
        verify(search.cursorPosition < search.length)
        search.text = "missing"
        compare(grid.count, 0)
        keyClick(Qt.Key_Right)
        compare(grid.currentIndex, -1)
        themes.close()

        const wallpapers = picker(true, 680, 3)
        const wallGrid = findChild(wallpapers.contentItem, "appearanceGallery")
        tryCompare(wallGrid, "activeFocus", true)
        compare(wallpapers.height, themes.height)
        verify(Math.abs(wallGrid.height - wallGrid.cellHeight) <= 2)
        compare(wallGrid.currentIndex, 0)
        keyClick(Qt.Key_Down)
        compare(wallGrid.currentIndex, 1)
        keyClick(Qt.Key_Up)
        compare(wallGrid.currentIndex, 0)
    }

    function test_multirow_keyboard_and_scrolling() {
        const wallpapers = picker(true, 680, 10)
        const grid = findChild(wallpapers.contentItem, "appearanceGallery")
        tryCompare(grid, "activeFocus", true)
        compare(wallpapers.visibleRows, 2)
        verify(Math.abs(grid.height - 2 * grid.cellHeight) <= 3)
        keyClick(Qt.Key_Right)
        compare(grid.currentIndex, 1)
        keyClick(Qt.Key_Up)
        compare(grid.currentIndex, 1)
        keyClick(Qt.Key_Down)
        compare(grid.currentIndex, 4)
        keyClick(Qt.Key_Down)
        compare(grid.currentIndex, 7)
        keyClick(Qt.Key_Down)
        compare(grid.currentIndex, 9)
        tryVerify(() => grid.contentY > 0)
        keyClick(Qt.Key_Up)
        compare(grid.currentIndex, 6)
        keyClick(Qt.Key_Left)
        compare(grid.currentIndex, 5)
        let activated = false
        wallpapers.activated.connect(() => activated = true)
        keyClick(Qt.Key_Return)
        verify(activated)
    }

    function test_compact_geometry() {
        const themes = picker(false, 304, 3)
        compare(themes.columns, 2)
        verify(themes.width <= 304)
        verify(themes.height <= test.height - 16)
        const grid = findChild(themes.contentItem, "appearanceGallery")
        tryCompare(findChild(themes.contentItem, "appearanceSearch"), "activeFocus", true)
        keyClick(Qt.Key_Down)
        compare(grid.currentIndex, 2)
        keyClick(Qt.Key_Up)
        compare(grid.currentIndex, 0)
    }
}
