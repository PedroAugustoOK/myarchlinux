import QtQuick
import QtTest
import VisualOriginal as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "UsageMetricDifferential"
    width: 640
    height: 220
    visible: true
    when: windowShown

    Rectangle {
        x: 12
        y: 20
        width: 280
        height: 140
        color: preview.color
        Original.SystemUsageMetric {
            id: reference
            x: 12
            y: 24
            width: implicitWidth
            height: implicitHeight
        }
    }

    Preview.UsageCard {
        id: preview
        x: 330
        y: 20
        width: 280
        height: implicitHeight
        kind: "memory"
        title: "Synthetic RAM"
        animationsEnabled: false
    }

    function matches(a, b) {
        compare(a.text, b.text)
        compare(a.fontInfo.family, b.fontInfo.family)
        compare(a.font.pixelSize, b.font.pixelSize)
        compare(a.font.weight, b.font.weight)
        compare(a.color, b.color)
        fuzzyCompare(b.paintedWidth, a.paintedWidth, 0.5)
        fuzzyCompare(b.paintedHeight, a.paintedHeight, 0.5)
    }

    function compareInk(image, a, b) {
        const first = a.mapToItem(test, 0, 0)
        const second = b.mapToItem(test, 0, 0)
        let visibleInk = 0
        for (let y = 0; y < Math.floor(a.paintedHeight); ++y)
            for (let x = 0; x < Math.floor(a.paintedWidth); ++x) {
                const left = image.red(Math.round(first.x) + x, Math.round(first.y) + y)
                const right = image.red(Math.round(second.x) + x, Math.round(second.y) + y)
                verify(Math.abs(left - right) <= 2)
                if (left > 55)
                    ++visibleInk
            }
        verify(visibleInk > 10)
    }

    function test_metric_text_data() {
        return [
            { tag: "used", label: "used", value: "3.1 GiB" },
            { tag: "temperature", label: "temp", value: "61 °C" },
            { tag: "vram", label: "vram", value: "4.0 GiB" },
        ]
    }

    function test_metric_text(data) {
        preview.width = 280
        reference.label = data.label
        reference.value = data.value
        preview.metrics = [{ label: data.label, value: data.value }]
        verify(waitForRendering(preview))
        const [firstLabel, firstValue] = reference.children
        const label = findChild(preview, "memoryMetricLabel-" + data.label)
        const value = findChild(preview, "memoryMetric-" + data.label)
        verify(label !== null && value !== null)
        compare(label.text, data.label.toUpperCase())
        compare(value.x - label.x - label.width, 4)
        compare(firstValue.x - firstLabel.x - firstLabel.width, 4)
        matches(firstLabel, label)
        matches(firstValue, value)
        const image = grabImage(test)
        compareInk(image, firstLabel, label)
        compareInk(image, firstValue, value)
    }

    function test_compact_value() {
        preview.width = 232
        preview.metrics = [{ label: "used", value: "A deliberately wide synthetic metric value ".repeat(5) }]
        const value = findChild(preview, "memoryMetric-used")
        const label = findChild(preview, "memoryMetricLabel-used")
        const ring = findChild(preview, "memoryRing")
        tryVerify(() => value.truncated)
        verify(label.visible && !label.truncated)
        const right = value.mapToItem(preview, value.width, 0).x
        verify(right <= ring.mapToItem(preview, 0, 0).x - 13.5)
    }
}
