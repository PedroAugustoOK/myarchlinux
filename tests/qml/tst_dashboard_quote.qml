import QtQuick
import QtTest
import DashboardReference as Original
import qs.Core.Services as Services
import "../../experiments/visual/preview/dashboard" as Dashboard

TestCase {
    id: test
    name: "DashboardQuoteDifferential"
    width: 830
    height: 220
    visible: true
    when: windowShown

    Rectangle {
        id: referenceSurface
        x: 20
        y: 24
        width: preview.width
        height: preview.height
        radius: preview.radius
        color: preview.color
        border.color: preview.border.color

        Original.QuoteWidget {
            id: reference
            x: 16
            y: 16
            width: parent.width - 32
            height: implicitHeight
        }
    }

    Dashboard.QuoteCard {
        id: preview
        x: 440
        y: 24
        height: implicitHeight
        animationsEnabled: false
    }

    function referenceLayout() {
        const layout = reference.children.find(child =>
            child.children.some(item => item.typeInterval === 20))
        verify(layout !== undefined)
        return layout
    }

    function referenceText(parent, interval) {
        const item = parent.children.find(child => child.typeInterval === interval)
        verify(item !== undefined, "locate the original typewriter by interval")
        return item
    }

    function renderedText(item) {
        const text = item.children.find(child => child.visible && child.text === item.text)
        verify(text !== undefined, "locate the painted text inside the typewriter")
        return text
    }

    function localOrigin(item, surface) {
        return item.mapToItem(surface, 0, 0)
    }

    function compareInk(first, second) {
        const image = grabImage(test)
        const a = first.mapToItem(test, 0, 0)
        const b = second.mapToItem(test, 0, 0)
        const width = Math.floor(first.width)
        const height = Math.floor(first.height)
        let ink = 0
        verify(width > 0 && height > 0)
        for (let y = 0; y < height; ++y) {
            for (let x = 0; x < width; ++x) {
                const source = image.red(Math.round(a.x) + x, Math.round(a.y) + y)
                const lab = image.red(Math.round(b.x) + x, Math.round(b.y) + y)
                verify(Math.abs(source - lab) <= 2, "red channel at " + x + ", " + y)
                if (source > 45 && lab > 45)
                    ++ink
            }
        }
        verify(ink > 15, "both sides must paint visible text")
    }

    function test_typography_data() {
        return [
            { tag: "regular", width: 350, multiline: false, text: "A small synthetic quote." },
            { tag: "compact", width: 176, multiline: true,
              text: "Small changes make steady progress, especially when the text has room to wrap." },
        ]
    }

    function test_typography(data) {
        preview.width = data.width + 32
        preview.quotes = [data.text]
        Services.QuoteService.currentQuote = { text: data.text, author: "A fictional maker" }

        const sourceLayout = referenceLayout()
        const firstQuote = referenceText(sourceLayout, 20)
        const authorRow = sourceLayout.children.find(child =>
            child.children.some(item => item.typeInterval === 40))
        const firstAuthor = referenceText(authorRow, 40)
        const firstDivider = authorRow.children.find(child => child !== firstAuthor && child.implicitWidth === 12)
        const firstMark = reference.children.find(child => child.text === "“")
        const secondQuote = findChild(preview, "quoteText")
        const secondAuthor = findChild(preview, "quoteAuthor")
        const secondMark = findChild(preview, "quoteOpeningMark")
        const secondDivider = findChild(preview, "quoteAuthorDivider")

        // Measure the settled text independently of the typewriter timer.
        firstQuote._charCount = firstQuote.text.length
        firstAuthor._charCount = firstAuthor.text.length
        verify(waitForRendering(preview))
        compare(firstQuote.text, secondQuote.text)
        compare(firstAuthor.text, secondAuthor.text)
        compare(secondQuote.width, data.width)
        compare(firstQuote.width, secondQuote.width)
        compare(firstQuote.opacity, secondQuote.opacity)
        compare(firstQuote.lineHeight, secondQuote.lineHeight)
        compare(firstQuote.font.italic, secondQuote.font.italic)
        compare(firstQuote.customSize, secondQuote.customSize)
        compare(firstAuthor.color, secondAuthor.color)
        compare(firstAuthor.customSize, secondAuthor.customSize)
        compare(firstMark.font.bold, secondMark.font.bold)
        compare(firstMark.font.pixelSize, secondMark.font.pixelSize)
        compare(firstMark.fontInfo.family, secondMark.fontInfo.family)
        compare(localOrigin(firstMark, referenceSurface), localOrigin(secondMark, preview))
        compare(localOrigin(firstAuthor, referenceSurface), localOrigin(secondAuthor, preview))
        compare(firstAuthor.width, secondAuthor.width)
        compare(firstDivider.width, secondDivider.width)
        compare(firstDivider.height, secondDivider.height)
        compare(localOrigin(firstDivider, referenceSurface), localOrigin(secondDivider, preview))

        const a = renderedText(firstQuote)
        const b = renderedText(secondQuote)
        compare(a.lineCount, b.lineCount)
        if (data.multiline)
            verify(a.lineCount > 1)
        else
            compare(a.lineCount, 1)
        compare(a.fontInfo.family, b.fontInfo.family)
        compare(a.paintedHeight, b.paintedHeight)
        compareInk(a, b)
    }

    function cleanup() {
        Services.QuoteService.nextQuote = null
        preview.animationsEnabled = false
        preview.quoteIndex = 0
        mouseMove(test, 410, 200)
    }

    function traceReplacement(widget, layout, writer, replacement) {
        compare(layout.opacity, 1)
        const launch = Date.now()
        let elapsed = 0
        let swap = -1
        let previous = 1
        let fall = 0
        let rise = 0
        mouseClick(widget, widget.width / 2, widget.height / 2)

        for (let sample = 0; sample < 35; ++sample) {
            wait(16)
            elapsed = Date.now() - launch
            const opacity = layout.opacity
            if (writer.text === replacement) {
                if (swap < 0) {
                    swap = elapsed
                    verify(opacity <= 0.25, "quote changes while the layout is mostly faded")
                } else if (opacity > previous && opacity < 1) {
                    ++rise
                }
                if (opacity === 1)
                    break
            } else if (opacity < previous && opacity > 0) {
                ++fall
            }
            previous = opacity
        }
        verify(swap > 0 && fall >= 2 && rise >= 2, "both fade phases expose interior samples")
        compare(writer.text, replacement)
        compare(layout.opacity, 1)
        return { swap: swap, elapsed: elapsed }
    }

    function test_replacement_motion() {
        const base = "First synthetic quote."
        const next = "Second synthetic quote."
        const final = "Third synthetic quote."
        const author = "A fictional maker"
        Services.QuoteService.currentQuote = { text: base, author: author }
        Services.QuoteService.nextQuote = { text: next, author: author }
        preview.width = 382
        preview.quotes = [base, next, final]
        preview.quoteIndex = 0
        preview.animationsEnabled = true
        const sourceLayout = referenceLayout()
        const sourceText = referenceText(sourceLayout, 20)
        const labLayout = findChild(preview, "quoteContent")
        const labText = findChild(preview, "quoteText")
        const replacement = "“" + next + "”"
        const source = traceReplacement(reference, sourceLayout, sourceText, replacement)
        const lab = traceReplacement(preview, labLayout, labText, replacement)
        fuzzyCompare(lab.swap, source.swap, 35)
        fuzzyCompare(lab.elapsed, source.elapsed, 50)

        mouseClick(preview, preview.width / 2, preview.height / 2)
        tryVerify(() => labLayout.opacity > 0.15 && labLayout.opacity < 0.75, 150)
        compare(preview.quoteIndex, 1)
        preview.animationsEnabled = false
        compare(preview.quoteIndex, 2)
        compare(labText.text, "“" + final + "”")
        compare(labLayout.opacity, 1)
        wait(160)
        compare(preview.quoteIndex, 2)
        compare(labLayout.opacity, 1)
    }
}
