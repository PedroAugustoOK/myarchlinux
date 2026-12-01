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
}
