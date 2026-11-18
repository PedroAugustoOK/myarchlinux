// Partial experimental composition derived from Minflair IslandCenterPill.qml.
// Source: t4lentles5/minflair d2d47d005932455ba5dadf82d7b7fec48c0d0ad6.
// License and provenance: ../LICENSE and ../README.md. Not the complete component.
import QtQuick
import qs.Core.Components
import qs.Modules.Bar.Components

IslandBackground {
    id: root
    required property QtObject islandBar
    required property QtObject islandComponents
    required property Item islandContainer
    property bool animationsEnabled: true
    property bool singlePill: false
    property bool mediaPlaying: false
    property real openProgress: 0
    readonly property alias transientState: transientState
    readonly property bool hasActiveNotifications: transientState.notificationActive
    readonly property bool hasActiveOsd: transientState.osdActive && !hasActiveNotifications && openProgress===0
    property real notifProgress: hasActiveNotifications && !transientState.removing ? 1 : 0
    property real osdProgress: hasActiveOsd ? 1 : 0
    property real osdW: transientState.osdWidth
    readonly property real baseW: notifProgress>0 ? smoothIdleW+(transientState.notificationWidth-smoothIdleW)*notifProgress : smoothIdleW+(osdW-smoothIdleW)*osdProgress
    readonly property real baseH: islandBar.idleHeight+(transientState.notificationHeight-islandBar.idleHeight)*notifProgress
    readonly property real baseR: islandBar.idleRadius+(20-islandBar.idleRadius)*notifProgress
    readonly property bool isTarget: islandBar.activeIslandTarget === "center" && (islandBar.isOpen || islandBar.isRemoving)
    readonly property bool isHovered: centerHover.hovered && !islandBar.isOpen && openProgress === 0 && !hasActiveNotifications && !hasActiveOsd
    readonly property bool isTranslated: isHovered || isTarget || openProgress > 0 || (hasActiveNotifications && notifProgress>0) || (hasActiveOsd && osdProgress>0)
    readonly property real idleW: (singlePill ? idleRow.implicitWidth : clock.implicitWidth) + 20
    property real smoothIdleW: idleW
    readonly property real panelW: isTarget ? islandComponents.getTargetWidth(islandBar.effectivePanel, panelLoader.item, 0) : smoothIdleW
    readonly property real panelH: isTarget ? islandComponents.getTargetHeight(islandBar.effectivePanel, panelLoader.item) : islandBar.idleHeight
    readonly property real panelR: isTarget ? islandComponents.getTargetRadius(islandBar.effectivePanel) : islandBar.idleRadius
    property real smoothPanelW: panelW
    property real smoothPanelH: panelH
    property real smoothPanelR: panelR
    readonly property alias activeItem: panelLoader.item
    readonly property alias clock: clock
    readonly property alias idleOpacity: idleContent.opacity
    readonly property alias panelOpacity: panelContent.opacity
    readonly property alias panelScale: panelContent.scale
    signal calendarRequested()
    signal dashboardRequested()
    signal musicRequested()

    z: isTarget ? 10 : 1
    x: Math.round((islandContainer.width - width) / 2)
    y: 0
    width: isTarget && islandComponents.compactResizable(islandBar.effectivePanel)
           ? Math.min(Math.max(0, islandContainer.width - 32), baseW + (smoothPanelW - baseW) * openProgress)
           : baseW + (smoothPanelW - baseW) * openProgress
    height: baseH + (smoothPanelH - baseH) * openProgress
    radius: baseR + (smoothPanelR - baseR) * openProgress
    HoverHandler { id: centerHover; enabled: !islandBar.isOpen && root.openProgress === 0; margin: root.isHovered ? 8 : 0 }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; enabled: root.openProgress > 0.05 }
    Item {
        id: idleContent
        anchors.centerIn: parent
        width: idleRow.implicitWidth; height: idleRow.implicitHeight
        opacity: Math.min(1, Math.max(0, 1 - Math.max(root.openProgress,Math.max(root.notifProgress,root.osdProgress)) / 0.15))
        visible: opacity > 0.001
        Row {
            id: idleRow; anchors.centerIn: parent; spacing: root.singlePill ? 8 : 5
            Item {
                objectName: "singleStar"; visible: root.singlePill; width: 20; height: 20
                AnimatedMinflair { anchors.centerIn: parent; iconSize: 20; animationsEnabled: root.animationsEnabled && root.singlePill }
                MouseArea { anchors.fill: parent; enabled: !islandBar.isOpen; onClicked: root.dashboardRequested() }
            }
            IslandClock { id: clock; anchors.verticalCenter: parent.verticalCenter; clickable: !islandBar.isOpen && !islandBar.isRemoving && !root.hasActiveNotifications && !root.hasActiveOsd; onCalendarRequested: root.calendarRequested() }
            Item {
                objectName: "singleVisualizer"; visible: root.singlePill && root.mediaPlaying; width: 14; height: 16
                anchors.verticalCenter: parent.verticalCenter
                SyntheticBars { anchors.centerIn: parent; maxBarHeight: 16; animationsEnabled: root.animationsEnabled }
                MouseArea { anchors.fill: parent; enabled: !islandBar.isOpen; onClicked: root.musicRequested() }
            }
        }
    }

    TransientOverlay { id: transientState; anchors.fill: parent; center: root; animationsEnabled: root.animationsEnabled }
    Item {
        id: panelContent
        anchors.fill: parent; anchors.margins: islandComponents.getTargetPadding(islandBar.effectivePanel)
        opacity: islandBar.isRemoving ? Math.min(1, Math.max(0, (root.openProgress - 0.4) / 0.6)) : Math.min(1, Math.max(0, (root.openProgress - 0.2) / 0.8))
        scale: islandBar.isRemoving ? (0.94 + 0.06 * Math.min(1, Math.max(0, (root.openProgress - 0.3) / 0.7))) : (0.94 + 0.06 * Math.min(1, Math.max(0, (root.openProgress - 0.15) / 0.85)))
        visible: opacity > 0.001; clip: true
        Loader {
            id: panelLoader
            property real targetW: islandComponents.getContentWidth(islandBar.effectivePanel, item)
            property real targetH: islandComponents.getContentHeight(islandBar.effectivePanel, item)
            width: targetW > 0 ? targetW : parent.width
            height: targetH > 0 ? targetH : parent.height
            anchors.top: parent.top; anchors.horizontalCenter: parent.horizontalCenter
            active: root.isTarget; sourceComponent: islandComponents.getComponent(islandBar.effectivePanel)
            opacity: status === Loader.Ready ? 1 : 0
            onStatusChanged: if (status === Loader.Ready && item) {
                if (item.widget !== undefined) item.widget = islandBar
                if (islandBar.isOpen && islandBar.needsInputFocus !== undefined && islandBar.needsInputFocus(islandBar.effectivePanel) && item.initialFocusItem) {
                    Qt.callLater(function() { if (panelLoader.item && islandBar.isOpen && islandBar.needsInputFocus !== undefined && islandBar.needsInputFocus(islandBar.effectivePanel)) panelLoader.item.initialFocusItem.forceActiveFocus() })
                }
            }
            Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
    }
    transform: Translate { y: root.isTranslated ? 4 : 0; Behavior on y { enabled: root.animationsEnabled; NumberAnimation { duration: 250; easing.type: Easing.OutQuint } } }
    onAnimationsEnabledChanged: if (!animationsEnabled) Qt.callLater(function() {
        if (!root.animationsEnabled) {
            root.notifProgress=Qt.binding(function(){return root.hasActiveNotifications && !transientState.removing ? 1 : 0})
            root.osdProgress=Qt.binding(function(){return root.hasActiveOsd ? 1 : 0})
            root.osdW=Qt.binding(function(){return transientState.osdWidth})
        }
    })
    Behavior on notifProgress { enabled: root.animationsEnabled; NumberAnimation { duration: transientState.removing ? 150 : 250; easing.type: Easing.OutCubic } }
    Behavior on osdProgress { enabled: root.animationsEnabled; NumberAnimation { duration: root.hasActiveOsd ? 150 : 250; easing.type: Easing.OutCubic } }
    Behavior on osdW { enabled: root.animationsEnabled; NumberAnimation { duration: 150; easing.type: Easing.OutQuint } }
    Behavior on smoothIdleW { enabled: root.animationsEnabled; NumberAnimation { duration: 250; easing.type: Easing.OutQuint } }
    Behavior on smoothPanelW { enabled: root.animationsEnabled && root.openProgress >= 0.85; NumberAnimation { duration: 350; easing.type: Easing.OutQuint } }
    Behavior on smoothPanelH { enabled: root.animationsEnabled && root.openProgress >= 0.85; NumberAnimation { duration: 350; easing.type: Easing.OutQuint } }
    Behavior on smoothPanelR { enabled: root.animationsEnabled && root.openProgress >= 0.85; NumberAnimation { duration: 350; easing.type: Easing.OutQuint } }
    Behavior on openProgress {
        enabled: root.animationsEnabled
        NumberAnimation {
            duration: islandBar.isRemoving ? 250 : 500
            easing.type: islandBar.isRemoving ? Easing.OutCubic : Easing.OutQuint
            onRunningChanged: if (!running && islandBar.isRemoving) islandBar.checkFinishClosing()
        }
    }
}
