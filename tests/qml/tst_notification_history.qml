import QtQuick
import QtTest
import VisualOriginal as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "NotificationHistoryDifferential"
    width: 880
    height: 480
    visible: true
    when: windowShown
    property int panelWidth: 400
    property var entries: []

    QtObject {
        id: history
        property var historyList: QtObject {
            readonly property int count: test.entries.length
            function get(index) { return { notifData: test.entries[index] } }
        }
        property bool dndEnabled: false
    }

    QtObject {
        id: labState
        property var history: test.entries
        property bool dnd: false
        property double now: 10000
    }

    Rectangle {
        anchors.fill: parent
        color: "#030107"

        Original.NotificationCenter {
            id: reference
            x: 20
            y: 15
            width: test.panelWidth
            height: implicitHeight
            enabled: false
            notificationService: history
        }

        Preview.NotificationCenter {
            id: preview
            x: 450
            y: 15
            width: test.panelWidth
            height: implicitHeight
            enabled: false
            state: labState
            animationsEnabled: false
        }
    }

    function cleanup() {
        entries = []
    }

    function labelWith(item, text) {
        if (item.text === text)
            return item
        for (const child of item.children) {
            const found = labelWith(child, text)
            if (found)
                return found
        }
        return null
    }

    function brightestRed(image, label) {
        const point = label.mapToItem(test, 0, 0)
        let peak = 0
        for (let y = 0; y < Math.ceil(label.paintedHeight); ++y)
            for (let x = 0; x < Math.ceil(label.paintedWidth); ++x)
                peak = Math.max(peak, image.red(Math.floor(point.x) + x, Math.floor(point.y) + y))
        verify(peak > 55, "visible ink for " + label.text)
        return peak
    }

    function matchLabel(image, text) {
        const source = labelWith(reference, text)
        const lab = labelWith(preview, text)
        verify(source && lab && source.visible && lab.visible, text)
        compare(lab.fontInfo.family, source.fontInfo.family, text)
        compare(lab.font.pixelSize, source.font.pixelSize, text)
        compare(lab.font.weight, source.font.weight, text)
        compare(lab.color, source.color, text)
        fuzzyCompare(lab.paintedWidth, source.paintedWidth, 0.5, text)
        fuzzyCompare(lab.paintedHeight, source.paintedHeight, 0.5, text)
        const left = lab.mapToItem(preview, 0, 0).x
        verify(left >= 0 && left + lab.paintedWidth <= preview.width, text + " fits the lab panel")
        fuzzyCompare(brightestRed(image, lab), brightestRed(image, source), 2, text)
    }

    function test_text_roles_data() {
        return [{ tag: "400", width: 400 }, { tag: "260", width: 260 }]
    }

    function test_text_roles(data) {
        panelWidth = data.width
        const emptyTitle = "All caught up!"
        const emptyDetail = "No new notifications at the moment."
        const sourceEmpty = labelWith(reference, emptyTitle).parent
        const labEmpty = labelWith(preview, emptyTitle).parent
        const synthetic = [
            { appName: "Example Mail", summary: "First",
              body: "Synthetic message", notificationId: 1, timestamp: 5000 },
            { appName: "Example Calendar", summary: "Second",
              body: "Synthetic reminder", notificationId: 2, timestamp: 6000 }
        ]

        for (const [count, caption] of [
            [0, "All caught up"], [1, "1 active notification"], [2, "2 active notifications"]
        ]) {
            entries = synthetic.slice(0, count)
            const isEmpty = count === 0
            tryCompare(sourceEmpty, "visible", isEmpty)
            compare(labEmpty.visible, isEmpty)
            if (isEmpty)
                tryCompare(sourceEmpty, "opacity", 1)
            const image = grabImage(test)
            matchLabel(image, "Notifications")
            matchLabel(image, caption)
            if (isEmpty) {
                matchLabel(image, emptyTitle)
                matchLabel(image, emptyDetail)
            }
        }
    }
}
