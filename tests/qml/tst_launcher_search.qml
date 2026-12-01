import QtQuick
import QtTest
import qs.Core
import qs.Core.Components as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "LauncherSearchDifferential"
    width: 1360
    height: 470
    visible: true
    when: windowShown
    property int allocation: 640

    Rectangle {
        anchors.fill: parent
        color: "#030107"

        Original.ThemedSearchBar {
            id: reference
            x: 16
            y: 20
            width: test.allocation
            height: preferredHeight
            autoFocus: false
            showClearButton: false
            placeholderText: preview.initialFocusItem.placeholderText
        }

        Preview.Launcher {
            id: preview
            x: 685
            y: 20
            width: test.allocation
            animationsEnabled: false
        }

        Item { id: focusSink }
    }

    SignalSpy { id: searchSpy; target: reference; signalName: "searchRequested" }
    SignalSpy { id: activationSpy; target: preview; signalName: "activationRequested" }

    function cleanup() {
        focusSink.forceActiveFocus()
        reference.text = ""
        preview.query = ""
    }

    function peakRed(image, field) {
        const origin = field.mapToItem(test, 0, 0)
        let peak = 0
        for (let y = 0; y < Math.floor(field.height); ++y)
            for (let x = 0; x < Math.min(180, Math.floor(field.width)); ++x)
                peak = Math.max(peak, image.red(Math.floor(origin.x) + x, Math.floor(origin.y) + y))
        verify(peak > 55, "visible search text")
        return peak
    }

    function typeQuery(field) {
        mouseClick(field, field.width / 2, field.height / 2)
        verify(field.activeFocus)
        keyClick(Qt.Key_N)
        keyClick(Qt.Key_O)
        compare(field.text, "no")
    }

    function test_text_and_focus_data() {
        return [{ tag: "640", width: 640 }, { tag: "260", width: 260 }]
    }

    function test_text_and_focus(data) {
        allocation = data.width
        const sourceInput = reference.textField
        const labInput = preview.initialFocusItem
        const labSurface = findChild(preview, "launcherSearch")
        tryCompare(labSurface, "width", allocation)
        compare(labSurface.height, reference.height)
        compare(labSurface.radius, reference.backgroundRadius)
        compare(reference.backgroundColor, Theme.bgSecondary)
        compare(labSurface.color, "#211e27")
        compare(labInput.font.family, sourceInput.font.family)
        compare(labInput.font.pixelSize, sourceInput.font.pixelSize)
        compare(labInput.font.weight, sourceInput.font.weight)
        compare(labInput.color, sourceInput.color)
        compare(sourceInput.placeholderTextColor, Theme.muted)
        compare(labInput.placeholderTextColor, "#aaa3b3")
        compare(sourceInput.placeholderText, labInput.placeholderText)

        const placeholder = grabImage(test)
        const sourceLeft = sourceInput.mapToItem(reference, 0, 0).x
        const labLeft = labInput.mapToItem(labSurface, 0, 0).x
        compare(labLeft - sourceLeft, 7)
        verify(sourceLeft + sourceInput.width <= allocation)
        verify(labLeft + labInput.width <= allocation)
        verify(peakRed(placeholder, labInput) > peakRed(placeholder, sourceInput) + 30)

        searchSpy.clear()
        activationSpy.clear()
        typeQuery(sourceInput)
        compare(searchSpy.count, 2)
        typeQuery(labInput)
        compare(preview.query, "no")
        compare(preview.results.length, 1)
        compare(preview.results[0].name, "Notes Laboratory")
        compare(activationSpy.count, 0)

        focusSink.forceActiveFocus()
        const typed = grabImage(test)
        fuzzyCompare(peakRed(typed, labInput), peakRed(typed, sourceInput), 8)
    }
}
