import QtQuick
import QtTest
import qs.Core
import VisualOriginal as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "LauncherResultDifferential"
    width: 1360
    height: 225
    visible: true
    when: windowShown

    property int allocation: 640

    Rectangle {
        anchors.fill: parent
        color: "#030107"

        Original.LauncherItemDelegate {
            id: reference
            x: 16
            y: 72
            width: test.allocation
            enabled: false
            modelData: ({
                type: "app",
                name: "Design Preview",
                subtitle: "A deliberately long synthetic subtitle for testing elision",
                actions: []
            })
            isCurrent: preview.selectedIndex === 0
        }

        Preview.Launcher {
            id: preview
            x: 685
            y: 20
            width: test.allocation
            query: "design"
            animationsEnabled: false
        }
    }

    SignalSpy { id: launchSpy; target: preview; signalName: "activationRequested" }

    function labelWith(item, text) {
        if (item.text === text)
            return item
        for (const child of item.children) {
            const label = labelWith(child, text)
            if (label)
                return label
        }
        return null
    }

    function matchLabel(source, lab) {
        verify(source && lab)
        compare(lab.fontInfo.family, source.fontInfo.family)
        compare(lab.font.pixelSize, source.font.pixelSize)
        compare(lab.font.weight, source.font.weight)
        tryCompare(source, "color", lab.color)
    }

    function test_roles_and_bounds_data() {
        return [{ tag: "640", width: 640 }, { tag: "260", width: 260 }]
    }

    function test_roles_and_bounds(data) {
        allocation = data.width
        preview.selectedIndex = 0
        const list = findChild(preview, "launcherList")
        tryVerify(() => list.itemAtIndex(0) !== null)
        const row = list.itemAtIndex(0)
        compare(preview.results.length, 1)
        compare(row.height, reference.height)
        const sourceTitle = labelWith(reference, reference.modelData.name)
        const title = labelWith(row, reference.modelData.name)
        const sourceSubtitle = labelWith(reference, reference.modelData.subtitle)
        const subtitle = labelWith(row, reference.modelData.subtitle)
        verify(sourceTitle && title && sourceSubtitle && subtitle)

        grabImage(test)
        verify(!title.truncated, "compact title should fit without ellipsis")
        if (allocation === 260)
            verify(subtitle.truncated)
        fuzzyCompare(subtitle.width, sourceSubtitle.width, 1)
        verify(title.x + title.width <= subtitle.x)
        verify(subtitle.mapToItem(row, subtitle.width, 0).x <= row.width - 15.5)

        launchSpy.clear()
        for (const selected of [true, false]) {
            preview.selectedIndex = selected ? 0 : -1
            compare(title.color, selected ? Theme.accent : Theme.fg)
            compare(title.font.bold, selected)
            matchLabel(sourceTitle, title)
            matchLabel(sourceSubtitle, subtitle)
        }
        compare(launchSpy.count, 0)
    }
}
