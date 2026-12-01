import QtQuick
import QtTest
import DashboardReference as Original
import qs.Core.Services as Services
import "../../experiments/visual/preview/dashboard" as Dashboard

TestCase {
    id: test
    name: "DashboardProfileDifferential"
    width: 680
    height: 600
    visible: true
    when: windowShown

    Original.GithubWidget {
        id: reference
        x: 16
        y: 16
        height: implicitHeight
        enabled: false
    }

    Dashboard.ProfileCard {
        id: preview
        x: 350
        y: 16
        height: implicitHeight
        enabled: false
        animationsEnabled: false
    }

    function findText(item, value) {
        if (item.visible && item.text === value)
            return item
        for (const child of item.children) {
            const match = findText(child, value)
            if (match)
                return match
        }
        return null
    }

    function sourceRepository(item) {
        while (item && !(item.contentPadding === 12 && item.useBorder === false))
            item = item.parent
        verify(item !== null, "locate the source featured card")
        return item
    }

    function compareText(first, second, firstCard, secondCard) {
        verify(first && second)
        compare(first.text, second.text)
        compare(first.fontInfo.family, second.fontInfo.family)
        compare(first.font.pixelSize, second.font.pixelSize)
        compare(first.font.weight, second.font.weight)
        compare(first.color, second.color)
        compare(first.mapToItem(firstCard, 0, 0), second.mapToItem(secondCard, 0, 0))
        fuzzyCompare(first.paintedWidth, second.paintedWidth, 0.5)
        fuzzyCompare(first.paintedHeight, second.paintedHeight, 0.5)
    }

    function compareDescriptionInk(first, second, image) {
        const a = first.mapToItem(test, 0, 0)
        const b = second.mapToItem(test, 0, 0)
        let positive = 0
        for (let y = 0; y < Math.floor(first.height); ++y) {
            for (let x = 0; x < Math.floor(first.width); ++x) {
                const originalRed = image.red(Math.round(a.x) + x, Math.round(a.y) + y)
                const previewRed = image.red(Math.round(b.x) + x, Math.round(b.y) + y)
                verify(Math.abs(originalRed - previewRed) <= 2)
                if (originalRed > 55 && previewRed > 55)
                    ++positive
            }
        }
        verify(positive > 15, "description ink must render on both sides")
    }

    function test_featured_repository_data() {
        return [
            { tag: "regular", width: 280, lines: 1, description: "A small collection of useful ideas." },
            { tag: "compact", width: 208, lines: 2,
              description: "A long synthetic repository description tests two visible lines at a constrained width. "
                           + "The additional text is elided instead of growing the card." },
        ]
    }

    function test_featured_repository(data) {
        const service = Services.GithubService
        const local = findChild(preview, "featuredRepository")
        reference.width = data.width
        preview.width = data.width
        service.topRepoName = "example-org/example-project"
        service.topRepoDesc = data.description
        service.topRepoLang = "QML"
        service.topRepoStars = 128
        service.topRepoForks = 24
        const item = { name: "example-project", description: data.description, language: "QML", stars: 128, forks: 24 }
        local.repository = item
        verify(waitForRendering(preview))

        const referenceName = findText(reference, item.name)
        verify(referenceName !== null)
        const original = sourceRepository(referenceName)
        const first = findText(original, item.description)
        const second = findChild(local, "repositoryDescription")
        compare(original.width, local.width)
        compare(original.height, local.height)
        compare(original.radius, local.radius)
        compareText(referenceName, findChild(local, "repositoryName"), original, local)
        compareText(first, second, original, local)
        compare(first.lineCount, data.lines)
        compare(second.lineCount, data.lines)
        compare(first.truncated, second.truncated)
        if (data.lines === 2)
            verify(second.truncated)

        for (const [value, name] of [["QML", "repositoryLanguage"], ["128", "repositoryStars"], ["24", "repositoryForks"]])
            compareText(findText(original, value), findText(findChild(local, name), value), original, local)
        compareDescriptionInk(first, second, grabImage(test))

        service.topRepoDesc = ""
        service.topRepoLang = ""
        service.topRepoStars = 0
        service.topRepoForks = 0
        local.repository = { name: item.name, description: "", language: "", stars: 0, forks: 0 }
        verify(waitForRendering(preview))
        verify(!second.visible)
        verify(!findChild(local, "repositoryLanguage").visible)
        verify(!findChild(local, "repositoryStars").visible)
        verify(!findChild(local, "repositoryForks").visible)
        compare(original.height, local.height)

        service.topRepoName = "None"
        local.repository = { name: "None", description: "", language: "", stars: 0, forks: 0 }
        verify(!original.visible && !local.visible)
    }
}
