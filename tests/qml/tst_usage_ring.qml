import QtQuick
import QtTest
import qs.Core as Core
import VisualOriginal as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "UsageRingDifferential"
    width: 600
    height: 180
    visible: true
    when: windowShown

    Original.SystemUsageCard {
        id: reference
        x: 20
        y: 22
        width: 260
        height: implicitHeight
        title: "Synthetic CPU"
    }

    Rectangle {
        x: 330
        y: 22
        width: 210
        height: reference.height
        color: Core.Theme.bgTertiary
        Preview.UsageRing {
            id: preview
            anchors.centerIn: parent
            animationsEnabled: false
        }
    }

    function init() {
        Core.Constants.durationFactor = 0
        Core.Constants.animNormal = 0
        preview.animationsEnabled = false
        reference.usage = 0
        preview.usage = 0
    }

    function cleanup() {
        preview.animationsEnabled = false
        Core.Constants.durationFactor = 1
        Core.Constants.animNormal = 250
    }

    function sourceRing(item) {
        if (item.segmentCount === 24)
            return item
        for (const child of item.children) {
            const ring = sourceRing(child)
            if (ring)
                return ring
        }
        return null
    }

    function getPair() {
        const original = sourceRing(reference)
        verify(original !== null)
        const first = original.children.filter(item => item.lit !== undefined)
        const second = preview.children.filter(item => item.lit !== undefined)
        compare(first.length, 24)
        compare(second.length, 24)
        return { first: first, second: second, sourceRing: original }
    }

    function useValue(percentage) {
        reference.usage = percentage
        preview.usage = percentage
    }

    function renderedPixel(image, segment) {
        const point = segment.mapToItem(test, segment.width / 2, segment.height / 2)
        return image.pixel(Math.round(point.x), Math.round(point.y))
    }

    function test_geometry_and_color() {
        const pair = getPair()
        compare(pair.sourceRing.width, 90)
        compare(preview.width, 90)
        for (const percentage of [0, 60, 75, 100]) {
            useValue(percentage)
            compare(preview.activeSegments, pair.sourceRing.activeSegments)
            const image = grabImage(test)
            for (let i = 0; i < pair.first.length; ++i) {
                const a = pair.first[i]
                const b = pair.second[i]
                fuzzyCompare(b.x, a.x, 0.001)
                fuzzyCompare(b.y, a.y, 0.001)
                compare(b.width, a.width)
                compare(b.height, a.height)
                compare(b.rotation, a.rotation)
                compare(b.lit, a.lit)
                compare(b.segmentColor, a.segmentColor)
                compare(b.color, a.color)
                const left = renderedPixel(image, a)
                const right = renderedPixel(image, b)
                fuzzyCompare(right.r, left.r, 2 / 255)
                fuzzyCompare(right.g, left.g, 2 / 255)
                fuzzyCompare(right.b, left.b, 2 / 255)
                verify(b.active ? right.r > 0.55 : right.r < 0.2)
            }
        }
        verify(pair.second[23].segmentColor.r > pair.second[0].segmentColor.r)
        preview.usage = 150
        compare(preview.activeSegments, 24)
        preview.usage = -10
        compare(preview.activeSegments, 0)
    }

    function checkTrack(reference, adapted, target, segment) {
        let interior = 0
        // Two animation groups can report progress on adjacent frames.
        for (let i = 1; i < reference.length - 1; ++i) {
            const lit = reference[i]
            const previous = reference[i - 1]
            const next = reference[i + 1]
            verify(target === 1 ? lit >= previous : lit <= previous)
            if (lit > 0.02 && lit < 0.98 && lit !== previous)
                ++interior
            verify(adapted[i] >= Math.min(previous, next) - 0.04
                   && adapted[i] <= Math.max(previous, next) + 0.04,
                   "segment " + segment + " target " + target + " sample " + i
                   + ": " + adapted[i] + " outside " + previous + " / " + lit + " / " + next)
        }
        verify(interior >= 2, "staggered track must move through interior values")
        compare(reference[reference.length - 1], target)
    }

    function compareMotion(pair, target) {
        const tracks = [0, 11, 23].map(index => ({
            index: index,
            first: pair.first[index],
            second: pair.second[index],
            referenceTrace: [pair.first[index].lit],
            adaptedTrace: [pair.second[index].lit],
        }))
        for (let i = 0; i < 21; ++i) {
            wait(25)
            verify(tracks[0].first.lit >= tracks[1].first.lit && tracks[1].first.lit >= tracks[2].first.lit)
            verify(tracks[0].second.lit >= tracks[1].second.lit && tracks[1].second.lit >= tracks[2].second.lit)
            for (const track of tracks) {
                track.referenceTrace.push(track.first.lit)
                track.adaptedTrace.push(track.second.lit)
                const amount = track.second.lit
                fuzzyCompare(track.second.color.a, preview.inactive.a + (1 - preview.inactive.a) * amount, 0.004)
            }
        }
        for (const track of tracks) {
            checkTrack(track.referenceTrace, track.adaptedTrace, target, track.index)
            checkTrack(track.adaptedTrace, track.referenceTrace, target, track.index)
        }
    }

    function startPreparedSweep(pair, from, target) {
        Core.Constants.durationFactor = 0
        Core.Constants.animNormal = 0
        preview.animationsEnabled = false
        useValue(target === 1 ? 100 : 0)
        for (let i = 0; i < 24; ++i) {
            const a = pair.first[i]
            const b = pair.second[i]
            compare(a.active, target === 1)
            compare(b.active, a.active)
            compare(a.staggerDelay, b.staggerDelay)
            a.lit = from
            b.lit = from
        }
        Core.Constants.durationFactor = 1
        Core.Constants.animNormal = 250
        preview.animationsEnabled = true
        // Commit the new targets before comparing the two animation groups.
        wait(20)
        for (let i = 0; i < 24; ++i) {
            pair.first[i].syncLit()
            pair.second[i].syncLit()
        }
    }

    function test_motion() {
        const pair = getPair()
        startPreparedSweep(pair, 0, 1)
        compareMotion(pair, 1)
        startPreparedSweep(pair, 1, 0)
        compareMotion(pair, 0)

        preview.usage = 100
        tryVerify(() => pair.second[0].lit > 0 && pair.second[23].lit === 0, 150)
        preview.animationsEnabled = false
        for (const segment of pair.second)
            compare(segment.lit, 1)
    }
}
