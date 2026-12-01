import QtQuick
import QtTest
import qs.Core.Services as Services
import VisualOriginal as Original
import VisualAdapted as Adapted
import "paired_motion.js" as Motion

TestCase {
    id: test
    name: "IslandCenterDifferential"
    width: 760
    height: 300
    visible: true
    when: windowShown
    property var activePair: null

    Component {
        id: panel
        Item {
            property var widget: null
            implicitWidth: 288
            implicitHeight: 150
        }
    }

    QtObject {
        id: metrics
        function getTargetWidth(name, item, fallback) { return 320 }
        function getTargetHeight(name, item) { return 182 }
        function getTargetRadius(name) { return 32 }
        function getTargetPadding(name) { return 16 }
        function getContentWidth(name, item) { return 288 }
        function getContentHeight(name, item) { return 150 }
        function getComponent(name) { return panel }
        function compactResizable(name) { return false }
    }

    Component {
        id: host
        QtObject {
            property string activeIslandTarget: "center"
            property string effectivePanel: "calendar"
            property bool isOpen: false
            property bool isRemoving: false
            property bool isHostPanel: true
            property bool singlePill: false
            property real idleHeight: 36
            property real idleRadius: 18
            property real idleSpacing: 5
            property int closeCompletions: 0
            function triggerFocus() {}
            function checkFinishClosing() { closeCompletions++ }
        }
    }

    Component {
        id: reference
        Original.IslandCenterPill {
            islandComponents: metrics
            islandContainer: test
            notificationService: null
            enableShadow: false
        }
    }

    Component {
        id: preview
        Adapted.IslandCenterPartial {
            islandComponents: metrics
            islandContainer: test
            animationsEnabled: false
            enableShadow: false
        }
    }

    function cleanup() {
        if (activePair !== null) {
            activePair.a.destroy()
            activePair.b.destroy()
            wait(30)
            activePair.first.destroy()
            activePair.second.destroy()
            activePair = null
        }
        Services.HyprlandService.enableAnimations = false
    }

    function makePair() {
        const first = host.createObject(test)
        const second = host.createObject(test)
        const a = createTemporaryObject(reference, test, { enabled: false, islandBar: first })
        const b = createTemporaryObject(preview, test, { enabled: false, islandBar: second })
        verify(a !== null && b !== null)
        activePair = { a: a, b: b, first: first, second: second }
        return activePair
    }

    function open(p) {
        p.first.isRemoving = false
        p.second.isRemoving = false
        p.first.isOpen = true
        p.second.isOpen = true
    }

    function setProgress(p, progress) {
        p.a.openProgress = progress
        p.b.openProgress = progress
    }

    function beginClosing(p) {
        p.first.isRemoving = true
        p.second.isRemoving = true
        p.first.isOpen = false
        p.second.isOpen = false
    }

    function checkGeometry(p, progress, closing) {
        const tolerance = 0.0001
        const expectedWidth = p.a.idleW + (320 - p.a.idleW) * progress
        const panelSurface = p.a.activeItem.parent.parent
        const opacityStart = closing ? 0.4 : 0.2
        const scaleStart = closing ? 0.3 : 0.15
        const expectedOpacity = Math.max(0, (progress - opacityStart) / (1 - opacityStart))
        const expectedScale = 0.94 + 0.06 * Math.max(0, (progress - scaleStart) / (1 - scaleStart))
        fuzzyCompare(p.a.width, expectedWidth, tolerance)
        fuzzyCompare(p.b.width, expectedWidth, tolerance)
        fuzzyCompare(p.a.height, 36 + 146 * progress, tolerance)
        fuzzyCompare(p.b.height, p.a.height, tolerance)
        fuzzyCompare(p.a.radius, 18 + 14 * progress, tolerance)
        fuzzyCompare(p.b.radius, p.a.radius, tolerance)
        compare(p.a.x, Math.round((width - expectedWidth) / 2))
        compare(p.b.x, p.a.x)
        compare(p.b.transform[0].y, p.a.transform[0].y)
        compare(p.a.transform[0].y, 4)
        fuzzyCompare(panelSurface.opacity, expectedOpacity, tolerance)
        fuzzyCompare(p.b.panelOpacity, expectedOpacity, tolerance)
        fuzzyCompare(panelSurface.scale, expectedScale, tolerance)
        fuzzyCompare(p.b.panelScale, expectedScale, tolerance)
    }

    function test_landmarks() {
        const p = makePair()
        tryVerify(function() { return p.a.idleW > 20 && p.b.idleW > 20 })
        compare(p.a.idleW, p.b.idleW)
        compare(p.a.width, p.b.width)
        compare(p.a.activeItem, null)
        compare(p.b.activeItem, null)
        open(p)
        tryVerify(function() { return p.a.activeItem !== null && p.b.activeItem !== null })
        compare(p.a.activeItem.widget, p.first)
        compare(p.b.activeItem.widget, p.second)
        for (const progress of [0, 0.15, 0.2, 0.3, 0.4, 0.5, 0.85, 1]) {
            setProgress(p, progress)
            checkGeometry(p, progress, false)
        }
        beginClosing(p)
        for (const progress of [1, 0.85, 0.5, 0.4, 0.3, 0.2, 0.15, 0]) {
            setProgress(p, progress)
            checkGeometry(p, progress, true)
        }
        p.first.isRemoving = false
        p.second.isRemoving = false
        tryVerify(function() { return p.a.activeItem === null && p.b.activeItem === null })
    }

    function test_motion() {
        const p = makePair()
        Services.HyprlandService.enableAnimations = true
        p.b.animationsEnabled = true
        open(p)
        setProgress(p, 1)
        Motion.compareSamples(test, p, true)
        tryCompare(p.a, "openProgress", 1)
        tryCompare(p.b, "openProgress", 1)

        beginClosing(p)
        setProgress(p, 0)
        wait(65)
        verify(p.a.openProgress > 0 && p.a.openProgress < 1)
        verify(p.b.openProgress > 0 && p.b.openProgress < 1)
        open(p)
        setProgress(p, 1)
        tryCompare(p.a, "openProgress", 1)
        tryCompare(p.b, "openProgress", 1)
        compare(p.first.closeCompletions, 0)
        compare(p.second.closeCompletions, 0)

        beginClosing(p)
        setProgress(p, 0)
        Motion.compareSamples(test, p, false)
        tryCompare(p.a, "openProgress", 0)
        tryCompare(p.b, "openProgress", 0)
        tryCompare(p.first, "closeCompletions", 1)
        tryCompare(p.second, "closeCompletions", 1)
    }
}
