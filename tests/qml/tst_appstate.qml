import QtQuick
import QtTest
import qs.Core.Services

TestCase {
    name: "OriginalAppState"
    function init() { AppState.closeAllWidgets(); SettingsService.barStyle = "convex" }
    function test_convexSlotsAndFocus() {
        AppState.openWidget("dashboard")
        AppState.openWidget("music")
        verify(AppState.isWidgetOpen("dashboard"))
        verify(AppState.isWidgetOpen("music"))
        AppState.openWidget("calendar")
        verify(!AppState.isWidgetOpen("music"))
        verify(AppState.isWidgetOpen("dashboard"))
        AppState.openWidget("launcher")
        verify(AppState.isWidgetOpen("dashboard"))
        verify(AppState.isWidgetOpen("calendar"))
        verify(AppState.isWidgetOpen("launcher"))
        AppState.openWidget("clipboard")
        verify(!AppState.isWidgetOpen("launcher"))
        verify(AppState.isWidgetOpen("clipboard"))
    }
    function test_islandSlotsAndToggle() {
        SettingsService.barStyle = "island"
        AppState.openWidget("dashboard")
        AppState.openWidget("music")
        verify(!AppState.isWidgetOpen("dashboard"))
        verify(AppState.isWidgetOpen("music"))
        AppState.toggleWidget("music")
        verify(!AppState.isWidgetOpen("music"))
    }
    function test_styleChangeDoesNotItselfReconcileSlots() {
        AppState.openWidget("dashboard")
        AppState.openWidget("music")
        SettingsService.barStyle = "island"
        verify(AppState.isWidgetOpen("dashboard"))
        verify(AppState.isWidgetOpen("music"))
        AppState.openWidget("calendar")
        verify(!AppState.isWidgetOpen("dashboard"))
        verify(!AppState.isWidgetOpen("music"))
        verify(AppState.isWidgetOpen("calendar"))
    }
    function test_rapidToggleSequence() {
        AppState.toggleWidget("dashboard")
        AppState.toggleWidget("dashboard")
        AppState.toggleWidget("dashboard")
        verify(AppState.isWidgetOpen("dashboard"))
        AppState.closeAllWidgets()
        verify(!AppState.isWidgetOpen("dashboard"))
    }
    function test_standaloneAndAliases() {
        AppState.openWidget("minflair_settings")
        verify(!AppState.isWidgetOpen("minflair_settings"))
        AppState.barIslandWidth = 246
        compare(AppState.islandWidth, 246)
    }
}
