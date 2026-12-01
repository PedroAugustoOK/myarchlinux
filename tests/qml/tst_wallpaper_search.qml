import QtQuick
import QtTest
import qs.Core
import qs.Core.Components as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "WallpaperSearchDifferential"
    width: 1060
    height: 310
    visible: true
    when: windowShown

    property int allocation: 1008

    QtObject {
        id: localGallery
        readonly property var items: [
            { id: "fixture-ridge", name: "Ridge Fixture" },
            { id: "fixture-lake", name: "Lake Fixture" }
        ]
        readonly property string appliedId: ""
    }

    Rectangle {
        anchors.fill: parent
        color: "#030107"

        Original.ThemedSearchBar {
            id: reference
            x: 16
            y: 15
            width: test.allocation
            height: preferredHeight
            preferredHeight: 38
            customSize: Constants.sizeMd
            placeholderText: "Search wallpapers..."
            autoFocus: false
            showClearButton: false
        }

        Preview.WallpaperSelector {
            id: preview
            x: 16
            y: 70
            availableWidth: test.allocation
            wallpaperState: localGallery
            animationsEnabled: false
        }

        Item { id: focusSink }
    }

    SignalSpy { id: searchSpy; target: reference; signalName: "searchRequested" }
    SignalSpy { id: wallpaperSpy; target: preview; signalName: "wallpaperRequested" }

    function cleanup() {
        focusSink.forceActiveFocus()
        reference.text = ""
        preview.query = ""
    }

    function typeQuery(field) {
        mouseClick(field, field.width / 2, field.height / 2)
        verify(field.activeFocus)
        keyClick(Qt.Key_R)
        keyClick(Qt.Key_I)
        compare(field.text, "ri")
    }

    function test_field_data() {
        return [{ tag: "1008", width: 1008 }, { tag: "240", width: 240 }]
    }

    function test_field(data) {
        allocation = data.width
        const sourceInput = reference.textField
        const labInput = preview.initialFocusItem
        const surface = findChild(preview, "wallpaperSearch")
        tryCompare(surface, "width", allocation)
        compare(surface.height, reference.height)
        compare(surface.radius, reference.backgroundRadius)
        compare(labInput.font.family, sourceInput.font.family)
        compare(labInput.font.pixelSize, sourceInput.font.pixelSize)
        compare(labInput.font.weight, sourceInput.font.weight)
        compare(labInput.color, sourceInput.color)
        compare(labInput.placeholderText, sourceInput.placeholderText)
        compare(labInput.placeholderTextColor, "#aaa3b3")
        compare(sourceInput.placeholderTextColor, Theme.muted)
        compare(surface.color, "#211e27")
        compare(reference.backgroundColor, Theme.bgSecondary)

        const sourceLeft = sourceInput.mapToItem(reference, 0, 0).x
        const labLeft = labInput.mapToItem(surface, 0, 0).x
        compare(labLeft - sourceLeft, 7)
        tryVerify(() => sourceLeft + sourceInput.width <= allocation)
        tryVerify(() => labLeft + labInput.width <= allocation,
                  500, "the lab field fits the settled Gallery row")

        searchSpy.clear()
        wallpaperSpy.clear()
        typeQuery(sourceInput)
        compare(searchSpy.count, 2)
        typeQuery(labInput)
        compare(preview.query, "ri")
        compare(preview.results.length, 1)
        compare(preview.results[0].id, "fixture-ridge")
        compare(preview.selectedIndex, 0)
        compare(wallpaperSpy.count, 0)
    }
}
