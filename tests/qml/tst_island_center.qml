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
        Services.OsdService.isOpen = false
        Services.OsdService.showProgress = true
        Services.OsdService.isMuted = false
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

    function findVisibleText(item, value) {
        if (item.visible && item.text === value)
            return item
        for (const child of item.children) {
            const match = findVisibleText(child, value)
            if (match)
                return match
        }
        return null
    }

    function progressOsd(level) {
        const p = makePair()
        const service = Services.OsdService
        service.icon = "volume"
        service.title = "Volume"
        service.valueText = "42%"
        service.level = level
        service.isOpen = true
        p.b.transientState.showOsd("Volume", "42%", level, false, true, "♫", 5000)
        tryCompare(p.a, "width", 260)
        tryCompare(p.b, "width", 260)
        const sourceValue = findVisibleText(p.a, "42%")
        verify(sourceValue !== null)
        const sourceTrack = sourceValue.parent.children.find(child => child.radius === 2.5)
        verify(sourceTrack !== undefined)
        const previewTrack = findChild(p.b, "osdTrack")
        const previewFill = findChild(p.b, "osdFill")
        return {
            p: p,
            sourceMark: sourceValue.parent.children.find(child => child.icon === "volume"),
            sourceValue: sourceValue,
            sourceTrack: sourceTrack,
            sourceFill: sourceTrack.children[0],
            previewMark: findChild(p.b, "osdProgressMark"),
            previewValue: findChild(p.b, "osdValue"),
            previewTrack: previewTrack,
            previewFill: previewFill,
        }
    }

    function test_progress_osd_geometry() {
        const osd = progressOsd(0.42)
        compare(osd.p.a.height, 36)
        compare(osd.p.b.height, 36)
        compare(osd.p.a.x, osd.p.b.x)
        compare(osd.sourceMark.width, 14)
        verify(osd.previewMark !== null)
        compare(osd.previewMark.width, osd.sourceMark.width)
        compare(osd.previewTrack.width, osd.sourceTrack.width)
        compare(osd.previewTrack.height, osd.sourceTrack.height)
        compare(osd.previewTrack.color, osd.sourceTrack.color)
        compare(osd.previewValue.fontInfo.family, osd.sourceValue.fontInfo.family)
        compare(osd.previewValue.font.pixelSize, osd.sourceValue.font.pixelSize)
        compare(osd.previewValue.font.weight, osd.sourceValue.font.weight)
        tryVerify(() => Math.abs(osd.sourceFill.width / osd.sourceTrack.width - 0.42) < 0.001)
        fuzzyCompare(osd.previewFill.width, osd.sourceFill.width, 0.3)
        compare(osd.previewFill.color, osd.sourceFill.color)
        compare(osd.previewValue.color, osd.sourceValue.color)

        Services.OsdService.isMuted = true
        osd.p.b.transientState.muted = true
        compare(osd.previewMark.color, osd.sourceMark.iconColor)
        compare(osd.previewValue.color, osd.sourceValue.color)
        compare(osd.previewFill.color, osd.sourceFill.color)
    }

    function test_progress_osd_motion() {
        const osd = progressOsd(0)
        Services.HyprlandService.enableAnimations = true
        osd.p.b.animationsEnabled = true
        Services.OsdService.level = 1
        osd.p.b.transientState.level = 1
        let interior = 0
        for (let sample = 0; sample < 9; ++sample) {
            wait(20)
            const reference = osd.sourceFill.width / osd.sourceTrack.width
            const preview = osd.previewFill.width / osd.previewTrack.width
            if (reference > 0.05 && reference < 0.95)
                ++interior
            fuzzyCompare(preview, reference, 0.16)
        }
        verify(interior >= 2)
        tryCompare(osd.previewFill, "width", osd.previewTrack.width)

        osd.p.b.transientState.level = 0
        tryVerify(() => osd.previewFill.width > 0 && osd.previewFill.width < osd.previewTrack.width, 80)
        osd.p.b.animationsEnabled = false
        wait(17)
        compare(osd.previewFill.width, 0)
    }

    function sampleOsdCapsule(osd, opening) {
        const { p, sourceTrack } = osd
        const sourceLayer = sourceTrack.parent.parent
        let previous = p.a.osdProgress
        let interior = 0
        for (let sample = 0; sample < 14; ++sample) {
            wait(20)
            const original = p.a.osdProgress
            const preview = p.b.osdProgress
            if (original > 0.02 && original < 0.98 && original !== previous)
                ++interior
            verify(opening ? original >= previous : original <= previous)
            previous = original
            fuzzyCompare(preview, original, 0.08)
            fuzzyCompare(p.a.width, p.a.idleW + (260 - p.a.idleW) * original, 0.02)
            fuzzyCompare(p.b.width, p.b.idleW + (260 - p.b.idleW) * preview, 0.02)
            fuzzyCompare(p.b.transientState.osdOpacity, sourceLayer.opacity, 0.1)
            compare(p.a.height, p.b.height)
            compare(p.a.radius, p.b.radius)
        }
        verify(interior >= 2)
        const target = opening ? 1 : 0
        tryCompare(p.a, "osdProgress", target)
        tryCompare(p.b, "osdProgress", target)
    }

    function test_progress_osd_capsule_trajectories() {
        const osd = progressOsd(0.42)
        const { p } = osd
        Services.OsdService.isOpen = false
        p.b.transientState.clear()
        compare(p.a.osdProgress, 0)
        compare(p.b.osdProgress, 0)

        Services.HyprlandService.enableAnimations = true
        p.b.animationsEnabled = true
        Services.OsdService.isOpen = true
        p.b.transientState.showOsd("Volume", "42%", 0.42, false, true, "♫", 5000)
        sampleOsdCapsule(osd, true)
        compare(p.b.width, 260)
        tryCompare(p.a.transform[0], "y", 4)
        tryCompare(p.b.transform[0], "y", 4)

        Services.OsdService.isOpen = false
        p.b.transientState.clear()
        sampleOsdCapsule(osd, false)
        compare(p.a.width, p.b.width)
        compare(p.b.width, p.b.idleW)
        compare(p.b.transientState.osdOpacity, 0)

        p.b.transientState.showOsd("Volume", "42%", 0.42, false, true, "♫", 5000)
        tryCompare(p.b, "osdProgress", 1)
        p.b.transientState.clear()
        tryVerify(() => p.b.osdProgress > 0.05 && p.b.osdProgress < 0.95, 180)
        p.b.animationsEnabled = false
        wait(20)
        compare(p.b.osdProgress, 0)
        compare(p.b.width, p.b.idleW)
        compare(p.b.transientState.osdOpacity, 0)
    }

    function test_discrete_osd_data() {
        return [
            { tag: "caps-lock", title: "Caps Lock", value: "Enabled", muted: false },
            { tag: "touchpad", title: "Touchpad", value: "Disabled", muted: true },
        ]
    }

    function test_discrete_osd(data) {
        const p = makePair()
        const service = Services.OsdService
        service.showProgress = false
        service.icon = "keyboard"
        service.title = data.title
        service.valueText = data.value
        service.isMuted = data.muted
        service.isOpen = true
        p.b.transientState.showOsd(data.title, data.value, 0, data.muted, false, "⇧", 5000)
        tryVerify(() => p.a.width === p.b.width && p.b.width > 100)
        compare(p.a.height, 36)
        compare(p.b.height, 36)
        compare(p.b.x, p.a.x)

        const sourceTitle = findVisibleText(p.a, data.title)
        const sourceValue = findVisibleText(p.a, data.value)
        const mark = sourceTitle.parent.children.find(child => child.icon === "keyboard")
        const previewMark = findChild(p.b, "osdDiscreteMark")
        const previewTitle = findChild(p.b, "osdTitle")
        const previewValue = findChild(p.b, "osdBadgeText")
        const badge = findChild(p.b, "osdBadge")
        verify(sourceTitle && sourceValue && mark && previewMark && previewTitle && previewValue && badge)
        compare(previewMark.width, mark.width)
        compare(previewMark.color, mark.iconColor)
        compare(badge.width, sourceValue.parent.width)
        compare(badge.height, 18)
        compare(badge.height, sourceValue.parent.height)
        compare(badge.radius, sourceValue.parent.radius)
        compare(badge.color, sourceValue.parent.color)
        compare(badge.border.color, sourceValue.parent.border.color)
        for (const [first, second] of [[sourceTitle, previewTitle], [sourceValue, previewValue]]) {
            compare(first.fontInfo.family, second.fontInfo.family)
            compare(first.font.pixelSize, second.font.pixelSize)
            compare(first.font.weight, second.font.weight)
            compare(first.color, second.color)
            fuzzyCompare(first.paintedHeight, second.paintedHeight, 0.5)
            fuzzyCompare(first.paintedWidth, second.paintedWidth, 0.5)
        }
        console.log("Discrete OSD capsule width", data.tag, p.b.width)
    }
}
