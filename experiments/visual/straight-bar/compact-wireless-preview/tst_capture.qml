import QtQuick
import QtTest

TestCase {
    id: testCase
    name: "CompactWirelessProposal"
    function test_capture() {
        const component = Qt.createComponent(Qt.resolvedUrl("main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, testCase)
        verify(preview)
        compare(preview.width, 760)
        compare(preview.height, 420)
        wait(500)
        let saved = false
        verify(preview.contentItem.grabToImage(function(result) {
            saved = result.saveToFile("docs/visual/straight-bar/wireless/compact-proposal.png")
        }))
        tryVerify(() => saved, 3000)
    }
}
