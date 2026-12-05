import QtQuick
import QtTest
import DashboardReference as Original
import qs.Core as Core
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

    function findText(item, value) {
        return locate(item, child => child.visible && child.text === value)
    }

    function cleanup() {
        Services.GithubService.username = "example-dev"
        Services.GithubService.isFetching = false
        preview.profileAvailable = true
        preview.profileLoading = false
        preview.animationsEnabled = false
        Core.Constants.durationFactor = 1
    }

    function test_loading_ring_motion() {
        const service = Services.GithubService
        const source = locate(reference, child => child.gradient && child.width === 54 && child.radius === 27)
        const lab = findChild(preview, "syntheticAvatarRing")
        verify(source && lab)
        verify(source.visible && lab.visible)
        Core.Constants.durationFactor = 1
        preview.animationsEnabled = true
        service.isFetching = true
        preview.profileLoading = true
        tryVerify(() => source.rotation > 20 && lab.rotation > 20, 250)

        let previousSource = source.rotation
        let previousLab = lab.rotation
        let maxGap = 0
        for (let sample = 0; sample < 6; ++sample) {
            wait(25)
            verify(source.rotation > previousSource && lab.rotation > previousLab)
            maxGap = Math.max(maxGap, Math.abs(source.rotation - lab.rotation))
            previousSource = source.rotation
            previousLab = lab.rotation
        }
        verify(maxGap < 20, "paired loading ring angles remain close")
        console.info("Dashboard profile loading ring maximum angle gap", maxGap)

        Core.Constants.durationFactor = 0
        preview.animationsEnabled = false
        compare(source.rotation, 0)
        compare(lab.rotation, 0)
        Core.Constants.durationFactor = 1
        preview.animationsEnabled = true
        tryVerify(() => source.rotation > 20 && lab.rotation > 20, 250)

        service.username = ""
        preview.profileAvailable = false
        verify(!source.visible && !lab.visible)
        compare(lab.rotation, 0)
        const hiddenSource = source.rotation
        tryVerify(() => source.rotation > hiddenSource, 200)
        compare(lab.rotation, 0)
        service.username = "example-dev"
        preview.profileAvailable = true
        verify(source.visible && lab.visible)
        verify(source.rotation > hiddenSource)
        compare(lab.rotation, 0)
        console.info("Dashboard profile ring on return", source.rotation, lab.rotation)
        service.isFetching = false
        preview.profileLoading = false
        compare(source.rotation, 0)
        compare(lab.rotation, 0)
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

    function compareTextInk(first, second, image) {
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
        verify(positive > 15, "text ink must render on both sides")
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
        compareTextInk(first, second, grabImage(test))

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

    function checkHeaderLabel(value, width) {
        const first = findText(reference, value)
        const second = findText(preview, value)
        verify(first && second, value)
        compare(second.text, first.text)
        compare(second.fontInfo.family, first.fontInfo.family)
        compare(second.font.pixelSize, first.font.pixelSize)
        compare(second.font.weight, first.font.weight)
        compare(second.font.italic, first.font.italic)
        compare(second.color, first.color)
        compare(second.elide, first.elide)
        const left = second.mapToItem(preview, 0, 0).x
        verify(left >= 0 && left + second.width <= width, value + " fits the lab card")
        return second
    }

    function test_header_roles_data() {
        return [{ tag: "regular", width: 280 }, { tag: "compact", width: 208 }]
    }

    function test_header_roles(data) {
        const service = Services.GithubService
        reference.width = data.width
        preview.width = data.width
        service.username = "example-dev"
        service.fullName = "Alex Example"
        preview.username = service.username
        preview.fullName = service.fullName
        grabImage(test)
        checkHeaderLabel(service.fullName, data.width)
        checkHeaderLabel("@" + service.username, data.width)

        const longBio = "A fictional developer describes a deliberately long profile biography for the compact view. "
                      + "The two-line rule keeps the rest of the profile at a predictable position."
        service.bio = longBio
        preview.biography = longBio
        grabImage(test)
        const sourceBio = findText(reference, longBio)
        const labBio = checkHeaderLabel(longBio, data.width)
        compare(sourceBio.lineCount, 2)
        compare(labBio.lineCount, sourceBio.lineCount)
        verify(sourceBio.truncated && labBio.truncated)

        service.fullName = ""
        preview.fullName = ""
        service.bio = ""
        preview.biography = ""
        grabImage(test)
        checkHeaderLabel(service.username, data.width)
        verify(!sourceBio.visible && !labBio.visible)

        service.fullName = "Alex Example"
        preview.fullName = service.fullName
        service.bio = "Building thoughtful tools, one small idea at a time."
        preview.biography = service.bio
    }

    function test_statistics_data() {
        return [{ tag: "regular", width: 280 }, { tag: "compact", width: 208 }]
    }

    function test_statistics(data) {
        const service = Services.GithubService
        reference.width = data.width
        preview.width = data.width
        service.topRepoName = "example-org/example-project"
        const repository = findChild(preview, "featuredRepository")
        repository.repository = { name: "example-project", description: "", language: "", stars: 0, forks: 0 }
        const statistics = findChild(preview, "profileStatistics")
        let fullHeight
        let fullRepositoryY

        for (const withCommits of [true, false]) {
            service.hasToken = withCommits
            preview.showCommitCount = withCommits
            verify(waitForRendering(preview))
            const values = [["Total Commits", "1284"], ["Total Stars", "342"], ["Repositories", "28"], ["Total Forks", "76"]]
            const visibleValues = withCommits ? values : values.slice(1)
            const rows = statistics.children.filter(child => child.objectName === "profileStatistic")
            compare(rows.length, visibleValues.length)
            compare(findText(reference, "Total Commits") !== null, withCommits)
            compare(findText(statistics, "Total Commits") !== null, withCommits)
            compare(statistics.height, visibleValues.length * 32 - 4)
            const image = grabImage(test)
            for (let i = 0; i < visibleValues.length; ++i) {
                const [label, value] = visibleValues[i]
                const firstLabel = findText(reference, label)
                const firstRow = firstLabel.parent.parent
                const secondLabel = findText(rows[i], label)
                const firstValue = findText(firstRow, value)
                const secondValue = findText(rows[i], value)
                compare(rows[i].height, 28)
                compare(firstRow.height, rows[i].height)
                if (i > 0)
                    compare(rows[i].y - rows[i - 1].y, 32)
                compareText(firstLabel, secondLabel, firstRow, rows[i])
                compareText(firstValue, secondValue, firstRow, rows[i])
                compareTextInk(firstLabel, secondLabel, image)
            }
            const repoY = repository.mapToItem(preview, 0, 0).y
            const statsEnd = statistics.mapToItem(preview, 0, statistics.height).y
            compare(repoY - statsEnd, 12)
            if (withCommits) {
                fullHeight = statistics.height
                fullRepositoryY = repoY
            } else {
                compare(fullHeight - statistics.height, 32)
                compare(fullRepositoryY - repoY, 32)
            }
        }
        service.hasToken = true
        preview.showCommitCount = true
    }
}
