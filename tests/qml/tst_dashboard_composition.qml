import QtQuick
import QtTest
import DashboardReference as Original
import qs.Core.Services as Services
import "../../experiments/visual/preview/dashboard" as Dashboard

TestCase {
    id: test
    name: "DashboardCompositionDifferential"
    width: 1500
    height: 820
    visible: true
    when: windowShown

    Rectangle { anchors.fill: parent; color: "#030107" }

    Original.DashboardContent {
        id: reference
        x: 12
        y: 12
        width: implicitWidth
        height: implicitHeight
        enabled: false
        widget: QtObject { readonly property bool isOpen: false }
    }

    Dashboard.DashboardContent {
        id: preview
        x: 760
        y: 12
        availableHeight: 260
        animationsEnabled: false
    }

    function setupIdentities() {
        Services.GithubService.username = "example-dev"
        Services.GithubService.fullName = "Alex Example"
        Services.GithubService.bio = "Building thoughtful tools, one small idea at a time."
        Services.GithubService.hasToken = true
        Services.GithubService.topRepoName = "example-project"
        Services.GithubService.topRepoDesc = "A small collection of useful ideas."
        Services.GithubService.topRepoLang = "QML"
        Services.GithubService.topRepoStars = 128
        Services.GithubService.topRepoForks = 24
        Services.UpdateService.pacmanUpdatesCount = "5"
        Services.UpdateService.aurUpdatesCount = "2"
        Services.UpdateService.isCheckingUpdates = false
        Services.UpdateService.isSystemUpdating = false
        Services.QuoteService.currentQuote = {
            text: findChild(preview, "quoteCard").quotes[0], author: "A fictional maker",
        }
    }

    function span(item, container) {
        const origin = item.mapToItem(container, 0, 0)
        return { x: origin.x, y: origin.y, right: origin.x + item.width, bottom: origin.y + item.height }
    }

    function measure(items, root, vertical) {
        const [profile, contributions, updates, quote] = items.map(item => span(item, root))
        const gap = vertical ? 16 : 14
        compare(profile.x, 0)
        compare(profile.y, 0)
        compare(updates.x, contributions.x)
        compare(quote.x, contributions.x)
        compare(updates.right, contributions.right)
        compare(quote.right, contributions.right)
        compare(updates.y - contributions.bottom, gap)
        compare(quote.y - updates.bottom, gap)
        if (vertical) {
            compare(contributions.x, 0)
            compare(contributions.y - profile.bottom, gap)
            compare(profile.right, 440)
            compare(quote.right, 440)
        } else {
            compare(profile.right, 280)
            compare(contributions.x - profile.right, gap)
            compare(contributions.y, profile.y)
            compare(quote.right, 714)
        }
        return Math.max(profile.bottom, quote.bottom)
    }

    function test_layout_data() {
        return [
            { tag: "wide", width: 714, vertical: false },
            { tag: "vertical", width: 440, vertical: true },
        ]
    }

    function test_layout(data) {
        setupIdentities()
        reference.width = Qt.binding(() => reference.implicitWidth)
        reference.isVertical = data.vertical
        preview.availableWidth = data.width
        preview.contentY = 0
        verify(waitForRendering(preview))
        const naturalSourceWidth = reference.width
        if (!data.vertical)
            compare(naturalSourceWidth, 714)
        reference.width = data.width
        reference.ensurePolished()
        compare(reference.width, data.width)
        compare(preview.width, data.width)
        compare(preview.isVertical, data.vertical)
        compare(preview.contentWidth, data.width)

        const [left, right] = reference.children
        const sourceItems = [left.children[0], ...right.children]
        const localItems = ["profileCard", "contributionsCard", "updatesCard", "quoteCard"]
            .map(name => findChild(preview, name))
        verify(localItems.every(item => item !== null))
        compare(sourceItems.length, 4)

        const sourceHeight = measure(sourceItems, reference, data.vertical)
        const previewHeight = measure(localItems, preview.contentItem, data.vertical)
        compare(reference.height, sourceHeight)
        compare(preview.contentHeight, previewHeight)
        console.log("Dashboard composition bounds", data.tag, "natural source width", naturalSourceWidth,
                    "heights", sourceHeight, previewHeight,
                    "card heights", sourceItems.map(item => item.height), localItems.map(item => item.height))
        if (data.vertical) {
            compare(preview.height, 260)
            verify(previewHeight > preview.height)
            preview.contentY = previewHeight - preview.height
            const last = span(localItems[3], preview)
            compare(last.bottom, preview.height)
            verify(last.y >= 0)
        } else {
            compare(preview.height, previewHeight)
        }
    }

    function pixelAt(image, item, x, y) {
        const point = item.mapToItem(test, x, y)
        return image.pixel(Math.floor(point.x), Math.floor(point.y))
    }

    function settleQuote(source, lab) {
        const layout = source.children.find(item => item.children.some(child => child.typeInterval === 20))
        verify(layout !== undefined)
        const quote = layout.children.find(item => item.typeInterval === 20)
        const authorRow = layout.children.find(item => item.children.some(child => child.typeInterval === 40))
        verify(authorRow !== undefined)
        const author = authorRow.children.find(item => item.typeInterval === 40)
        for (const [referenceText, labText] of [[quote, findChild(lab, "quoteText")],
                                                [author, findChild(lab, "quoteAuthor")]]) {
            verify(referenceText && labText)
            compare(referenceText.text, labText.text)
            referenceText._charCount = referenceText.text.length
            for (const item of [referenceText, labText])
                verify(item.children.some(child => child.visible && child.text === item.text))
        }
    }

    function rasterPair(image, source, lab) {
        const stride = 4
        const width = Math.floor(Math.min(source.width, lab.width))
        const height = Math.floor(Math.min(source.height, lab.height))
        const sourceOrigin = source.mapToItem(test, 0, 0)
        const labOrigin = lab.mapToItem(test, 0, 0)
        for (const origin of [sourceOrigin, labOrigin]) {
            verify(Number.isInteger(origin.x) && Number.isInteger(origin.y))
            verify(origin.x >= 0 && origin.x + width <= image.width)
            verify(origin.y >= 0 && origin.y + height <= image.height)
        }
        verify(width > 0 && height > 0)

        let samples = 0
        let changed = 0
        let deltaAtLeast32 = 0
        let totalDelta = 0
        let peakDelta = 0
        for (let y = 0; y < height; y += stride) {
            for (let x = 0; x < width; x += stride) {
                const a = image.pixel(sourceOrigin.x + x, sourceOrigin.y + y)
                const b = image.pixel(labOrigin.x + x, labOrigin.y + y)
                const delta = Math.round(255 * Math.max(Math.abs(a.r - b.r),
                    Math.abs(a.g - b.g), Math.abs(a.b - b.b)))
                samples += 1
                changed += Number(delta > 0)
                deltaAtLeast32 += Number(delta >= 32)
                totalDelta += delta
                peakDelta = Math.max(delta, peakDelta)
            }
        }
        return { width, height, stride, samples, changed, deltaAtLeast32, totalDelta, peakDelta }
    }

    function test_surface_samples() {
        setupIdentities()
        reference.isVertical = false
        reference.width = 714
        preview.availableWidth = 714
        preview.contentY = 0
        const [left, right] = reference.children
        const sources = [left.children[0], ...right.children]
        const local = ["profileCard", "contributionsCard", "updatesCard", "quoteCard"]
            .map(name => findChild(preview, name))
        const levels = Array.from({ length: 364 }, (_, index) => (index + Math.floor(index / 7)) % 5)
        sources[1].contributionData = levels.map(level => ({ level }))
        local[1].contributionLevels = levels
        tryCompare(sources[0], "width", 280)
        tryCompare(local[0], "width", 280)
        tryCompare(sources[1], "width", 420)
        tryCompare(local[1], "width", 420)
        tryCompare(local[1].scroll, "contentWidth", sources[1].gridContentWidth)
        sources[1].scrollToLatest()
        local[1].scroll.contentX = local[1].scroll.latestX
        settleQuote(sources[3], local[3])

        const image = grabImage(test)
        for (let i = 0; i < 3; ++i) {
            const source = sources[i]
            const lab = local[i]
            const x = source.width / 2
            compare(lab.width, source.width)
            compare(lab.border.width, source.border.width)
            compare(lab.border.width, 1)
            compare(lab.color, source.color)
            compare(pixelAt(image, source, x, 4), source.color)
            compare(pixelAt(image, lab, x, 4), lab.color)
            compare(pixelAt(image, source, x, 0), source.border.color)
            compare(pixelAt(image, lab, x, 0), lab.border.color)
            verify(source.border.color.r > lab.border.color.r)
        }

        const quote = local[3]
        const sourceQuote = sources[3]
        const x = quote.width / 2
        compare(quote.width, sourceQuote.width)
        compare(pixelAt(image, sourceQuote, x, 4), "#030107")
        compare(pixelAt(image, quote, x, 4), quote.color)
        compare(pixelAt(image, quote, x, 0), quote.border.color)

        compare(reference.height, 367)
        compare(preview.height, 367)
        const regions = { composition: rasterPair(image, reference, preview) }
        for (const [index, name] of ["profile", "contributions", "updates", "quote"].entries())
            regions[name] = rasterPair(image, sources[index], local[index])
        console.log("DASHBOARD_RASTER=" + JSON.stringify(regions))
    }
}
