import QtQuick
import QtTest
import DashboardReference as Original
import qs.Core as Core
import qs.Core.Services as Services
import "../../experiments/visual/preview/dashboard" as Dashboard

TestCase {
    id: test
    name: "DashboardUpdatesDifferential"
    width: 900
    height: 200
    visible: true
    when: windowShown

    Original.UpdatesCard {
        id: reference
        x: 16
        y: 16
        width: 420
        height: implicitHeight
        enabled: false
        widget: QtObject { readonly property bool isOpen: false }
    }

    Dashboard.UpdatesCard {
        id: preview
        x: 460
        y: 16
        width: 420
        height: implicitHeight
        enabled: false
        animationsEnabled: false
    }

    function init() {
        Core.Constants.durationFactor = 0
        Services.UpdateService.isCheckingUpdates = false
        Services.UpdateService.isSystemUpdating = false
        preview.animationsEnabled = false
    }

    function cleanup() {
        Services.UpdateService.isCheckingUpdates = false
        Services.UpdateService.isSystemUpdating = false
        preview.animationsEnabled = false
        Core.Constants.durationFactor = 1
    }

    function locate(item, predicate) {
        if (predicate(item))
            return item
        for (const child of item.children) {
            const match = locate(child, predicate)
            if (match)
                return match
        }
        return null
    }

    function visibleText(item, value) {
        return locate(item, child => child.visible && child.text === value)
    }

    function compareText(a, b) {
        verify(a && b)
        compare(a.text, b.text)
        compare(a.fontInfo.family, b.fontInfo.family)
        compare(a.font.pixelSize, b.font.pixelSize)
        compare(a.font.weight, b.font.weight)
        compare(a.color, b.color)
        fuzzyCompare(a.paintedWidth, b.paintedWidth, 0.5)
        fuzzyCompare(a.paintedHeight, b.paintedHeight, 0.5)
    }

    function checkInk(image, text) {
        const position = text.mapToItem(test, 0, 0)
        let count = 0
        for (let y = 0; y < Math.ceil(text.paintedHeight); ++y)
            for (let x = 0; x < Math.ceil(text.paintedWidth); ++x)
                if (image.red(Math.round(position.x) + x, Math.round(position.y) + y) > 55)
                    ++count
        verify(count > 10, "visible glyphs must be rendered")
    }

    function test_status_roles_data() {
        return [
            { tag: "available", title: "7 packages pending", detail: "Pacman: 5 | AUR: 2", icon: "update" },
            { tag: "current", title: "System up to date", detail: "All packages are currently up to date", icon: "check" },
            { tag: "checking", title: "Checking updates...", detail: "Please wait", icon: "reload" },
            { tag: "updating", title: "Updating system...", detail: "Please wait", icon: "reload" },
        ]
    }

    function test_status_roles(data) {
        Services.UpdateService.pacmanUpdatesCount = data.tag === "current" ? "0" : "5"
        Services.UpdateService.aurUpdatesCount = data.tag === "current" ? "0" : "2"
        Services.UpdateService.isCheckingUpdates = data.tag === "checking"
        Services.UpdateService.isSystemUpdating = data.tag === "updating"
        preview.updateState = data.tag
        verify(waitForRendering(preview))

        const leftTitle = visibleText(reference, data.title)
        const leftDetail = visibleText(reference, data.detail)
        const rightTitle = findChild(preview, "updatesStatusTitle")
        const rightDetail = findChild(preview, "updatesStatusDetail")
        compareText(visibleText(reference, "System Updates"), findChild(preview, "updatesHeading"))
        compareText(leftTitle, rightTitle)
        compareText(leftDetail, rightDetail)
        const firstIcon = locate(reference, child => child.icon === data.icon)
        const secondIcon = findChild(preview, "updatesStatusMark")
        verify(firstIcon !== null)
        compare(firstIcon.width, secondIcon.width)
        compare(firstIcon.height, secondIcon.height)
        compare(firstIcon.iconColor, secondIcon.color)
        const firstBadge = visibleText(reference, "7 NEW")
        const secondBadge = findChild(preview, "updatesBadge")
        compare(firstBadge !== null, secondBadge.visible)
        if (firstBadge !== null) {
            compareText(firstBadge, findChild(secondBadge, "updatesBadgeText"))
            compare(firstBadge.parent.width, secondBadge.width)
            compare(firstBadge.parent.height, secondBadge.height)
            compare(firstBadge.parent.color, secondBadge.color)
        }

        const image = grabImage(test)
        for (const item of [leftTitle, leftDetail, rightTitle, rightDetail])
            checkInk(image, item)
    }

    function test_compact_elision() {
        preview.width = 240
        preview.updateState = "current"
        const detail = findChild(preview, "updatesStatusDetail")
        const button = findChild(preview, "syntheticUpdateButton")
        tryVerify(() => detail.truncated)
        const edge = detail.mapToItem(preview, detail.width, detail.height)
        const buttonPosition = button.mapToItem(preview, 0, 0)
        verify(edge.x <= buttonPosition.x)
        verify(edge.y <= preview.height)
        preview.width = 420
    }

    function test_reload_motion() {
        Core.Constants.durationFactor = 1
        preview.animationsEnabled = true
        const lab = findChild(preview, "updatesStatusMark")
        Services.UpdateService.isCheckingUpdates = true
        preview.updateState = "checking"
        const source = locate(reference, child => child.icon === "reload")
        verify(source && lab)
        tryVerify(() => source.rotation > 30 && lab.rotation > 30, 350)

        const beforeSource = source.rotation
        const beforeLab = lab.rotation
        Services.UpdateService.isSystemUpdating = true
        Services.UpdateService.isCheckingUpdates = false
        preview.updateState = "updating"
        compare(source.rotation, beforeSource)
        compare(lab.rotation, beforeLab)

        let previousSource = beforeSource
        let previousLab = beforeLab
        let sourceWrapped = false
        let labWrapped = false
        let maxGap = 0
        for (let sample = 0; sample < 36; ++sample) {
            wait(32)
            const difference = Math.abs(source.rotation - lab.rotation)
            maxGap = Math.max(maxGap, Math.min(difference, 360 - difference))
            sourceWrapped = sourceWrapped || source.rotation < previousSource
            labWrapped = labWrapped || lab.rotation < previousLab
            previousSource = source.rotation
            previousLab = lab.rotation
            if (sourceWrapped && labWrapped)
                break
        }
        verify(sourceWrapped && labWrapped, "both reload marks complete a revolution")
        verify(maxGap < 16, "paired reload angles remain close through the wrap")
        console.info("Dashboard updates reload maximum circular angle gap", maxGap)

        Core.Constants.durationFactor = 0
        preview.animationsEnabled = false
        compare(source.icon, "reload")
        compare(source.rotation, 0)
        compare(lab.rotation, 0)
        Core.Constants.durationFactor = 1
        preview.animationsEnabled = true
        tryVerify(() => source.rotation > 10 && lab.rotation > 10, 250)
        Services.UpdateService.isSystemUpdating = false
        preview.updateState = "available"
        compare(source.rotation, 0)
        compare(lab.rotation, 0)
    }
}
