import QtQuick
import QtTest
import qs.Core.Services
import qs.Core.Windows

TestCase {
    id: tc
    name: "OriginalWidgetLoaderWithStubs"
    property int closedCalls: 0
    Component {
        id: fakeWidget
        Item {
            property bool isOpen: false
            signal fullyClosed()
            function finish() { fullyClosed() }
        }
    }
    Component {
        id: subject
        WidgetLoader {
            widgetId: "minflair_settings"
            exclusive: false
            sourceComponent: fakeWidget
        }
    }
    function init() { AppState.closeAllWidgets(); AppState.islandClosing = false; SettingsService.barStyle = "convex" }
    function test_open_close_completion() {
        let loader = createTemporaryObject(subject, tc)
        verify(loader !== null)
        AppState.openWidget("minflair_settings")
        tryVerify(() => loader.item !== null)
        verify(loader.item.isOpen)
        AppState.toggleWidget("minflair_settings")
        verify(!loader.item.isOpen)
        verify(loader.item !== null)
        loader.item.finish()
        tryVerify(() => loader.item === null)
    }
    function test_defer_and_cancel() {
        let loader = createTemporaryObject(subject, tc)
        AppState.islandClosing = true
        AppState.openWidget("minflair_settings")
        verify(loader._pendingOpen)
        verify(loader.item === null)
        AppState.toggleWidget("minflair_settings")
        verify(!loader._pendingOpen)
        AppState.islandClosing = false
        verify(loader.item === null)
    }
    function test_late_completion_after_reopen() {
        let loader = createTemporaryObject(subject, tc)
        AppState.openWidget("minflair_settings")
        tryVerify(() => loader.item !== null)
        AppState.toggleWidget("minflair_settings")
        verify(!loader.item.isOpen)
        AppState.openWidget("minflair_settings")
        verify(loader.item.isOpen)
        loader.item.finish()
        tryVerify(() => loader.item === null)
        verify(!loader._isInternalActive)
    }
}
