import QtQuick
import QtTest
import qs.Core
import VisualOriginal as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "TrayRowDifferential"
    width: 510
    height: 110
    visible: true
    when: windowShown

    readonly property string label: "A long synthetic tray action label"
    property int rowWidth: 220
    property bool entryEnabled: true

    QtObject {
        id: menu
        signal closeRequested()
    }

    Rectangle {
        anchors.fill: parent
        color: "#030107"

        Original.TrayMenuItemDelegate {
            id: reference
            x: 10
            y: 20
            width: test.rowWidth
            height: implicitHeight
            menuRoot: menu
            index: 0
            modelData: ({ text: test.label, enabled: test.entryEnabled, checkState: Qt.Unchecked })
        }

        Preview.TrayMenuItem {
            id: preview
            x: 265
            y: 20
            width: test.rowWidth
            entry: ({ id: "fixture", text: test.label, enabled: test.entryEnabled })
            animationsEnabled: false
        }
    }

    SignalSpy { id: sourceActivation; target: menu; signalName: "closeRequested" }
    SignalSpy { id: previewActivation; target: preview; signalName: "activated" }

    function peakRed(image, text) {
        const point = text.mapToItem(test, 0, 0)
        let peak = 0
        for (let y = 0; y < Math.ceil(text.height); ++y)
            for (let x = 0; x < Math.floor(text.width); ++x)
                peak = Math.max(peak, image.red(Math.floor(point.x) + x, Math.floor(point.y) + y))
        verify(peak > 55, "visible tray label ink")
        return peak
    }

    function test_label_and_activation_data() {
        return [
            { tag: "enabled-wide", enabled: true, width: 220 },
            { tag: "disabled-wide", enabled: false, width: 220 },
            { tag: "enabled-compact", enabled: true, width: 112 },
            { tag: "disabled-compact", enabled: false, width: 112 }
        ]
    }

    function test_label_and_activation(data) {
        rowWidth = data.width
        entryEnabled = data.enabled
        mouseMove(test, 500, 80)
        tryVerify(() => reference.color.a === 0 && preview.color.a === 0)
        const sourceText = reference.children[0].children.find(child => child.text === label)
        const previewText = findChild(preview, "trayLabel")
        verify(sourceText && previewText)
        compare(reference.height, 32)
        compare(preview.height, reference.height)
        tryCompare(sourceText, "width", data.width - 24)
        tryCompare(previewText, "width", sourceText.width)
        compare(previewText.text, sourceText.text)
        compare(previewText.fontInfo.family, sourceText.fontInfo.family)
        compare(previewText.font.pixelSize, sourceText.font.pixelSize)
        compare(previewText.font.weight, sourceText.font.weight)

        const image = grabImage(test)
        compare(sourceText.truncated, data.width === 112)
        compare(previewText.truncated, sourceText.truncated)
        const sourceRed = peakRed(image, sourceText)
        const previewRed = peakRed(image, previewText)
        if (data.enabled) {
            compare(sourceText.color, Theme.fg)
            compare(previewText.color, sourceText.color)
            fuzzyCompare(previewRed, sourceRed, 2)
        } else {
            compare(sourceText.color, Theme.muted)
            compare(previewText.color, "#aaa3b3")
            verify(previewRed > sourceRed + 50, "lab disabled label is brighter")
        }

        sourceActivation.clear()
        previewActivation.clear()
        mouseClick(reference, reference.width / 2, reference.height / 2)
        mouseClick(preview, preview.width / 2, preview.height / 2)
        compare(sourceActivation.count, data.enabled ? 1 : 0)
        compare(previewActivation.count, sourceActivation.count)
    }
}
