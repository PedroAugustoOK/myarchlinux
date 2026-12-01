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

    SignalSpy { id: musicIntent; signalName: "intent" }

    function cleanup() {
        musicIntent.target = null
        musicIntent.clear()
        Services.MprisService.activePlayer = null
        player.position = 75.4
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

    function openMusic(width) {
        const scene = createTemporaryObject(sceneFactory, test, { width: width })
        scene.syntheticState.artwork = false
        scene.syntheticState.position = player.position
        scene.syntheticState.duration = player.length
        Services.MprisService.activePlayer = player
        scene.requestNamedPanel("music")
        tryVerify(() => scene.centerPill.activeItem !== null)
        const panel = scene.centerPill.activeItem
        tryCompare(panel.parent, "opacity", 1)
        return scene
    }

    function test_playback_and_missing_media() {
        const scene = openMusic(1280)
        const panel = scene.centerPill.activeItem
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

    function verifyGeometry(track, fill, thumb, trackHeight, thumbWidth) {
        tryCompare(track, "height", trackHeight)
        tryCompare(fill, "height", trackHeight)
        tryCompare(thumb, "width", thumbWidth)
        compare(thumb.height, thumbWidth)
        compare(thumb.radius, thumbWidth / 2)
        compare(track.radius, trackHeight / 2)
        fuzzyCompare(thumb.mapToItem(track, 0, thumb.height / 2).y, trackHeight / 2, 0.5)
    }

    function test_hover_press_and_compact_seek() {
        const scene = openMusic(320)
        const panel = scene.centerPill.activeItem
        const slider = findChild(panel, "musicProgress")
        const track = findChild(panel, "musicTrack")
        const fill = findChild(panel, "musicTrackFill")
        const thumb = findChild(panel, "musicThumb")
        const sourceArea = reference.children[0]
        const [sourceTrack, sourceFill, sourceThumb] = sourceArea.children
        const origin = slider.mapToItem(scene, 0, 0)
        verify(origin.x >= 0 && origin.x + slider.width <= scene.width
               && origin.y >= 0 && origin.y + slider.height <= scene.height,
               "compact slider bounds")
        musicIntent.target = panel
        verify(musicIntent.valid)
        musicIntent.clear()

        mouseMove(test, 500, 30)
        verifyGeometry(sourceTrack, sourceFill, sourceThumb, 3, 6)
        verifyGeometry(track, fill, thumb, 3, 6)

        const sourceX = sourceArea.width / 2
        const sourceY = sourceArea.height / 2
        mouseMove(sourceArea, sourceX, sourceY)
        tryCompare(sourceArea, "isInteractive", true)
        verifyGeometry(sourceTrack, sourceFill, sourceThumb, 5, 10)
        compare(player.position, 75.4)
        mousePress(sourceArea, sourceX, sourceY, Qt.LeftButton)
        verifyGeometry(sourceTrack, sourceFill, sourceThumb, 5, 12)
        fuzzyCompare(player.position, 120, player.length / sourceArea.width)
        mouseRelease(sourceArea, sourceX, sourceY, Qt.LeftButton)
        verifyGeometry(sourceTrack, sourceFill, sourceThumb, 5, 10)

        const sliderX = track.x + track.width / 2
        const sliderY = slider.height / 2
        mouseMove(slider, sliderX, sliderY)
        tryCompare(slider, "hovered", true)
        verifyGeometry(sourceTrack, sourceFill, sourceThumb, 3, 6)
        verifyGeometry(track, fill, thumb, 5, 10)
        compare(panel.state.position, 75.4)
        compare(musicIntent.count, 0)
        mousePress(slider, sliderX, sliderY, Qt.LeftButton)
        verify(slider.pressed)
        verifyGeometry(track, fill, thumb, 5, 12)
        mouseRelease(slider, sliderX, sliderY, Qt.LeftButton)
        verify(!slider.pressed)
        verifyGeometry(track, fill, thumb, 5, 10)
        const value = lastSeek(panel)
        fuzzyCompare(value, 120, panel.state.duration / (track.width - 12))
        fuzzyCompare(fill.width / track.width, sourceFill.width / sourceTrack.width, 0.01)

        mouseMove(test, 500, 30)
        verifyGeometry(track, fill, thumb, 3, 6)
    }

    function lastSeek(panel) {
        verify(musicIntent.count > 0)
        const [action, value] = musicIntent.signalArguments[musicIntent.count - 1]
        compare(action, "seek")
        compare(panel.state.position, value)
        return value
    }

    function test_pointer_mapping_and_keyboard() {
        const scene = openMusic(320)
        const panel = scene.centerPill.activeItem
        const slider = findChild(panel, "musicProgress")
        const track = findChild(panel, "musicTrack")
        const sourceArea = reference.children[0]
        const sourceY = sourceArea.height / 2
        const sliderY = slider.height / 2
        const fractions = [0.25, 0.75]
        const sourcePositions = []

        mousePress(sourceArea, sourceArea.width / 2, sourceY, Qt.LeftButton)
        for (const fraction of fractions) {
            mouseMove(sourceArea, fraction * sourceArea.width, sourceY, 0, Qt.LeftButton)
            fuzzyCompare(player.position, fraction * player.length, player.length / sourceArea.width)
            sourcePositions.push(player.position)
        }
        mouseRelease(sourceArea, 0.75 * sourceArea.width, sourceY, Qt.LeftButton)

        musicIntent.target = panel
        verify(musicIntent.valid)
        mousePress(slider, track.x + track.width / 2, sliderY, Qt.LeftButton)
        verify(slider.pressed)
        const handleWidth = slider.handle.width
        compare(handleWidth, 12)
        const travel = track.width - handleWidth
        for (let i = 0; i < fractions.length; ++i) {
            const fraction = fractions[i]
            const offset = fraction * track.width
            musicIntent.clear()
            mouseMove(slider, track.x + offset, sliderY, 0, Qt.LeftButton)
            const expected = (offset - handleWidth / 2) / travel
            const value = lastSeek(panel)
            fuzzyCompare(value, expected * panel.state.duration, panel.state.duration / travel)
            verify(i === 0 ? value < sourcePositions[i] : value > sourcePositions[i])
        }

        musicIntent.clear()
        mouseMove(slider, track.x + track.width - 1, sliderY, 0, Qt.LeftButton)
        compare(lastSeek(panel), panel.state.duration)
        musicIntent.clear()
        mouseMove(slider, track.x + 1, sliderY, 0, Qt.LeftButton)
        compare(lastSeek(panel), 0)
        mouseRelease(slider, track.x + 1, sliderY, Qt.LeftButton)
        compare(panel.state.position, 0)

        panel.state.position = 120
        compare(slider.value, 0.5)
        slider.forceActiveFocus()
        verify(slider.activeFocus)
        musicIntent.clear()
        keyClick(Qt.Key_Right)
        verify(lastSeek(panel) > 120)
        musicIntent.clear()
        keyClick(Qt.Key_Left)
        fuzzyCompare(lastSeek(panel), 120, 0.001)
    }

    function traceTrack(track, target, x, y, start, end) {
        compare(track.height, start)
        const samples = [{ elapsed: 0, progress: 0 }]
        const launch = Date.now()
        const record = () => samples.push({
            elapsed: Date.now() - launch,
            progress: (track.height - start) / (end - start)
        })
        track.heightChanged.connect(record)
        try {
            mouseMove(target, x, y, 0)
            tryCompare(track, "height", end, 300)
        } finally {
            track.heightChanged.disconnect(record)
        }
        verify(samples.length >= 4, "track motion exposes at least two interior frames")
        for (let i = 1; i < samples.length; ++i)
            verify(samples[i].progress > samples[i - 1].progress && samples[i].progress <= 1)
        return samples
    }

    function crossingTime(samples, progress) {
        for (let i = 1; i < samples.length; ++i) {
            const next = samples[i]
            if (next.progress < progress)
                continue
            const previous = samples[i - 1]
            const fraction = (progress - previous.progress) / (next.progress - previous.progress)
            return previous.elapsed + fraction * (next.elapsed - previous.elapsed)
        }
        fail("track did not reach " + progress)
    }

    function test_hover_track_motion() {
        const scene = openMusic(320)
        const slider = findChild(scene.centerPill.activeItem, "musicProgress")
        const track = findChild(slider, "musicTrack")
        const sourceArea = reference.children[0]
        const sourceTrack = sourceArea.children[0]
        mouseMove(test, 500, 30)
        tryCompare(sourceTrack, "height", 3)
        tryCompare(track, "height", 3)
        scene.animationsEnabled = true

        const sourceEnter = traceTrack(sourceTrack, sourceArea, sourceArea.width / 2, sourceArea.height / 2, 3, 5)
        const sourceExit = traceTrack(sourceTrack, test, 500, 30, 5, 3)
        const labEnter = traceTrack(track, slider, slider.width / 2, slider.height / 2, 3, 5)
        const labExit = traceTrack(track, test, 500, 30, 5, 3)
        for (const [first, second] of [[sourceEnter, labEnter], [sourceExit, labExit]]) {
            for (const progress of [0.25, 0.5, 0.75, 1])
                fuzzyCompare(crossingTime(second, progress), crossingTime(first, progress), 24,
                             "elapsed time at track progress " + progress)
        }

        scene.animationsEnabled = false
        mouseMove(slider, slider.width / 2, slider.height / 2, 0)
        compare(track.height, 5)
        mouseMove(test, 500, 30, 0)
        compare(track.height, 3)
    }
}
