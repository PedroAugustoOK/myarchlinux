import QtQuick
import QtTest
import qs.Core
import DashboardReference as Original
import qs.Core.Services as Services
import "../../experiments/visual/preview/dashboard" as Dashboard

TestCase {
    id: test
    name: "DashboardContributionsDifferential"
    width: 900
    height: 220
    visible: true
    when: windowShown
    property int cardWidth: 420
    property string username: "example-dev"

    Original.GithubContributionsWidget {
        id: reference
        x: 10
        y: 16
        width: test.cardWidth
        username: test.username
        height: implicitHeight
    }

    Dashboard.ContributionsCard {
        id: preview
        x: 465
        y: 16
        width: test.cardWidth
        username: test.username
        height: implicitHeight
    }

    function findHorizontalFlickable(item) {
        if (item.flickableDirection === Flickable.HorizontalFlick)
            return item
        for (const child of item.children) {
            const found = findHorizontalFlickable(child)
            if (found)
                return found
        }
        return null
    }

    function cells(flickable) {
        for (const child of flickable.contentItem.children) {
            const grid = child.children.filter(item => item.level !== undefined)
            if (grid.length > 0)
                return grid
        }
        return []
    }

    function setLevels(levels) {
        Services.GithubService.contributionData = levels.map(level => ({ level: level }))
        preview.contributionLevels = levels
        verify(waitForRendering(preview))
    }

    function cellPixel(image, cell) {
        const point = cell.mapToItem(test, cell.width / 2, cell.height / 2)
        return image.pixel(Math.floor(point.x), Math.floor(point.y))
    }

    function test_palette() {
        const levels = [0, 1, 2, 3, 4, 8, 2, 4, 2, 1, 0, 3, 2, 1]
        setLevels(levels)
        const first = cells(findHorizontalFlickable(reference))
        const second = cells(preview.scroll)
        compare(first.length, levels.length)
        compare(second.length, levels.length)
        compare(reference.gridContentWidth, 25)
        compare(preview.scroll.contentWidth, 25)
        compare(second[1].y - second[0].y, 14)
        compare(second[7].x - second[0].x, 14)

        const image = grabImage(test)
        let previousRed = 0
        for (let i = 0; i < levels.length; ++i) {
            compare(first[i].width, 11)
            compare(first[i].height, 11)
            compare(second[i].width, first[i].width)
            compare(second[i].height, first[i].height)
            compare(second[i].radius, first[i].radius)
            compare(second[i].x - second[0].x, first[i].x - first[0].x)
            compare(second[i].y - second[0].y, first[i].y - first[0].y)
            compare(second[i].color, first[i].color)
            const expected = cellPixel(image, first[i])
            const actual = cellPixel(image, second[i])
            fuzzyCompare(actual.r, expected.r, 1 / 255)
            fuzzyCompare(actual.g, expected.g, 1 / 255)
            fuzzyCompare(actual.b, expected.b, 1 / 255)
            if (i <= 4) {
                verify(actual.r > previousRed)
                previousRed = actual.r
            }
        }
        compare(second[5].color, second[0].color)

        setLevels([])
        const emptyReference = cells(findHorizontalFlickable(reference))
        const emptyPreview = cells(preview.scroll)
        compare(emptyReference.length, 364)
        compare(emptyPreview.length, 364)
        compare(emptyPreview[363].color, emptyReference[363].color)
        compare(emptyPreview[363].color, emptyPreview[0].color)
    }

    function cleanup() {
        cardWidth = 420
        username = "example-dev"
        Services.GithubService.contributionData = []
        preview.contributionLevels = null
    }

    function checkFades(flick, earlier, later) {
        const end = flick.contentWidth - flick.width
        verify(end > 56)
        for (const fade of [earlier, later]) {
            compare(fade.width, 24)
            compare(fade.height, flick.height)
        }
        compare(earlier.mapToItem(flick, 0, 0).x, 0)
        compare(later.x + later.width, flick.width)

        for (const sample of [
            { x: 0, earlier: false, later: true },
            { x: 4, earlier: false, later: true },
            { x: 5, earlier: true, later: true },
            { x: end / 2, earlier: true, later: true },
            { x: end - 5, earlier: true, later: true },
            { x: end - 4, earlier: true, later: false },
            { x: end, earlier: true, later: false }
        ]) {
            flick.contentX = sample.x
            compare(earlier.visible, sample.earlier, "earlier fade at " + sample.x)
            compare(later.visible, sample.later, "later fade at " + sample.x)
        }
    }

    function edgePixel(image, flick, side) {
        const point = flick.mapToItem(test, side === "left" ? 2 : flick.width - 3, 5)
        return image.pixel(Math.floor(point.x), Math.floor(point.y))
    }

    function verifyEdgeRaster(sourceFlick, previewFlick, side) {
        const end = sourceFlick.contentWidth - sourceFlick.width
        const withoutFade = side === "left" ? 0 : end
        const withFade = side === "left" ? 28 : end - 28
        sourceFlick.contentX = previewFlick.contentX = withoutFade
        const baseline = grabImage(test)
        sourceFlick.contentX = previewFlick.contentX = withFade
        const overlaid = grabImage(test)
        const sourceBefore = edgePixel(baseline, sourceFlick, side)
        const sourceAfter = edgePixel(overlaid, sourceFlick, side)
        const labBefore = edgePixel(baseline, previewFlick, side)
        const labAfter = edgePixel(overlaid, previewFlick, side)

        compare(sourceBefore, Theme.accent)
        compare(labBefore, sourceBefore)
        verify(sourceAfter.r !== sourceBefore.r || sourceAfter.g !== sourceBefore.g
               || sourceAfter.b !== sourceBefore.b, side + " source overlay changes the raster")
        verify(labAfter.r < labBefore.r - 0.3, side + " lab overlay darkens the cell")
    }

    function test_edge_fades() {
        const sourceFlick = findHorizontalFlickable(reference)
        const [, sourceEarlier, sourceLater] = sourceFlick.parent.children
        const earlier = findChild(preview, "contributionsEarlierFade")
        const later = findChild(preview, "contributionsLaterFade")
        setLevels(Array(364).fill(4))

        for (const width of [420, 220]) {
            cardWidth = width
            tryCompare(sourceFlick, "width", width - 28)
            tryCompare(preview.scroll, "width", sourceFlick.width)
            compare(preview.scroll.contentWidth, sourceFlick.contentWidth)
            checkFades(sourceFlick, sourceEarlier, sourceLater)
            checkFades(preview.scroll, earlier, later)
            verifyEdgeRaster(sourceFlick, preview.scroll, "left")
            verifyEdgeRaster(sourceFlick, preview.scroll, "right")
        }
        compare(sourceEarlier.gradient.stops[0].color, Theme.bgSecondary)
        compare(sourceLater.gradient.stops[1].color, Theme.bgSecondary)
        compare(earlier.gradient.stops[0].color, preview.color)
        compare(later.gradient.stops[0].color, preview.color)

        setLevels(Array(14).fill(4))
        for (const flick of [sourceFlick, preview.scroll]) {
            verify(flick.contentWidth < flick.width)
            tryCompare(flick, "contentX", 0)
        }
        for (const fade of [sourceEarlier, sourceLater, earlier, later])
            verify(!fade.visible)
    }

    function test_wheel_offsets() {
        cardWidth = 220
        setLevels(Array(364).fill(4))
        const source = findHorizontalFlickable(reference)
        tryCompare(source, "width", 192)
        tryCompare(preview.scroll, "width", source.width)

        for (const grid of [source, preview.scroll]) {
            const end = grid.contentWidth - grid.width
            verify(end > 240)
            const x = grid.width / 2
            const y = grid.height / 2
            grid.contentX = 0
            for (const sample of [
                { dx: 0, dy: -120, position: 120 },
                { dx: -120, dy: 0, position: 240 },
                { dx: 0, dy: 120, position: 120 },
                { dx: 0, dy: 360, position: 0 }
            ]) {
                mouseWheel(grid, x, y, sample.dx, sample.dy, Qt.NoButton, Qt.NoModifier)
                compare(grid.contentX, sample.position)
            }
            grid.contentX = end - 10
            mouseWheel(grid, x, y, 0, -120, Qt.NoButton, Qt.NoModifier)
            compare(grid.contentX, end)
        }
    }

    function test_refresh_position() {
        cardWidth = 220
        setLevels(Array(364).fill(1))
        const source = findHorizontalFlickable(reference)
        const [, sourceEarlier, sourceLater] = source.parent.children
        const lab = preview.scroll
        const labEarlier = findChild(preview, "contributionsEarlierFade")
        const labLater = findChild(preview, "contributionsLaterFade")
        tryCompare(lab, "width", 192)
        compare(source.width, lab.width)
        const initialEnd = lab.latestX
        verify(initialEnd > 28)
        tryCompare(source, "contentX", initialEnd)
        compare(lab.contentX, initialEnd)

        source.contentX = 28
        lab.contentX = 28
        verify(sourceEarlier.visible && sourceLater.visible)
        verify(labEarlier.visible && labLater.visible)

        setLevels(Array(364).fill(4))
        compare(cells(source)[0].level, 4)
        compare(cells(lab)[0].level, 4)
        compare(lab.latestX, initialEnd)
        tryCompare(source, "contentX", initialEnd)
        compare(lab.contentX, 28)
        verify(sourceEarlier.visible && !sourceLater.visible)
        verify(labEarlier.visible && labLater.visible)

        setLevels(Array(378).fill(4))
        tryCompare(lab, "latestX", initialEnd + 28)
        tryCompare(source, "contentX", lab.latestX)
        compare(lab.contentX, lab.latestX)
        verify(sourceEarlier.visible && !sourceLater.visible)
        verify(labEarlier.visible && !labLater.visible)

        source.contentX = 28
        lab.contentX = 28
        cardWidth = 420
        tryCompare(lab, "width", 392)
        tryCompare(source, "width", lab.width)
        tryCompare(source, "contentX", lab.latestX)
        compare(lab.contentX, lab.latestX)
        verify(sourceEarlier.visible && !sourceLater.visible)
        verify(labEarlier.visible && !labLater.visible)
    }

    function verifyTextRole(source, lab) {
        compare(lab.text, source.text)
        compare(lab.fontInfo.family, source.fontInfo.family)
        compare(lab.font.pixelSize, source.font.pixelSize)
        compare(lab.font.weight, source.font.weight)
        compare(lab.color, source.color)
        fuzzyCompare(lab.paintedWidth, source.paintedWidth, 0.5)
        fuzzyCompare(lab.paintedHeight, source.paintedHeight, 0.5)
    }

    function brightestRed(image, label) {
        const point = label.mapToItem(test, 0, 0)
        let maximum = 0
        for (let y = 0; y < Math.ceil(label.paintedHeight); ++y)
            for (let x = 0; x < Math.ceil(label.paintedWidth); ++x)
                maximum = Math.max(maximum, image.red(Math.floor(point.x) + x, Math.floor(point.y) + y))
        verify(maximum > 55, "visible ink for " + label.text)
        return maximum
    }

    function test_heading_and_username() {
        const sourceLayout = findHorizontalFlickable(reference).parent.parent
        const [, sourceHeading, , sourceUser] = sourceLayout.children[0].children
        const labHeading = findChild(preview, "contributionsHeading")
        const labUser = findChild(preview, "contributionsUsername")

        for (const width of [420, 220]) {
            cardWidth = width
            tryCompare(labHeading.parent, "width", width - 28)
            verifyTextRole(sourceHeading, labHeading)
            verifyTextRole(sourceUser, labUser)
            for (const [heading, user, card] of [
                [sourceHeading, sourceUser, reference], [labHeading, labUser, preview]
            ]) {
                verify(heading.x + heading.paintedWidth < user.x)
                const right = user.mapToItem(card, user.paintedWidth, 0).x
                verify(right <= width - 14 + 0.5)
            }

            const image = grabImage(test)
            fuzzyCompare(brightestRed(image, labHeading), brightestRed(image, sourceHeading), 2)
            fuzzyCompare(brightestRed(image, labUser), brightestRed(image, sourceUser), 2)
        }

        username = ""
        verify(!sourceUser.visible && !labUser.visible)
        verify(sourceHeading.visible && labHeading.visible)
        compare(labHeading.text, "Contributions")
    }
}
