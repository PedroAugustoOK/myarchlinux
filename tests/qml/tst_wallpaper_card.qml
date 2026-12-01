import QtQuick
import QtTest
import qs.Core
import VisualOriginal as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "WallpaperCardDifferential"
    width: 550
    height: 220
    visible: true
    when: windowShown
    readonly property string title: "Synthetic ridge"

    QtObject {
        id: selector
        readonly property int cardItemWidth: 240
        readonly property int cardItemHeight: 162
    }

    QtObject {
        id: selection
        property int currentIndex: -1
    }

    Rectangle {
        anchors.fill: parent
        color: "#030107"

        Original.WallpaperCardDelegate {
            id: reference
            x: 16
            y: 18
            index: 0
            name: test.title
            filePath: ""
            rawPath: ""
            selectorRoot: selector
            targetView: selection
        }

        Preview.WallpaperCard {
            id: preview
            x: 285
            y: 18
            index: 0
            wallpaper: ({ id: "no-artwork", name: test.title })
            selected: selection.currentIndex === index
            animationsEnabled: false
        }
    }

    function peakRed(image, label) {
        const point = label.mapToItem(test, (label.width - label.paintedWidth) / 2, 0)
        let peak = 0
        for (let y = 0; y < Math.ceil(label.paintedHeight); ++y)
            for (let x = 0; x < Math.ceil(label.paintedWidth); ++x)
                peak = Math.max(peak, image.red(Math.floor(point.x) + x, Math.floor(point.y) + y))
        verify(peak > 110, "visible wallpaper title")
        return peak
    }

    function matchTitle(source, lab, selected) {
        tryCompare(source, "color", selected ? Theme.accent : Theme.white)
        compare(lab.color, source.color)
        compare(lab.text, source.text)
        compare(lab.fontInfo.family, source.fontInfo.family)
        compare(lab.font.pixelSize, source.font.pixelSize)
        compare(lab.font.bold, selected)
        compare(lab.font.weight, source.font.weight)
        compare(lab.horizontalAlignment, source.horizontalAlignment)
        compare(lab.elide, source.elide)
        compare(lab.x, source.x)
        compare(lab.y, source.y)
        compare(lab.width, source.width)
        fuzzyCompare(lab.paintedWidth, source.paintedWidth, 0.5)
        const image = grabImage(test)
        fuzzyCompare(peakRed(image, lab), peakRed(image, source), 10)
    }

    function test_title_and_border() {
        const sourceLayers = reference.children[0].children
        const sourceTitle = sourceLayers.find(item => item.text === title)
        const sourceBorder = sourceLayers.find(item => item.border && item.z === 10)
        const labTitle = findChild(preview, "wallpaperTitle")
        const labBorder = findChild(preview, "wallpaperBorder")
        verify(sourceTitle && sourceBorder && labTitle && labBorder)
        verify(reference.width === 240 && reference.height === 162)
        compare(preview.width, reference.width)
        compare(preview.height, reference.height)
        compare(labBorder.radius, sourceBorder.radius)
        compare(labBorder.radius, 16)

        mouseMove(test, 530, 200)
        tryCompare(sourceBorder.border, "color", Theme.border)
        compare(labBorder.border.color, "#49444f")
        compare(sourceBorder.border.width, 1)
        compare(labBorder.border.width, 1)
        matchTitle(sourceTitle, labTitle, false)

        mouseMove(reference, 120, 80)
        const sourceHover = Qt.rgba(Theme.fg.r, Theme.fg.g, Theme.fg.b, 0.35)
        tryCompare(sourceBorder.border, "color", sourceHover)
        compare(sourceBorder.border.width, 1)
        mouseMove(preview, 120, 80)
        tryCompare(preview, "hovered", true)
        compare(labBorder.border.color, "#736d7c")
        compare(labBorder.border.width, 1)
        matchTitle(sourceTitle, labTitle, false)

        selection.currentIndex = 0
        tryCompare(sourceBorder.border, "color", Theme.accent)
        tryCompare(sourceBorder.border, "width", 2)
        compare(labBorder.border.color, sourceBorder.border.color)
        compare(labBorder.border.width, sourceBorder.border.width)
        matchTitle(sourceTitle, labTitle, true)
    }
}
