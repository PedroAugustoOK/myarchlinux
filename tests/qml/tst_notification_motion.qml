import QtQuick
import QtTest
import VisualOriginal as Original
import VisualAdapted as Adapted

TestCase {
    id: test
    name: "NotificationMotionDifferential"
    when: windowShown
    width: 860
    height: 120
    visible: true

    QtObject {
        id: service
        property QtObject activeList: QtObject {
            property var message: null
            readonly property int count: message === null ? 0 : 1
            property int removals: 0
            function get(index) {
                return index === 0 && message !== null ? { notifData: message } : null
            }
            function remove(index) {
                if (index === 0 && message !== null) {
                    message = null
                    ++removals
                }
            }
        }
    }

    Component {
        id: data
        QtObject {
            property string summary
            property bool popup: true
            property bool isLocked: false
            property int lockCalls: 0
            property int unlockCalls: 0
            readonly property real progress: 0.42
            function lock(scope) { isLocked = true; ++lockCalls }
            function unlock(scope) { isLocked = false; ++unlockCalls }
            readonly property int urgency: 1
            readonly property bool closed: false
            readonly property bool isTransient: false
        }
    }

    Original.BaseNotifLayer {
        id: reference
        width: 380
        height: 72
        notifProgress: 1
        notificationService: service
        enabled: false
    }

    Item {
        id: center
        x: 440
        width: reference.width
        height: reference.height
        enabled: false
        readonly property Item islandContainer: test
        readonly property real openProgress: 0
        readonly property real notifProgress: 1
        readonly property real osdProgress: 0
        readonly property bool hasActiveNotifications: adapted.notificationActive

        Adapted.TransientOverlay {
            id: adapted
            anchors.fill: parent
            center: center
        }
    }

    function showMessage(summary) {
        const message = createTemporaryObject(data, test, { summary: summary })
        verify(message !== null)
        service.activeList.message = message
        adapted.showNotification("", summary, "", false)
        compare(reference.currentNotifData, message)
        return message
    }

    function referenceSlots() {
        const slots = reference.children.filter(function(item) {
            return item.children.length === 1
                && item.children[0].objectName === "fixtureNotificationBody"
        })
        compare(slots.length, 2)
        return slots
    }

    function checkInitialPositions(a, b, direction) {
        compare(a.opacity, 0)
        compare(b.opacity, 0)
        compare(a.scale, 0.98)
        compare(b.scale, 0.98)
        compare(a.transform[0].y, direction * 4)
        compare(b.slide, 4)
    }

    function checkMotion(originalIncoming, adaptedIncoming, originalOutgoing, adaptedOutgoing, direction) {
        checkInitialPositions(originalIncoming, adaptedIncoming, direction)
        let enteringSamples = 0
        let leavingSamples = 0
        let directionalSamples = 0
        for (let index = 0; index < 20; ++index) {
            wait(20)
            const entering = originalIncoming.opacity
            const leaving = originalOutgoing.opacity
            const incomingY = originalIncoming.transform[0].y
            fuzzyCompare(adaptedIncoming.opacity, entering, 0.09)
            fuzzyCompare(adaptedOutgoing.opacity, leaving, 0.09)
            fuzzyCompare(adaptedIncoming.scale, originalIncoming.scale, 0.004)
            fuzzyCompare(adaptedOutgoing.scale, originalOutgoing.scale, 0.004)
            fuzzyCompare(adaptedIncoming.slide, direction * incomingY, 0.45)
            fuzzyCompare(adaptedOutgoing.slide, originalOutgoing.transform[0].y, 0.45)
            if (entering > 0.02 && entering < 0.98)
                ++enteringSamples
            if (leaving > 0.02 && leaving < 0.98)
                ++leavingSamples
            if (entering > 0.05 && incomingY * direction > 0.2 && adaptedIncoming.slide > 0.2)
                ++directionalSamples
        }
        verify(enteringSamples >= 2)
        verify(leavingSamples >= 2)
        verify(directionalSamples >= 2)
        tryVerify(function() {
            return originalIncoming.opacity === 1 && adaptedIncoming.opacity === 1
                && originalIncoming.scale === 1 && adaptedIncoming.scale === 1
                && originalIncoming.transform[0].y === 0 && adaptedIncoming.slide === 0
                && originalOutgoing.opacity === 0 && adaptedOutgoing.opacity === 0
                && originalOutgoing.scale === 0.98 && adaptedOutgoing.scale === 0.98
                && originalOutgoing.transform[0].y === -4 && adaptedOutgoing.slide === -4
        })
    }

    function test_replacement() {
        const [originalA, originalB] = referenceSlots()
        const adaptedA = findChild(adapted, "notificationSlotA")
        const adaptedB = findChild(adapted, "notificationSlotB")
        verify(adaptedA !== null && adaptedB !== null)

        const first = showMessage("First")
        compare(reference.notifDataA, first)
        compare(reference.activeSlot, "A")
        compare(adapted.slotBActive, false)
        compare(originalA.opacity, 1)
        compare(adaptedA.opacity, 1)

        const second = showMessage("Second")
        compare(reference.notifDataB, second)
        compare(reference.activeSlot, "B")
        compare(adapted.slotBActive, true)
        checkMotion(originalB, adaptedB, originalA, adaptedA, 1)

        const third = showMessage("Third")
        compare(reference.notifDataA, third)
        compare(reference.activeSlot, "A")
        compare(adapted.slotBActive, false)
        checkMotion(originalA, adaptedA, originalB, adaptedB, -1)

        service.activeList.message = null
        adapted.clear()
    }

    function cleanup() {
        mouseMove(test, 420, 100)
        reference.enabled = false
        center.enabled = false
        service.activeList.message = null
        service.activeList.removals = 0
        reference.notifDataA = null
        reference.notifDataB = null
        reference.activeSlot = "A"
        reference.effectiveHover = false
        adapted.clear()
    }

    function test_hover_timing() {
        mouseMove(test, 420, 100)
        reference.enabled = true
        const message = createTemporaryObject(data, test, { summary: "Synthetic hover" })
        verify(message)
        service.activeList.message = message
        mouseMove(reference, 180, 30)
        tryCompare(reference, "effectiveHover", true)
        verify(message.isLocked)
        compare(message.lockCalls, 1)
        compare(reference.remainingTimeRatio, 1)

        mouseMove(test, 420, 100)
        wait(200)
        verify(reference.effectiveHover && message.isLocked)
        compare(message.unlockCalls, 0)
        tryCompare(reference, "effectiveHover", false, 300)
        compare(message.unlockCalls, 1)
        verify(!message.isLocked)
        compare(reference.remainingTimeRatio, message.progress)

        center.enabled = true
        adapted.showNotification("Example", "Synthetic hover", "Fixture", false)
        tryVerify(() => adapted.remainingRatio < 1, 250)
        mouseMove(center, 180, 30)
        tryCompare(adapted, "effectiveHover", true)
        const held = adapted.remainingRatio
        const fill = findChild(adapted, "notificationTimerFill")
        verify(fill && fill.visible)
        fuzzyCompare(fill.width / fill.parent.width, held, 0.001)
        wait(80)
        compare(adapted.remainingRatio, held)

        mouseMove(test, 420, 100)
        wait(200)
        verify(adapted.effectiveHover)
        compare(adapted.remainingRatio, held)
        tryCompare(adapted, "effectiveHover", false, 300)
        tryVerify(() => adapted.remainingRatio < held, 250)
        verify(adapted.notificationActive)
    }

    function holdHorizontalDrag(widget, distance) {
        mousePress(widget, 100, 30, Qt.LeftButton)
        mouseMove(widget, 123, 30, 0, Qt.LeftButton)
        mouseMove(widget, 100 + distance, 30, 20, Qt.LeftButton)
    }

    function releaseHorizontalDrag(widget, distance) {
        mouseRelease(widget, 100 + distance, 30, Qt.LeftButton)
    }

    function test_horizontal_drag() {
        mouseMove(test, 420, 100)
        reference.enabled = true
        const message = createTemporaryObject(data, test, { summary: "Synthetic drag" })
        verify(message)
        service.activeList.message = message
        const threshold = reference.width / 4
        compare(threshold, 95)
        const shortDrag = 60
        const longDrag = 150

        holdHorizontalDrag(reference, shortDrag)
        verify(reference.dragOffset > 10 && reference.dragOffset < threshold)
        releaseHorizontalDrag(reference, shortDrag)
        tryCompare(reference, "dragOffset", 0)
        compare(service.activeList.message, message)
        compare(service.activeList.removals, 0)

        holdHorizontalDrag(reference, longDrag)
        verify(reference.dragOffset > threshold)
        releaseHorizontalDrag(reference, longDrag)
        tryCompare(service.activeList, "count", 0)
        compare(service.activeList.removals, 1)
        compare(reference.dragOffset, 0)

        mouseMove(test, 420, 100)
        center.enabled = true
        adapted.showNotification("Example", "Synthetic drag", "Fixture", false)
        holdHorizontalDrag(center, shortDrag)
        verify(adapted.dragOffset > 10 && adapted.dragOffset < threshold)
        releaseHorizontalDrag(center, shortDrag)
        tryCompare(adapted, "dragOffset", 0)
        verify(adapted.notificationActive && !adapted.removing)

        holdHorizontalDrag(center, longDrag)
        verify(adapted.dragOffset > threshold)
        releaseHorizontalDrag(center, longDrag)
        tryCompare(adapted, "notificationActive", false)
        compare(adapted.dragOffset, 0)
    }

    function holdUpwardDrag(widget) {
        mousePress(widget, 180, 58, Qt.LeftButton)
        mouseMove(widget, 180, 39, 0, Qt.LeftButton)
        mouseMove(widget, 180, 18, 20, Qt.LeftButton)
    }

    function test_upward_drag() {
        mouseMove(test, 420, 100)
        reference.enabled = true
        const message = createTemporaryObject(data, test, { summary: "Synthetic upward drag" })
        verify(message)
        service.activeList.message = message
        mouseMove(reference, 180, 58)
        tryCompare(reference, "effectiveHover", true)
        holdUpwardDrag(reference)
        verify(reference.effectiveHover && message.isLocked)
        verify(!reference.isRemovingNotif)
        compare(reference.dragOffset, 0)
        mouseRelease(reference, 180, 18, Qt.LeftButton)
        verify(reference.hasActiveNotifications)
        compare(service.activeList.removals, 0)

        mouseMove(test, 420, 100)
        center.enabled = true
        adapted.showNotification("Example", "Synthetic upward drag", "Fixture", false)
        mouseMove(center, 180, 58)
        tryCompare(adapted, "effectiveHover", true)
        holdUpwardDrag(center)
        verify(adapted.removing)
        compare(adapted.dragOffset, 0)
        mouseRelease(center, 180, 18, Qt.LeftButton)
        tryCompare(adapted, "notificationActive", false, 500)
        verify(!adapted.removing)
    }
}
