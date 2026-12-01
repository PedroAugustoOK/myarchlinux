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
            function get(index) {
                return index === 0 && message !== null ? { notifData: message } : null
            }
        }
    }

    Component {
        id: data
        QtObject {
            property string summary
            property bool popup: true
            readonly property bool isLocked: false
            readonly property int urgency: 1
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
}
