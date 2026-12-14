pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Window

ScrollView {
    id: scroll

    required property Component body
    property bool revealFocus: true
    property bool revealLargeItemFromTop: false
    readonly property real bodyHeight: bodyLoader.implicitHeight

    clip: true
    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

    function resetScroll() {
        viewport.contentY = 0
    }

    function scrollBy(offset: real) {
        viewport.contentY = Math.max(0, Math.min(viewport.contentHeight - viewport.height, viewport.contentY + offset))
    }

    function revealFocusedItem() {
        const focused = viewport.popupWindow?.activeFocusItem
        if (!revealFocus || !focused || !bodyLoader.item || (revealLargeItemFromTop && viewport.height <= 0))
            return

        // The header and other popups are outside the scrolling body.
        let ancestor = focused
        while (ancestor && ancestor !== bodyLoader.item)
            ancestor = ancestor.parent
        if (!ancestor)
            return

        const top = focused.mapToItem(viewport.contentItem, 0, 0).y
        const bottom = top + focused.height
        if (top < viewport.contentY || (revealLargeItemFromTop && focused.height > viewport.height))
            viewport.contentY = Math.max(0, top)
        else if (bottom > viewport.contentY + viewport.height)
            viewport.contentY = Math.max(0, Math.min(viewport.contentHeight - viewport.height, bottom - viewport.height))
    }

    Connections {
        target: viewport.popupWindow
        function onActiveFocusItemChanged() {
            scroll.revealFocusedItem()
            // Recheck after newly focused delegates have had time to lay out.
            Qt.callLater(scroll.revealFocusedItem)
        }
    }

    contentItem: Flickable {
        id: viewport
        readonly property var popupWindow: Window.window

        contentWidth: width
        contentHeight: bodyLoader.height
        boundsBehavior: Flickable.StopAtBounds
        onContentHeightChanged: Qt.callLater(scroll.revealFocusedItem)
        onHeightChanged: Qt.callLater(scroll.revealFocusedItem)

        Loader {
            id: bodyLoader

            width: viewport.width
            sourceComponent: scroll.body
        }
    }
}
