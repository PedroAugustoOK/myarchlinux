import QtQuick
import QtTest
import qs.Core.Services as Services
import VisualOriginal as Original
import "../../experiments/visual/preview" as Preview

TestCase {
    id: test
    name: "IslandHostDifferential"
    width: 1280
    height: 840
    visible: true
    when: windowShown

    Original.IslandBar {
        id: reference
        notificationService: null
        enabled: false
    }

    Component {
        id: previewScene
        Preview.PreviewScene {
            width: 1280
            height: 720
            y: 100
            enabled: false
        }
    }

    QtObject {
        id: media
        readonly property string trackTitle: "Synthetic media"
        readonly property string trackArtist: ""
    }

    function init() {
        Services.SettingsService.barStyle = "island"
    }

    function cleanup() {
        Services.HyprlandService.enableAnimations = false
        reference.closeImmediately()
        Services.AppState.activeWidget = ""
        Services.SettingsService.barStyle = "convex"
        Services.SettingsService.islandRightMode = "control"
        Services.SettingsService.islandSinglePill = false
        Services.MprisService.activePlayer = null
    }

    function openPanel(preview, panel) {
        Services.AppState.activeWidget = panel
        preview.requestNamedPanel(panel)
    }

    function test_routing_data() {
        return [
            { tag: "dashboard", single: false, mode: "control", hasMedia: false, panel: "dashboard", target: "left" },
            { tag: "calendar", single: false, mode: "control", hasMedia: false, panel: "calendar", target: "center" },
            { tag: "control-on-right", single: false, mode: "control", hasMedia: false, panel: "controlCenter", target: "right" },
            { tag: "music-on-right", single: false, mode: "music", hasMedia: false, panel: "music", target: "right" },
            { tag: "control-with-media", single: false, mode: "auto", hasMedia: true, panel: "controlCenter", target: "center" },
            { tag: "music-without-media", single: false, mode: "auto", hasMedia: false, panel: "music", target: "center" },
            { tag: "single", single: true, mode: "control", hasMedia: false, panel: "dashboard", target: "center" },
        ]
    }

    function test_routing(data) {
        const preview = createTemporaryObject(previewScene, test, {
            animationsEnabled: false,
            singlePill: data.single,
            rightMode: data.mode,
            mediaMode: data.hasMedia ? 1 : 0,
        })
        Services.SettingsService.islandSinglePill = data.single
        Services.SettingsService.islandRightMode = data.mode
        Services.MprisService.activePlayer = data.hasMedia ? media : null
        openPanel(preview, data.panel)

        compare(reference.activeIslandTarget, data.target)
        compare(preview.controller.activeIslandTarget, data.target)
        compare(reference.effectivePanel, data.panel)
        compare(preview.controller.currentPanel, data.panel)
        verify(reference.isOpen && preview.controller.isOpen)
        verify(reference.isOverlayActive)
        const pill = preview.targetPill(data.target)
        tryVerify(() => reference.activeItem !== null && pill.activeItem !== null)
        compare(pill.openProgress, 1)

        reference.close()
        preview.closePanel()
        verify(!reference.isOpen && !preview.controller.isOpen)
        verify(!reference.isRemoving && !preview.controller.isRemoving)
        verify(!reference.isOverlayActive)
        compare(Services.AppState.activeWidget, "")
        compare(pill.openProgress, 0)
        tryVerify(() => reference.activeItem === null && pill.activeItem === null)
    }

    function test_rapid_handoff() {
        const preview = createTemporaryObject(previewScene, test, { rightMode: "control" })
        Services.HyprlandService.enableAnimations = true

        openPanel(preview, "dashboard")
        tryVerify(() => reference.blockWidth === 320)
        tryCompare(preview.leftPill, "openProgress", 1)

        openPanel(preview, "controlCenter")
        compare(reference.activeIslandTarget, "right")
        verify(reference.isOpen && !reference.isRemoving)
        compare(preview.controller.activeIslandTarget, "left")
        verify(!preview.controller.isOpen && preview.controller.isRemoving)
        compare(preview.pendingPanel, "controlCenter")
        compare(preview.rightPill.openProgress, 0)
        tryVerify(() => preview.leftPill.openProgress > 0 && preview.leftPill.openProgress < 0.99, 200)

        openPanel(preview, "calendar")
        compare(reference.activeIslandTarget, "center")
        compare(preview.controller.activeIslandTarget, "left")
        compare(preview.pendingPanel, "calendar")
        compare(preview.rightPill.openProgress, 0)

        tryVerify(() => reference.blockWidth === 320)
        tryCompare(preview.centerPill, "openProgress", 1)
        compare(preview.controller.activeIslandTarget, "center")
        compare(preview.controller.currentPanel, reference.effectivePanel)
        compare(preview.pendingPanel, "")
        compare(preview.rightPill.openProgress, 0)
        compare(preview.leftPill.openProgress, 0)

        reference.close()
        preview.closePanel()
        tryVerify(() => !reference.isOverlayActive && !preview.controller.isRemoving)
        compare(preview.centerPill.openProgress, 0)
        compare(Services.AppState.activeWidget, "")
    }
}
