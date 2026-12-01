import QtQuick
import QtTest
import qs.Core.Services as Services
import VisualOriginal as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "MusicMetadataDifferential"
    width: 870
    height: 235
    visible: true
    when: windowShown

    QtObject {
        id: player
        property string trackTitle: "Synthetic Horizons"
        property string trackArtist: "Fictional Artist"
        readonly property url trackArtUrl: ""
        readonly property bool loopSupported: false
        readonly property bool shuffleSupported: false
    }

    QtObject {
        id: synthetic
        property bool media: true
        readonly property bool artwork: false
        readonly property bool playerConfigured: true
        readonly property bool playing: false
        readonly property bool powerSaver: false
        readonly property bool shuffle: false
        readonly property bool loop: false
        readonly property real duration: 240
        readonly property real position: 75
        readonly property var levels: []
        readonly property string title: player.trackTitle
        readonly property string artist: player.trackArtist
    }

    Rectangle {
        anchors.fill: parent
        color: "#030107"

        Original.MiniMusicWidget {
            id: reference
            x: 16
            y: 20
            enabled: false
        }

        Preview.Music {
            id: preview
            x: 445
            y: 20
            state: synthetic
            animationsEnabled: false
        }
    }

    function cleanup() {
        Services.MprisService.activePlayer = null
    }

    function typewriters(item, labels = []) {
        if (item._charCount !== undefined) {
            labels.push(item)
        } else {
            for (const child of item.children)
                typewriters(child, labels)
        }
        return labels
    }

    function visibleText(writer) {
        return writer.children.find(child => child.visible && child.text !== undefined)
    }

    function matchText(source, lab, expected) {
        const originalText = visibleText(source)
        const labText = visibleText(lab)
        tryCompare(originalText, "text", expected, 1800)
        compare(lab.text, expected)
        compare(labText.text, expected)
        compare(labText.color, originalText.color)
        compare(labText.fontInfo.family, originalText.fontInfo.family)
        compare(labText.font.pixelSize, originalText.font.pixelSize)
        compare(labText.font.weight, originalText.font.weight)
        compare(labText.elide, originalText.elide)
        fuzzyCompare(labText.paintedHeight, originalText.paintedHeight, 0.5)
        return labText
    }

    function test_text_roles() {
        const source = typewriters(reference)
        const lab = typewriters(preview)
        compare(source.length, 2)
        compare(lab.length, 2)
        for (const label of source)
            label.typeInterval = 1

        Services.MprisService.activePlayer = player
        matchText(source[0], lab[0], "Synthetic Horizons")
        matchText(source[1], lab[1], "Fictional Artist")

        player.trackTitle = ""
        player.trackArtist = ""
        matchText(source[0], lab[0], "Not Playing")
        matchText(source[1], lab[1], "Unknown Artist")

        Services.MprisService.activePlayer = null
        synthetic.media = false
        matchText(source[0], lab[0], "No Music")
        matchText(source[1], lab[1], "Open a music player to get started")

        Services.MprisService.activePlayer = player
        synthetic.media = true
        preview.availableWidth = 256
        compare(preview.width, 256)
        player.trackTitle = "Synthetic title with a deliberately long ending for the compact Music panel"
        const compactTitle = matchText(source[0], lab[0], player.trackTitle)
        grabImage(test)
        verify(compactTitle.truncated)
        const left = compactTitle.mapToItem(preview, 0, 0).x
        verify(left >= 0 && left + compactTitle.width <= preview.width)
    }
}
