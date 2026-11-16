// Partial experimental composition derived from Minflair IslandCenterPill.qml.
// Source: t4lentles5/minflair d2d47d005932455ba5dadf82d7b7fec48c0d0ad6.
// License and provenance: ../LICENSE and ../README.md. Not the complete component.
import QtQuick

IslandBackground {
    id: root
    required property QtObject islandBar
    required property QtObject islandComponents
    required property Item islandContainer
    property bool animationsEnabled: true
    property real openProgress: 0
    readonly property bool isTarget: islandBar.activeIslandTarget === "center" && (islandBar.isOpen || islandBar.isRemoving)
    readonly property bool isHovered: centerHover.hovered && !islandBar.isOpen && openProgress === 0
    readonly property bool isTranslated: isHovered || isTarget || openProgress > 0
    readonly property real idleW: clock.implicitWidth + 20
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

    z: isTarget ? 10 : 1
    x: Math.round((islandContainer.width - width) / 2)
    y: 0
    width: smoothIdleW + (smoothPanelW - smoothIdleW) * openProgress
    height: islandBar.idleHeight + (smoothPanelH - islandBar.idleHeight) * openProgress
    radius: islandBar.idleRadius + (smoothPanelR - islandBar.idleRadius) * openProgress
    HoverHandler { id: centerHover; enabled: !islandBar.isOpen && root.openProgress === 0; margin: root.isHovered ? 8 : 0 }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; enabled: root.openProgress > 0.05 }
    Item {
        id: idleContent
        anchors.centerIn: parent
        width: clock.implicitWidth; height: clock.implicitHeight
        opacity: Math.min(1, Math.max(0, 1 - root.openProgress / 0.15))
        visible: opacity > 0.001
        IslandClock { id: clock; anchors.centerIn: parent; clickable: !islandBar.isOpen && !islandBar.isRemoving; onCalendarRequested: root.calendarRequested() }
    }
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
            onStatusChanged: if (status === Loader.Ready && item && item.widget !== undefined) item.widget = islandBar
            Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
    }
    transform: Translate { y: root.isTranslated ? 4 : 0; Behavior on y { enabled: root.animationsEnabled; NumberAnimation { duration: 250; easing.type: Easing.OutQuint } } }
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
