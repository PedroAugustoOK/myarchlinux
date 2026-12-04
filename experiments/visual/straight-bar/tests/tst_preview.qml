import QtQuick
import QtTest

TestCase {
    id: test
    name: "StraightBarStyle"
    when: windowShown

    function test_preview_data() {
        return [ { tag: "wide", width: 1100 }, { tag: "compact", width: 320 } ]
    }

    function test_preview(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: 300 })
        verify(preview)
        const bar = findChild(preview, "topBar")
        const workspaces = findChild(preview, "workspaces")
        const clock = findChild(preview, "dateTime")
        const time = findChild(preview, "clockTime")
        const date = findChild(preview, "clockDate")
        const statuses = findChild(preview, "statusItems")
        const tray = findChild(preview, "systemTray")
        const trayGlyph = findChild(preview, "trayGlyph")
        const arch = findChild(preview, "archLogo")
        tryCompare(bar, "width", data.width)
        tryCompare(bar, "textFamily", "IBM Plex Sans")
        compare(bar.height, 26)
        compare(bar.radius, 0)
        compare(time.text, "23:27")
        compare(date.text, "qui. 3 dez")
        verify(date.x + date.width < time.x)
        compare(arch.text, bar.nerdFontAvailable ? "\uf303" : "Arch")
        compare(arch.x, bar.horizontalInset)
        verify(arch.x + arch.width < workspaces.x)
        const roles = statuses.children.filter(item => item.width > 0)
        compare(roles.map(item => item.objectName), ["systemTray", "ai", "wifi", "bluetooth", "volume", "monitor"])
        for (const item of roles.slice(1)) {
            tryCompare(item.font, "family", "Material Symbols Rounded")
            verify(item.implicitWidth > 0)
        }
        compare(trayGlyph.text, "<")
        tryCompare(workspaces, "count", 6)
        compare(Array.from(bar.visibleWorkspaces), [1, 2, 3, 4, 5, 7])
        verify(workspaces.x + workspaces.width < clock.x)
        verify(clock.x + clock.width < statuses.x)
        fuzzyCompare(clock.x + clock.width / 2, bar.width / 2, 1)
        tryVerify(() => workspaces.itemAtIndex(3) !== null)
        compare(workspaces.itemAtIndex(0).color, bar.emptyColor)
        compare(workspaces.itemAtIndex(1).color, bar.activeColor)
        compare(workspaces.itemAtIndex(3).color, bar.occupiedColor)

        mouseMove(tray, tray.width / 2, tray.height / 2)
        tryCompare(trayGlyph.anchors, "horizontalCenterOffset", -3)
        mouseMove(clock, clock.width / 2, clock.height / 2)
        tryCompare(trayGlyph.anchors, "horizontalCenterOffset", 0)
        mouseClick(clock, clock.width / 2, clock.height / 2)
        compare(time.text, "11:27 PM")
        tryVerify(() => time.x === date.width + clock.spacing)
        tryCompare(clock, "width", time.width + date.width + clock.spacing)
        fuzzyCompare(clock.x + clock.width / 2, bar.width / 2, 1)
        verify(clock.x + clock.width < statuses.x, "12-hour clock and status group overlap")
        verify(workspaces.width >= workspaces.count * workspaces.cellWidth, "sample workspaces are clipped in 12-hour mode")
        bar.clockDate = new Date(2026, 11, 3, 9, 5)
        compare(time.text, "09:05 AM")
        keyClick(Qt.Key_T)
        compare(time.text, "09:05")
        bar.clockDate = new Date(2026, 11, 3, 23, 27)

        bar.occupiedWorkspaces = [7, 7, 5, 11]
        bar.activeWorkspace = 9
        compare(Array.from(bar.visibleWorkspaces), [1, 2, 3, 4, 5, 7, 9, 11])
        tryCompare(workspaces, "count", 8)
        tryVerify(() => {
            const active = workspaces.itemAtIndex(6)
            return active && active.x >= workspaces.contentX
                && active.x + active.width <= workspaces.contentX + workspaces.width
        })
        bar.activeWorkspace = 2
        bar.occupiedWorkspaces = [2, 4, 7]
        tryCompare(workspaces, "count", 6)
        tryCompare(workspaces, "contentX", 0)
        const image = grabImage(preview.contentItem)
        compare(image.pixel(0, 0), bar.color)
        compare(image.pixel(data.width - 1, 25), bar.color)
        compare(image.pixel(0, 26), preview.color)
    }
}
