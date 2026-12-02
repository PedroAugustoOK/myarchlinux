import QtQuick
import QtTest
import qs.Core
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
        property bool playerConfigured: true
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
        preview.animationsEnabled = false
        preview.availableWidth = 410
        Services.MprisService.activePlayer = null
        Services.SettingsService.musicPlayer = "fixture-player"
        synthetic.media = true
        synthetic.playerConfigured = true
        player.trackTitle = "Synthetic Horizons"
        player.trackArtist = "Fictional Artist"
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

    function textWithValue(item, value) {
        if (item.text !== undefined && item.text === value)
            return item
        for (const child of item.children) {
            const match = textWithValue(child, value)
            if (match)
                return match
        }
        return null
    }

    function compareBadge(sourceText, labText, expected) {
        compare(sourceText.text, expected)
        compare(labText.text, expected)
        compare(labText.fontInfo.family, sourceText.fontInfo.family)
        compare(labText.font.pixelSize, sourceText.font.pixelSize)
        compare(labText.font.weight, sourceText.font.weight)
        compare(labText.font.pixelSize, 10)
        verify(labText.font.bold && sourceText.font.bold)
        const sourceSurface = sourceText.parent
        const labSurface = labText.parent
        compare(labSurface.height, sourceSurface.height)
        compare(labSurface.radius, sourceSurface.radius)
        compare(labSurface.height, 24)
        compare(labSurface.radius, 12)
        tryVerify(() => Math.abs(sourceSurface.width - sourceText.implicitWidth - 24) <= 0.5)
        tryVerify(() => Math.abs(labSurface.width - labText.implicitWidth - 24) <= 0.5)
        fuzzyCompare(labSurface.width, sourceSurface.width, 0.5)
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

    function test_player_badge_roles() {
        const configuredSource = textWithValue(reference, "Synthetic Player")
        const configuredLab = textWithValue(preview, "Synthetic Player")
        verify(configuredSource && configuredLab)
        compare(reference.width, 410)
        compare(preview.width, reference.width)
        compareBadge(configuredSource, configuredLab, "Synthetic Player")
        compare(configuredSource.color, Theme.fg)
        compare(configuredLab.color, configuredSource.color)
        compare(configuredSource.parent.color, Theme.bgSecondary)
        compare(configuredLab.parent.color, "#292531")

        Services.SettingsService.musicPlayer = "none"
        synthetic.playerConfigured = false
        const unconfiguredSource = textWithValue(reference, "Configure Player")
        const unconfiguredLab = textWithValue(preview, "Configure Player")
        verify(unconfiguredSource && unconfiguredLab)
        compareBadge(unconfiguredSource, unconfiguredLab, "Configure Player")
        compare(unconfiguredSource.color, Theme.bg)
        compare(unconfiguredLab.color, "#030107")
        compare(unconfiguredSource.parent.color, Theme.accent)
        compare(unconfiguredLab.parent.color, unconfiguredSource.parent.color)

        synthetic.media = false
        const originalHint = typewriters(reference)[1]
        const previewHint = typewriters(preview)[1]
        tryCompare(visibleText(originalHint), "text", "Click below to configure")
        compare(visibleText(previewHint).text, "Click below to configure")

        Services.SettingsService.musicPlayer = "fixture-player"
        synthetic.playerConfigured = true
        compare(textWithValue(reference, "Synthetic Player").text, "Synthetic Player")
        compare(textWithValue(preview, "Synthetic Player").text, "Synthetic Player")
        tryCompare(visibleText(originalHint), "text", "Open a music player to get started")
        compare(visibleText(previewHint).text, "Open a music player to get started")
    }

    function verifyProgress(source, lab, target) {
        let previousSource = 0
        let previousLab = 0
        let interior = 0
        for (let sample = 0; sample < 6; ++sample) {
            wait(32)
            verify(target.startsWith(source.text) && target.startsWith(lab.text))
            verify(source.text.length >= previousSource && lab.text.length >= previousLab)
            fuzzyCompare(lab.text.length, source.text.length, 1)
            if (source.text.length > previousSource && source.text.length < target.length)
                ++interior
            previousSource = source.text.length
            previousLab = lab.text.length
        }
        verify(interior >= 2, "the source shows multiple changing interior prefixes")
    }

    function test_title_motion() {
        const originalWriter = typewriters(reference)[0]
        const labWriter = typewriters(preview)[0]
        originalWriter.typeInterval = 30
        compare(labWriter.typeInterval, originalWriter.typeInterval)
        const source = visibleText(originalWriter)
        const lab = visibleText(labWriter)
        Services.MprisService.activePlayer = player
        preview.animationsEnabled = true

        const first = "Opening phrase for this synthetic track"
        player.trackTitle = first
        verifyProgress(source, lab, first)
        verify(source.text.length < first.length && lab.text.length < first.length)

        const replacement = "Replacement track title"
        player.trackTitle = replacement
        verify(replacement.startsWith(source.text) && replacement.startsWith(lab.text))
        verifyProgress(source, lab, replacement)
        tryCompare(source, "text", replacement, 1200)
        tryCompare(lab, "text", replacement, 1200)

        const reduced = "Show the complete title after reduced motion"
        player.trackTitle = reduced
        tryVerify(() => lab.text.length > 0 && lab.text.length < reduced.length, 300)
        preview.animationsEnabled = false
        compare(lab.text, reduced)
        wait(70)
        compare(lab.text, reduced)
    }
}
