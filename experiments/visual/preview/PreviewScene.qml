import QtQuick
import "../adapted" as Visual

Rectangle {
    id: scene
    color: "#292630"
    property alias leftPill: left
    property alias centerPill: center
    property alias rightPill: right
    property alias controller: host
    property alias clock: clock
    property alias clockSeconds: clock.clockSeconds
    property alias clock24h: clock.clock24h
    property alias clockShowDate: clock.clockShowDate
    signal calendarRequested()
    property bool animationsEnabled: true
    property bool showWorkspaces: false
    property int mediaMode: 0 // 0 control, 1 paused, 2 playing
    property bool trayVisible: false
    property string pendingTarget: ""
    onAnimationsEnabledChanged: {
        if (!animationsEnabled && host.isRemoving) Qt.callLater(function() {
            if (!scene.animationsEnabled && host.isRemoving) {
                if (host.activeIslandTarget === "left") left.openProgress=0; else right.openProgress=0
                host.checkFinishClosing()
            }
        })
    }
    function startTarget(target) {
        host.activeIslandTarget=target; host.isRemoving=false; host.isOpen=true
        if (target === "left") left.openProgress=1; else right.openProgress=1
    }
    function openPanel() { requestPanel("left") }
    function closePanel() {
        host.isOpen=false; host.isRemoving=true
        if (host.activeIslandTarget === "left") left.openProgress=0; else right.openProgress=0
        if (!animationsEnabled) host.checkFinishClosing()
    }
    function requestPanel(target) {
        if (host.isRemoving) {
            if (host.activeIslandTarget===target) { pendingTarget=""; startTarget(target) }
            else pendingTarget=target
        } else if (host.isOpen) {
            if (host.activeIslandTarget===target) { pendingTarget=""; closePanel() }
            else { pendingTarget=target; closePanel() }
        } else startTarget(target)
    }
    function togglePanel() { requestPanel("left") }
    function toggleRight() { requestPanel("right") }
    // Deterministic sampling only; not a temporal animation measurement.
    function sample(progress) {
        animationsEnabled=false; host.isOpen=progress>0; host.isRemoving=false
        host.activeIslandTarget="left"; right.openProgress=0; left.openProgress=progress
    }
    QtObject {
        id: host
        property string activeIslandTarget: "left"
        readonly property bool showMediaOnRight: scene.mediaMode !== 0
        readonly property string effectivePanel: scene.mediaMode === 0 ? "controlCenter" : "music"
        property bool isOpen: false
        property bool isRemoving: false
        readonly property real idleGlyph: 20
        readonly property real idleSpacing: 5
        readonly property real idleHeight: 36
        readonly property real idleRadius: 18
        readonly property real edgeMargin: 16
        readonly property real pillGap: 10
        function checkFinishClosing() {
            if (!isRemoving || isOpen) return
            isRemoving=false
            if (scene.pendingTarget !== "") { let next=scene.pendingTarget; scene.pendingTarget=""; scene.startTarget(next) }
        }
    }
    Component {
        id: dashboard
        Item {
            implicitWidth: 160; implicitHeight: 90
            property var widget
            Text { anchors.centerIn: parent; text: host.activeIslandTarget === "right" ? "Right panel" : "Preview panel"; color: "#d1d1d1"; font.pixelSize: 13 }
        }
    }
    QtObject {
        id: metrics
        function getTargetWidth(name, item, ignored) { return 192 }
        function getTargetHeight(name, item) { return 122 }
        function getTargetRadius(name) { return 32 }
        function getContentWidth(name, item) { return 160 }
        function getContentHeight(name, item) { return 90 }
        function getComponent(name) { return dashboard }
    }
    Item {
        id: barArea
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        anchors.topMargin: 8; height: parent.height - 8
        Visual.IslandBackground {
            id: center
            x: Math.round((barArea.width - width) / 2); y: 0
            width: clock.implicitWidth + 20; height: 36; radius: 18
            color: "#030107"; enableShadow: false
            HoverHandler { id: centerHover; enabled: !host.isOpen && !host.isRemoving }
            transform: Translate {
                y: centerHover.hovered && !host.isOpen && !host.isRemoving ? 4 : 0
                Behavior on y { enabled: scene.animationsEnabled; NumberAnimation { duration: 250; easing.type: Easing.OutQuint } }
            }
            Visual.IslandClock {
                id: clock; anchors.centerIn: parent
                clickable: !host.isOpen && !host.isRemoving
                onCalendarRequested: scene.calendarRequested()
            }
        }
        Visual.IslandRightPill {
            id: right
            islandBar: host; islandComponents: metrics; islandContainer: barArea; centerPill: center
            color: "#030107"; enableShadow: false
            animationsEnabled: scene.animationsEnabled
            mediaAvailable: scene.mediaMode !== 0; mediaPlaying: scene.mediaMode === 2
            trayEnabled: scene.trayVisible; syntheticTrayAvailable: scene.trayVisible
            onPanelRequested: scene.toggleRight()
        }
        Visual.IslandLeftPill {
            id: left
            islandBar: host; islandComponents: metrics; centerPill: center
            color: "#030107"; enableShadow: false
            animationsEnabled: scene.animationsEnabled
            showWorkspaceIndicators: scene.showWorkspaces
            onDashboardRequested: scene.togglePanel()
        }
    }
}
