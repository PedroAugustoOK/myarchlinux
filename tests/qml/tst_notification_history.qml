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
    property var sourceEntries: entries

    QtObject {
        id: history
        property var historyList: QtObject {
            readonly property int count: test.sourceEntries.length
            function get(index) { return { notifData: test.sourceEntries[index] } }
        }
        property bool dndEnabled: false
        property int clearCalls: 0
        property int clearSize: 0

        function clearHistory() {
            clearSize = test.sourceEntries.length
            ++clearCalls
            test.sourceEntries = []
        }
    }

    QtObject {
        id: labState
        property var history: test.entries
        property bool dnd: false
        property double now: 10000
    }

    Component {
        id: sourceGroupFixture

        Original.NotificationGroupDelegate {
            width: test.panelWidth
            notificationService: history
            currentTime: labState.now
        }
    }

    Component {
        id: sourceNotificationFixture

        QtObject {
            required property string appName
            required property string summary
            required property string body
            required property int notificationId
            required property double timestamp
        }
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
        preview.animationsEnabled = false
        preview.expandedGroups = ({})
        reference.isClearingAll = false
        entries = []
        labState.history = Qt.binding(() => entries)
        sourceEntries = Qt.binding(() => entries)
        history.clearCalls = 0
        history.clearSize = 0
    }

    function findMatching(item, predicate) {
        if (predicate(item))
            return item
        for (const child of item.children) {
            const found = findMatching(child, predicate)
            if (found)
                return found
        }
        return null
    }

    function labelWith(item, text) {
        return findMatching(item, child => child.text === text)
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

    function compareFade(source, lab, target) {
        let previous = source.opacity
        let interior = 0
        for (let sample = 0; sample < 21; ++sample) {
            wait(16)
            const opacity = source.opacity
            fuzzyCompare(lab.opacity, opacity, 0.08)
            verify(target === 1 ? opacity >= previous : opacity <= previous)
            if (opacity !== previous && opacity > 0.01 && opacity < 0.99)
                ++interior
            previous = opacity
            if (opacity === target && lab.opacity === target)
                break
        }
        verify(interior >= 2, "fade exposes at least two interior samples")
        compare(source.opacity, target)
        compare(lab.opacity, target)
        compare(source.visible, target === 1)
        compare(lab.visible, target === 1)
    }

    function test_empty_fade() {
        panelWidth = 260
        const source = labelWith(reference, "All caught up!").parent
        const lab = labelWith(preview, "All caught up!").parent
        const oneEntry = [{
            appName: "Example Mail", summary: "First", body: "Synthetic message",
            notificationId: 1, timestamp: 5000
        }]
        tryCompare(source, "opacity", 1)
        compare(lab.opacity, 1)
        preview.animationsEnabled = true

        entries = oneEntry
        compareFade(source, lab, 0)
        entries = []
        compareFade(source, lab, 1)

        entries = oneEntry
        tryVerify(() => source.opacity > 0.2 && source.opacity < 0.8, 150)
        const before = source.opacity
        fuzzyCompare(lab.opacity, before, 0.08)
        entries = []
        fuzzyCompare(source.opacity, before, 0.01)
        fuzzyCompare(lab.opacity, before, 0.08)
        compareFade(source, lab, 1)

        preview.animationsEnabled = false
        entries = oneEntry
        compare(lab.opacity, 0)
        verify(!lab.visible)
        entries = []
        compare(lab.opacity, 1)
        verify(lab.visible)
    }

    function historyListIn(item) {
        if (item.contentItem && item.model !== undefined)
            return item
        for (const child of item.children) {
            const list = historyListIn(child)
            if (list)
                return list
        }
        return null
    }

    function compareChevronMotion(source, lab, target) {
        const increasing = target > source.rotation
        let previous = source.rotation
        let maxGap = 0
        let interior = 0
        for (let sample = 0; sample < 24; ++sample) {
            wait(16)
            const angle = source.rotation
            verify(increasing ? angle >= previous : angle <= previous)
            maxGap = Math.max(maxGap, Math.abs(angle - lab.rotation))
            fuzzyCompare(lab.rotation, angle, 12, "paired chevron angle")
            if (angle !== previous && angle > 0 && angle < 180)
                ++interior
            previous = angle
            if (angle === target && lab.rotation === target)
                break
        }
        verify(interior >= 2, "the source chevron visits intermediate angles")
        compare(source.rotation, target)
        compare(lab.rotation, target)
        console.info("History chevron target", target, "interior", interior, "largest angle gap", maxGap)
    }

    function test_group_chevron_motion() {
        entries = [
            { appName: "Example Mail", summary: "First", notificationId: 1, timestamp: 5000 },
            { appName: "Example Mail", summary: "Second", notificationId: 2, timestamp: 6000 }
        ]
        const key = "example mail"
        compare(reference.groupedModel.length, 1)
        const group = createTemporaryObject(sourceGroupFixture, test, { groupData: reference.groupedModel[0] })
        verify(group)
        compare(group.notificationCount, 2)
        const labList = findChild(preview, "historyList")
        tryVerify(() => labList.itemAtIndex(0) !== null)
        const source = findMatching(group, item => item.icon === "chevron-down")
        const lab = findChild(labList.itemAtIndex(0), "groupChevron")
        verify(source && lab)
        compare(source.rotation, 0)
        compare(lab.rotation, 0)
        preview.animationsEnabled = true

        group.expanded = true
        preview.toggleGroup(key)
        compareChevronMotion(source, lab, 180)
        group.expanded = false
        preview.toggleGroup(key)
        compareChevronMotion(source, lab, 0)

        preview.animationsEnabled = false
        preview.toggleGroup(key)
        compare(lab.rotation, 180)
        preview.toggleGroup(key)
        compare(lab.rotation, 0)
    }

    function exposedChildHeight(child, clip) {
        const top = child.mapToItem(clip, 0, 0).y
        return Math.max(0, Math.min(child.height, clip.height - top))
    }

    function compareChildReveal(pair, expanding, reversing = false) {
        const { sourceChild, sourceClip, labChild, labClip, trigger } = pair
        const childHeight = labChild.height
        const sourceTarget = expanding ? childHeight + 1 : 0
        const labTarget = expanding ? childHeight : 0
        let previousSource = sourceClip.height
        let previousLab = labClip.height
        let partialSamples = 0
        let maxClipGap = 0
        let maxExposureGap = 0
        const sourceChanges = []
        const labChanges = []
        let started
        const recordSource = () => sourceChanges.push([Date.now() - started, sourceClip.height])
        const recordLab = () => labChanges.push([Date.now() - started, labClip.height])
        sourceClip.heightChanged.connect(recordSource)
        labClip.heightChanged.connect(recordLab)
        started = Date.now()
        const labTrigger = trigger(expanding) - started
        if (reversing) {
            compare(sourceClip.height, previousSource, "source clip keeps its height at reversal")
            compare(labClip.height, previousLab, "lab clip keeps its height at reversal")
            console.info("History child reveal reversal", expanding ? "expand" : "collapse",
                         "source height", previousSource, "lab height", previousLab)
        }
        for (let sample = 0; sample < 24; ++sample) {
            wait(16)
            const sourceHeight = sourceClip.height
            const labHeight = labClip.height
            const sourceExposed = exposedChildHeight(sourceChild, sourceClip)
            const labExposed = exposedChildHeight(labChild, labClip)
            verify(sourceChild.visible && labChild.visible, "clipping controls the reveal")
            verify(expanding ? sourceHeight >= previousSource : sourceHeight <= previousSource)
            verify(expanding ? labHeight >= previousLab : labHeight <= previousLab)
            if (sourceHeight !== previousSource && sourceExposed > 0 && sourceExposed < childHeight
                    && labExposed > 0 && labExposed < childHeight)
                ++partialSamples
            maxClipGap = Math.max(maxClipGap, Math.abs(sourceHeight - labHeight))
            maxExposureGap = Math.max(maxExposureGap, Math.abs(sourceExposed - labExposed))
            previousSource = sourceHeight
            previousLab = labHeight
            if (sourceHeight === sourceTarget && labHeight === labTarget)
                break
        }
        sourceClip.heightChanged.disconnect(recordSource)
        labClip.heightChanged.disconnect(recordLab)
        verify(partialSamples >= 2, "both children are partially exposed at multiple samples")
        compare(sourceClip.height, sourceTarget)
        compare(labClip.height, labTarget)
        compare(exposedChildHeight(sourceChild, sourceClip), expanding ? childHeight : 0)
        compare(exposedChildHeight(labChild, labClip), expanding ? childHeight : 0)
        console.info("History child reveal", expanding ? "expand" : "collapse",
                     "partial samples", partialSamples, "largest clip gap", maxClipGap,
                     "largest exposure gap", maxExposureGap)
        console.info("History child reveal trace", expanding ? "expand" : "collapse",
                     JSON.stringify({ labTrigger, sourceChanges, labChanges }))
    }

    function createPairedChildReveal() {
        panelWidth = 260
        entries = [
            { appName: "Example Mail", summary: "First", body: "Synthetic message",
              notificationId: 1, timestamp: 5000 },
            { appName: "Example Mail", summary: "Second", body: "Synthetic reminder",
              notificationId: 2, timestamp: 6000 }
        ]
        // The source omits its latest row by object identity.
        sourceEntries = entries.map(entry => createTemporaryObject(sourceNotificationFixture, test, entry))
        const group = createTemporaryObject(sourceGroupFixture, test, { groupData: reference.groupedModel[0] })
        verify(group)
        compare(group.restItems.map(item => item.notificationId), [1])
        const labList = findChild(preview, "historyList")
        tryVerify(() => labList.itemAtIndex(0) !== null)
        const labGroup = labList.itemAtIndex(0)
        const sourceChild = findMatching(group, item => item.flat === true && item.notifData?.notificationId === 1)
        const labChild = findMatching(labGroup, item => item.notification?.notificationId === 1)
        verify(sourceChild && labChild)
        tryVerify(() => labChild.height > 0)
        // Match the inert source row to the laid-out synthetic laboratory row.
        sourceChild.height = labChild.height
        const sourceColumn = sourceChild.parent.parent
        const labColumn = labChild.parent
        const sourceClip = sourceColumn.parent
        const labClip = labColumn.parent
        // Let the positioners update the animation targets after matching heights.
        tryCompare(sourceColumn, "implicitHeight", labChild.height + 1)
        tryCompare(labColumn, "implicitHeight", labChild.height)
        verify(sourceClip.clip && labClip.clip)
        compare(sourceClip.width, panelWidth)
        compare(labClip.width, panelWidth)
        compare(sourceChild.height, labChild.height)
        compare(sourceChild.mapToItem(sourceClip, 0, 0).y, 1)
        compare(labChild.mapToItem(labClip, 0, 0).y, 0)
        compare(sourceClip.height, 0)
        compare(labClip.height, 0)
        compare(exposedChildHeight(sourceChild, sourceClip), 0)
        compare(exposedChildHeight(labChild, labClip), 0)
        console.info("History child reveal width", panelWidth, "matched child height", labChild.height,
                     "column heights before trigger", sourceColumn.implicitHeight, labColumn.implicitHeight)

        preview.animationsEnabled = true
        const trigger = expanding => {
            group.expanded = expanding
            const labTrigger = Date.now()
            preview.toggleGroup(labGroup.groupData.key)
            return labTrigger
        }
        return { sourceChild, sourceClip, labChild, labClip, trigger }
    }

    function test_group_child_clipping() {
        const pair = createPairedChildReveal()
        compareChildReveal(pair, true)
        compareChildReveal(pair, false)
    }

    function test_group_child_reversal_data() {
        return [
            { tag: "collapse-during-expansion", reopen: false },
            { tag: "expand-during-collapse", reopen: true }
        ]
    }

    function test_group_child_reversal(data) {
        const pair = createPairedChildReveal()
        const height = pair.labChild.height
        if (data.reopen) {
            pair.trigger(true)
            tryCompare(pair.sourceClip, "height", height + 1)
            tryCompare(pair.labClip, "height", height)
        }
        pair.trigger(!data.reopen)
        const partlyRevealed = (child, clip) => {
            const exposed = exposedChildHeight(child, clip)
            return exposed > height * 0.2 && exposed < height * 0.9
        }
        tryVerify(() => partlyRevealed(pair.sourceChild, pair.sourceClip)
                        && partlyRevealed(pair.labChild, pair.labClip), 300)
        compareChildReveal(pair, data.reopen, true)
    }

    function test_clear_all_motion() {
        panelWidth = 260
        entries = [
            { appName: "Example Mail", summary: "First", notificationId: 1, timestamp: 5000 },
            { appName: "Example Calendar", summary: "Second", notificationId: 2, timestamp: 6000 }
        ]
        sourceEntries = entries.slice()
        preview.animationsEnabled = true
        const source = historyListIn(reference).parent
        const lab = findChild(preview, "historyList")
        verify(source.visible && lab.visible)
        compare(source.opacity, 1)
        compare(lab.opacity, 1)

        reference.startClearAllAnimation()
        preview.clearAll()
        verify(reference.isClearingAll && preview.isClearingAll)
        compare(findChild(preview, "historyCount").text, "2 active notifications")
        verify(labelWith(reference, "All caught up").visible)
        let interior = 0
        let opacityGap = 0
        let labSlide = 0
        for (let sample = 0; sample < 5; ++sample) {
            wait(16)
            if (source.opacity > 0 && source.opacity < 1 && lab.opacity > 0 && lab.opacity < 1)
                ++interior
            fuzzyCompare(lab.scale, source.scale, 0.015)
            fuzzyCompare(source.x, 0, 0.5)
            verify(lab.x >= labSlide && lab.x <= 40)
            labSlide = lab.x
            opacityGap = Math.max(opacityGap, source.opacity - lab.opacity)
        }
        verify(interior >= 2)
        verify(source.scale < 1 && lab.scale < 1)
        verify(labSlide > 12 && opacityGap > 0.05)

        const arrival = { appName: "Example Tasks", summary: "New entry", notificationId: 3, timestamp: 7000 }
        entries = entries.concat([arrival])
        sourceEntries = sourceEntries.concat([arrival])
        compare(reference.historyCount, 3)
        compare(findChild(preview, "historyCount").text, "3 active notifications")

        tryCompare(history, "clearCalls", 1, 600)
        compare(history.clearSize, 3)
        compare(reference.historyCount, 0)
        verify(!reference.isClearingAll)
        tryCompare(preview, "isClearingAll", false, 600)
        compare(labState.history.map(entry => entry.notificationId), [3])
        compare(findChild(preview, "historyCount").text, "1 active notification")
        tryCompare(lab, "opacity", 1, 600)
        verify(lab.visible)
    }
}
