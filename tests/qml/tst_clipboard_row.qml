import QtQuick
import QtTest
import qs.Core
import VisualOriginal as Original
import "../../experiments/visual/preview/panels" as Preview

TestCase {
    id: test
    name: "ClipboardRowDifferential"
    width: 1360
    height: 460
    visible: true
    when: windowShown

    property int allocation: 640
    readonly property string entryText: "A long synthetic clipboard entry for checking compact elision and copy routing"
    readonly property string entryId: "example"
    readonly property string fullLine: entryId + "\t" + entryText

    QtObject {
        id: synthetic
        readonly property var entry: ({ itemId: test.entryId, text: test.entryText, isImage: false })
        property var history: [entry]
    }

    Rectangle {
        anchors.fill: parent
        color: "#030107"

        Original.ClipboardItemDelegate {
            id: reference
            x: 16
            y: 72
            width: test.allocation
            itemText: test.entryText
            itemId: test.entryId
            itemFullLine: test.fullLine
            isImg: false
            isCurrent: preview.selectedIndex === 0
        }

        Preview.Clipboard {
            id: preview
            x: 685
            y: 20
            width: test.allocation
            historyState: synthetic
            animationsEnabled: false
        }
    }

    SignalSpy { id: sourceCopy; target: reference; signalName: "copyRequested" }
    SignalSpy { id: labCopy; target: preview; signalName: "copyRequested" }
    SignalSpy { id: sourceDelete; target: reference; signalName: "deleteRequested" }

    function cleanup() {
        preview.animationsEnabled = false
        synthetic.history = [synthetic.entry]
        reference.isDeletingAnim = false
        tryCompare(reference, "height", 44)
        tryCompare(reference, "opacity", 1)
    }

    function labelWith(item) {
        if (item.text === entryText)
            return item
        for (const child of item.children) {
            const label = labelWith(child)
            if (label)
                return label
        }
        return null
    }

    function test_roles_and_copy_data() {
        return [{ tag: "640", width: 640 }, { tag: "260", width: 260 }]
    }

    function test_roles_and_copy(data) {
        allocation = data.width
        preview.selectedIndex = 0
        const list = findChild(preview, "clipboardList")
        tryVerify(() => list.itemAtIndex(0) !== null)
        const row = list.itemAtIndex(0)
        const sourceText = labelWith(reference)
        const labText = labelWith(row)
        const remove = findChild(row, "clipboardDelete-" + entryId)
        verify(sourceText && labText && remove)
        compare(row.height, 44)
        compare(reference.height, row.height)
        compare(labText.fontInfo.family, sourceText.fontInfo.family)
        compare(labText.font.pixelSize, sourceText.font.pixelSize)
        compare(labText.elide, sourceText.elide)

        for (const selected of [true, false]) {
            preview.selectedIndex = selected ? 0 : -1
            compare(labText.font.bold, selected)
            compare(labText.font.weight, sourceText.font.weight)
            compare(labText.color, selected ? Theme.accent : Theme.fg)
            tryCompare(sourceText, "color", labText.color)
            tryCompare(sourceText, "scale", labText.scale)
            grabImage(test)
            compare(labText.truncated, data.width === 260)
            compare(labText.truncated, sourceText.truncated)
            const right = labText.mapToItem(row, labText.paintedWidth, 0).x
            verify(right <= remove.mapToItem(row, 0, 0).x, "label and delete control remain separated")
        }

        sourceCopy.clear()
        labCopy.clear()
        mouseClick(reference, 40, reference.height / 2)
        mouseClick(row, 40, row.height / 2)
        compare(sourceCopy.count, 1)
        compare(labCopy.count, 1)
        compare(sourceCopy.signalArguments[0][0], entryId)
        compare(labCopy.signalArguments[0][0].itemId, entryId)
        compare(labCopy.signalArguments[0][0].type, "text")
        compare(synthetic.history.length, 1)
    }

    function test_removal_motion() {
        allocation = 260
        synthetic.history = [synthetic.entry, { itemId: "survivor", text: "Keep this entry", isImage: false }]
        const list = findChild(preview, "clipboardList")
        tryVerify(() => list.itemAtIndex(0) !== null)
        const row = list.itemAtIndex(0)
        const sourceContent = reference.children[0]
        const labContent = row.children[0]
        compare(row.height, 44)
        compare(reference.height, row.height)
        compare(labContent.x, 0)
        compare(sourceContent.x, 0)
        preview.animationsEnabled = true
        sourceDelete.clear()
        sourceCopy.clear()
        labCopy.clear()

        reference.startDeleteAnimation()
        preview.requestDelete(entryId)
        let interior = 0
        let previousX = 0
        for (let sample = 0; sample < 7; ++sample) {
            wait(16)
            verify(row !== null)
            compare(synthetic.history.length, 2)
            fuzzyCompare(row.height, reference.height, 2)
            fuzzyCompare(row.opacity, reference.opacity, 0.1)
            fuzzyCompare(labContent.scale, sourceContent.scale, 0.013)
            fuzzyCompare(sourceContent.x, 0, 0.5)
            verify(labContent.x >= previousX && labContent.x <= 36)
            previousX = labContent.x
            if (row.height > 1 && row.height < 43)
                ++interior
        }
        verify(interior >= 2)
        verify(previousX > 12, "the lab row slides during removal")
        tryCompare(sourceDelete, "count", 1)
        compare(sourceDelete.signalArguments[0][0], fullLine)
        compare(reference.height, 0)
        compare(reference.opacity, 0)
        tryVerify(() => synthetic.history.length === 1)
        compare(synthetic.history[0].itemId, "survivor")
        compare(preview.deletingId, "")
        compare(sourceCopy.count, 0)
        compare(labCopy.count, 0)
    }
}
