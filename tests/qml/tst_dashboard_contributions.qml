import QtQuick
import QtTest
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

    Original.GithubContributionsWidget {
        id: reference
        x: 10
        y: 16
        width: implicitWidth
        height: implicitHeight
    }

    Dashboard.ContributionsCard {
        id: preview
        x: 465
        y: 16
        width: implicitWidth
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
}
