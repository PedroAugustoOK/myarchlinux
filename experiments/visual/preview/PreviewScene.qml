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
    function openPanel() { host.isRemoving=false; host.isOpen=true; left.openProgress=1 }
    function closePanel() {
        host.isOpen=false; host.isRemoving=true; left.openProgress=0
        if (!animationsEnabled) host.checkFinishClosing()
    }
    function togglePanel() { if (host.isOpen) closePanel(); else openPanel() }
    // Deterministic sampling only; not a temporal animation measurement.
    function sample(progress) {
        animationsEnabled=false; host.isOpen=progress>0; host.isRemoving=false
        left.openProgress=progress
    }
    QtObject {
        id: host
        property string activeIslandTarget: "left"
        property bool isOpen: false
        property bool isRemoving: false
        readonly property real idleGlyph: 20
        readonly property real idleSpacing: 5
        readonly property real idleHeight: 36
        readonly property real idleRadius: 18
        readonly property real edgeMargin: 16
        readonly property real pillGap: 10
        function checkFinishClosing() { if (!isOpen) isRemoving=false }
    }
    Component {
        id: dashboard
        Item {
            implicitWidth: 160; implicitHeight: 90
            property var widget
            Text { anchors.centerIn: parent; text: "Preview panel"; color: "#d1d1d1"; font.pixelSize: 13 }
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
        Visual.IslandBackground {
            id: right
            x: Math.min(barArea.width - width - host.edgeMargin, Math.round(center.x + center.width + host.pillGap))
            width: 36; height: 36; radius: 18; color: "#030107"; enableShadow: false
            Text { anchors.centerIn: parent; text: "•"; color: "#f57eb6"; font.pixelSize: 18 }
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
