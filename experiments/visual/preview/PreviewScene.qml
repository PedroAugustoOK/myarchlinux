import QtQuick
import "../adapted" as Visual
import "dashboard" as Dashboard

Rectangle {
    id: scene
    color: "#292630"
    property alias leftPill: left
    property alias centerPill: center
    property alias rightPill: right
    property alias controller: host
    property alias clock: center.clock
    property alias clockSeconds: center.clock.clockSeconds
    property alias clock24h: center.clock.clock24h
    property alias clockShowDate: center.clock.clockShowDate
    signal calendarRequested()
    property bool animationsEnabled: true
    property bool singlePill: false
    property string rightMode: "auto"
    property bool resetting: false
    property string pendingPanel: ""
    property bool showWorkspaces: false
    property int activeWorkspace: 1
    property int mediaMode: 0 // keyboard fixture: 0 none, 1 paused, 2 playing
    property bool mediaAvailable: mediaMode !== 0 // synthetic metadata available
    property bool mediaPlaying: mediaMode === 2
    property bool trayVisible: false
    property string pendingTarget: ""
    onAnimationsEnabledChanged: {
        if (!animationsEnabled && host.isRemoving) Qt.callLater(function() {
            if (!scene.animationsEnabled && host.isRemoving) {
                targetPill(host.activeIslandTarget).openProgress=0
                host.checkFinishClosing()
            }
        })
    }
    onSinglePillChanged: {
        resetting=true; pendingTarget=""; pendingPanel=""
        host.isOpen=false; host.isRemoving=false
        left.openProgress=0; center.openProgress=0; right.openProgress=0
        host.currentPanel=""; resetting=false
    }
    function targetPill(target) { return target === "left" ? left : target === "right" ? right : center }
    function targetForPanel(panel) {
        if (singlePill) return "center"
        if (panel === "dashboard") return "left"
        if (panel === "music") return host.showMediaOnRight ? "right" : "center"
        if (panel === "controlCenter") return host.showMediaOnRight ? "center" : "right"
        return "center"
    }
    function startTarget(target, panel) {
        host.activeIslandTarget=target; host.currentPanel=panel || (target === "left" ? "dashboard" : target === "center" ? "calendar" : (host.showMediaOnRight ? "music" : "controlCenter"))
        host.isRemoving=false; host.isOpen=true; targetPill(target).openProgress=1
    }
    function openPanel() { requestNamedPanel("dashboard") }
    function closePanel() {
        host.isOpen=false; host.isRemoving=true
        targetPill(host.activeIslandTarget).openProgress=0
        if (!animationsEnabled) host.checkFinishClosing()
    }
    function requestNamedPanel(panel) {
        let target=targetForPanel(panel)
        if (host.isRemoving) {
            if (host.activeIslandTarget===target && host.currentPanel===panel) { pendingTarget=""; pendingPanel=""; startTarget(target,panel) }
            else { pendingTarget=target; pendingPanel=panel }
        } else if (host.isOpen) {
            if (host.activeIslandTarget===target && host.currentPanel===panel) { pendingTarget=""; pendingPanel=""; closePanel() }
            else { pendingTarget=target; pendingPanel=panel; closePanel() }
        } else startTarget(target,panel)
    }
    function requestPanel(target) { requestNamedPanel(target === "left" ? "dashboard" : target === "center" ? "calendar" : (host.showMediaOnRight ? "music" : "controlCenter")) }
    function togglePanel() { requestNamedPanel("dashboard") }
    function toggleRight() { requestNamedPanel(host.showMediaOnRight ? "music" : "controlCenter") }
    function toggleCenter() { requestNamedPanel("calendar") }
    // Deterministic sampling only; not a temporal animation measurement.
    function sample(progress) {
        animationsEnabled=false; host.isOpen=progress>0; host.isRemoving=false
        host.activeIslandTarget="left"; right.openProgress=0; center.openProgress=0; left.openProgress=progress
    }
    QtObject {
        id: host
        property string activeIslandTarget: "left"
        readonly property bool showMediaOnRight: scene.rightMode === "music" || (scene.rightMode === "auto" && scene.mediaAvailable)
        property string currentPanel: ""
        readonly property string effectivePanel: currentPanel
        property bool isOpen: false
        property bool isRemoving: false
        readonly property real idleGlyph: 20
        readonly property real idleSpacing: 5
        readonly property real idleHeight: 36
        readonly property real idleRadius: 18
        readonly property real edgeMargin: 16
        readonly property real pillGap: 10
        function checkFinishClosing() {
            if (!isRemoving || isOpen || scene.targetPill(activeIslandTarget).openProgress > 0.001) return
            isRemoving=false
            if (scene.pendingTarget !== "") { let next=scene.pendingTarget, panel=scene.pendingPanel; scene.pendingTarget=""; scene.pendingPanel=""; scene.startTarget(next,panel) }
        }
    }
    Component {
        id: dashboard
        Dashboard.DashboardContent { animationsEnabled: scene.animationsEnabled }
    }
    Component {
        id: rightPlaceholder
        Item { implicitWidth: 160; implicitHeight: 90; property var widget
            Text { anchors.centerIn: parent; text: "Right panel"; color: "#d1d1d1"; font.pixelSize: 13 }
        }
    }
    Component {
        id: calendarPanel
        Item {
            implicitWidth: 160; implicitHeight: 90; property var widget
            Column {
                anchors.centerIn: parent; spacing: 8
                Text { text: "NOVEMBER 2026"; color: "#d1d1d1"; font.pixelSize: 12; font.bold: true }
                Text { text: "M    T    W    T    F    S    S"; color: "#a77ef5"; font.pixelSize: 10 }
                Text { text: "16   17   18   19   20   21   22"; color: "#d1d1d1"; font.pixelSize: 10 }
            }
        }
    }
    QtObject {
        id: metrics
        function getTargetPadding(name) { return 16 }
        function getTargetWidth(name, item, ignored) { return name === "dashboard" ? (item && item.implicitWidth > 0 ? item.implicitWidth + 32 : 24) : 192 }
        function getTargetHeight(name, item) { return name === "dashboard" ? (item && item.implicitHeight > 0 ? item.implicitHeight + 32 : 36) : 122 }
        function getTargetRadius(name) { return 32 }
        function getContentWidth(name, item) { return name === "dashboard" ? (item ? item.implicitWidth : 0) : 160 }
        function getContentHeight(name, item) { return name === "dashboard" ? (item ? item.implicitHeight : 0) : 90 }
        function getComponent(name) { return name === "dashboard" ? dashboard : name === "calendar" ? calendarPanel : rightPlaceholder }
    }
    Item {
        id: barArea
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        anchors.topMargin: 8; height: parent.height - 8
        Visual.IslandCenterPartial {
            id: center
            singlePill: scene.singlePill; mediaPlaying: scene.mediaPlaying
            onDashboardRequested: scene.requestNamedPanel("dashboard")
            onMusicRequested: scene.requestNamedPanel("music")
            islandBar: host; islandComponents: metrics; islandContainer: barArea
            color: "#030107"; enableShadow: false; animationsEnabled: scene.animationsEnabled && !scene.resetting
            onCalendarRequested: { scene.calendarRequested(); scene.toggleCenter() }
        }
        Visual.IslandRightPill {
            id: right
            visible: !scene.singlePill
            islandBar: host; islandComponents: metrics; islandContainer: barArea; centerPill: center
            color: "#030107"; enableShadow: false
            animationsEnabled: scene.animationsEnabled && !scene.resetting
            mediaAvailable: scene.mediaAvailable; mediaPlaying: scene.mediaPlaying
            trayEnabled: scene.trayVisible; syntheticTrayAvailable: scene.trayVisible
            onPanelRequested: scene.toggleRight()
        }
        Visual.IslandLeftPill {
            id: left
            visible: !scene.singlePill
            islandBar: host; islandComponents: metrics; centerPill: center
            color: "#030107"; enableShadow: false
            animationsEnabled: scene.animationsEnabled && !scene.resetting && !scene.singlePill
            showWorkspaceIndicators: scene.showWorkspaces
            activeWorkspace: scene.activeWorkspace
            onWorkspaceRequested: workspace => scene.activeWorkspace=workspace
            onDashboardRequested: scene.togglePanel()
        }
    }
}
