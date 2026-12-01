import QtQuick
import QtTest
import qs.Core.Services as Services
import VisualOriginal as Original
import "../../experiments/visual/preview" as Preview

TestCase {
    id: test
    name: "MusicProgressDifferential"
    width: 1280
    height: 780
    visible: true
    when: windowShown

    QtObject {
        id: player
        property real position: 75.4
        property real length: 240
        readonly property bool canSeek: true
    }

    Rectangle {
        x: 20
        y: 10
        width: 400
        height: 46
        color: "#030107"

        Original.MusicProgressBar {
            id: reference
            x: 10
            y: 10
            width: 380
            height: implicitHeight
            isVisibleOnScreen: false
            enabled: false
        }
    }

    Component {
        id: sceneFactory
        Preview.PreviewScene {
            y: 58
            width: 1280
            height: 720
            singlePill: true
            animationsEnabled: false
            mediaMode: 1
        }
    }

    function cleanup() {
        Services.MprisService.activePlayer = null
    }

    function matchTimeText(first, second, expected) {
        compare(first.text, expected)
        compare(second.text, expected)
        compare(second.fontInfo.family, first.fontInfo.family)
        compare(second.font.pixelSize, first.font.pixelSize)
        compare(second.font.weight, first.font.weight)
        compare(second.color, first.color)
        fuzzyCompare(second.paintedWidth, first.paintedWidth, 0.5)
        fuzzyCompare(second.paintedHeight, first.paintedHeight, 0.5)
    }

    function verifyInk(image, label) {
        const origin = label.mapToItem(test, 0, 0)
        const background = image.red(Math.round(origin.x) - 2, Math.round(origin.y) + 2)
        let ink = 0
        for (let y = 0; y < Math.ceil(label.paintedHeight); ++y)
            for (let x = 0; x < Math.ceil(label.paintedWidth); ++x)
                if (image.red(Math.round(origin.x) + x, Math.round(origin.y) + y) > background + 25)
                    ++ink
        verify(ink > 6, "visible ink for " + label.text + " at " + origin + ": " + ink)
    }

    function test_playback_and_missing_media() {
        const scene = createTemporaryObject(sceneFactory, test)
        scene.syntheticState.artwork = false
        scene.syntheticState.position = player.position
        scene.syntheticState.duration = player.length
        Services.MprisService.activePlayer = player
        scene.requestNamedPanel("music")
        tryVerify(() => scene.centerPill.activeItem !== null)
        const panel = scene.centerPill.activeItem
        tryCompare(panel.parent, "opacity", 1)
        const progress = findChild(panel, "musicProgress")
        const track = findChild(panel, "musicTrack")
        const fill = findChild(panel, "musicTrackFill")
        const thumb = findChild(panel, "musicThumb")
        const elapsed = findChild(panel, "musicElapsed")
        const duration = findChild(panel, "musicDuration")
        const [sourceArea, sourceTime] = reference.children
        const [sourceTrack, sourceFill, sourceThumb] = sourceArea.children
        const sourceElapsed = sourceTime.children[0]
        const sourceDuration = sourceTime.children[2]

        verify(waitForRendering(scene))
        matchTimeText(sourceElapsed, elapsed, "1:15")
        matchTimeText(sourceDuration, duration, "4:00")
        const frame = grabImage(test)
        for (const label of [sourceElapsed, sourceDuration, elapsed, duration])
            verifyInk(frame, label)
        verify(progress.enabled && thumb.visible)
        compare(track.height, sourceTrack.height)
        compare(track.radius, sourceTrack.radius)
        fuzzyCompare(track.color.a, sourceTrack.opacity, 0.004)
        fuzzyCompare(track.color.r, sourceTrack.color.r, 0.004)
        compare(fill.color, sourceFill.color)
        compare(thumb.color, sourceThumb.color)
        compare(thumb.width, sourceThumb.width)
        fuzzyCompare(fill.width / track.width, sourceFill.width / sourceTrack.width, 0.005)

        Services.MprisService.activePlayer = null
        scene.mediaMode = 0
        matchTimeText(sourceElapsed, elapsed, "0:00")
        matchTimeText(sourceDuration, duration, "0:00")
        compare(progress.value, 0)
        verify(!progress.enabled && !thumb.visible && !sourceThumb.visible)

        scene.mediaMode = 1
        scene.syntheticState.position = NaN
        scene.syntheticState.duration = Infinity
        compare(elapsed.text, "0:00")
        compare(duration.text, "0:00")
        compare(progress.value, 0)
        verify(!progress.enabled)
        scene.syntheticState.duration = 240
        scene.syntheticState.position = -1
        compare(elapsed.text, "0:00")
        compare(progress.value, 0)
        verify(progress.enabled)
    }
}
