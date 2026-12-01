import QtQuick
import QtTest
import qs.Core as Core
import qs.Core.Services as Services
import VisualOriginal as Original
import "../../experiments/visual/preview" as Preview

TestCase {
    id: test
    name: "MusicVisualizerDifferential"
    width: 1280
    height: 760
    visible: true
    when: windowShown

    Original.MusicCavaBars {
        id: reference
        width: 280
        height: implicitHeight
    }

    Component {
        id: previewFactory
        Preview.PreviewScene {
            y: 30
            width: 1280
            height: 720
            singlePill: true
            mediaMode: 2
            animationsEnabled: false
        }
    }

    function init() {
        Core.Constants.durationFactor = 0
        Services.MprisService.isPlaying = true
        Services.SystemInfoService.powerProfile = "balanced"
        reference.cavaData = []
    }

    function cleanup() {
        Core.Constants.durationFactor = 1
        Services.MprisService.isPlaying = false
        Services.SystemInfoService.powerProfile = "balanced"
    }

    function openPair() {
        const scene = createTemporaryObject(previewFactory, test)
        scene.syntheticState.artwork = false
        scene.syntheticState.levels = []
        scene.requestNamedPanel("music")
        tryVerify(() => scene.centerPill.activeItem !== null)
        const visualizer = findChild(scene.centerPill.activeItem, "musicVisualizer")
        const slots = reference.children[0].children.filter(child => child.width === 3 && child.children.length === 1)
        compare(slots.length, 28)
        return {
            scene: scene,
            first: slots.map(slot => slot.children[0]),
            second: slots.map((slot, index) => findChild(visualizer, "musicBar-" + index)),
        }
    }

    function useLevels(pair, levels) {
        reference.cavaData = levels
        pair.scene.syntheticState.levels = levels
    }

    function compareBars(pair, levels, active) {
        for (let i = 0; i < 28; ++i) {
            const a = pair.first[i]
            const b = pair.second[i]
            const index = Math.floor(i * 35 / 27)
            const expectedHeight = 2 + (active ? 0.16 * (levels[index] ?? 0) : 0)
            compare(a.width, 3)
            compare(b.width, a.width)
            compare(b.radius, a.radius)
            compare(b.color, a.color)
            fuzzyCompare(a.height, expectedHeight, 0.01)
            fuzzyCompare(b.height, a.height, 0.01)
            fuzzyCompare(b.y, a.y, 0.01)
            compare(a.parent.x, i * 5)
            compare(b.parent.x, a.parent.x)
        }
    }

    function test_geometry_and_state() {
        const pair = openPair()
        const levels = Array.from({ length: 36 }, (_, i) => (i * 13) % 101)
        useLevels(pair, levels)
        compareBars(pair, levels, true)

        pair.scene.mediaMode = 1
        Services.MprisService.isPlaying = false
        compareBars(pair, levels, false)

        pair.scene.mediaMode = 2
        Services.MprisService.isPlaying = true
        pair.scene.syntheticState.performance = "power-saver"
        Services.SystemInfoService.powerProfile = "power-saver"
        compareBars(pair, levels, false)

        pair.scene.syntheticState.performance = "balanced"
        Services.SystemInfoService.powerProfile = "balanced"
        useLevels(pair, [])
        compareBars(pair, [], true)

        pair.scene.syntheticState.levels = [150, -40]
        compare(pair.second[0].height, 18)
        compare(pair.second[1].height, 2)
        compare(pair.second[27].height, 2)
    }

    function checkMotion(pair, target) {
        let interior = 0
        let previous = pair.first[0].height
        for (let sample = 0; sample < 9; ++sample) {
            wait(16)
            const height = pair.first[0].height
            if (height !== previous && height > 2.1 && height < 17.9)
                ++interior
            verify(target === 18 ? height >= previous : height <= previous)
            previous = height
            for (const index of [0, 13, 27])
                fuzzyCompare(pair.second[index].height, pair.first[index].height, 0.8)
        }
        verify(interior >= 2)
        tryCompare(pair.first[0], "height", target)
        tryCompare(pair.second[0], "height", target)
    }

    function test_motion() {
        const pair = openPair()
        Core.Constants.durationFactor = 1
        pair.scene.animationsEnabled = true
        const high = Array(36).fill(100)
        useLevels(pair, high)
        checkMotion(pair, 18)
        useLevels(pair, [])
        checkMotion(pair, 2)

        useLevels(pair, high)
        tryVerify(() => pair.second[0].height > 2.1 && pair.second[0].height < 17.9, 80)
        pair.scene.animationsEnabled = false
        wait(17)
        compare(pair.second[0].height, 18)
        pair.scene.mediaMode = 1
        compare(pair.second[0].height, 2)
    }
}
