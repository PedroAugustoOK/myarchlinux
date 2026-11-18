// Modified for MyArchLinux visual experiment, 2026-11-16.
// Source and license: ../README.md and ../LICENSE.
import QtQuick
import QtQuick.Layouts
import qs.Core.Components
import qs.Modules.Bar.Components

IslandBackground {
    id: root
    property bool mediaAvailable: false
    property bool mediaPlaying: false
    property string rightMode: "auto"
    property bool trayEnabled: false
    property bool syntheticTrayAvailable: false
    property bool animationsEnabled: true
    property int normalDuration: 250
    property int expressiveDuration: 500
    property int fastDuration: 150
    signal panelRequested()
    signal trayRequested(int index)

    required property QtObject islandBar
    required property QtObject islandComponents
    required property Item islandContainer
    required property Item centerPill
    property real openProgress: 0
    readonly property bool isTarget: islandBar.activeIslandTarget === "right" && (islandBar.isOpen || islandBar.isRemoving)
    readonly property bool isHovered: rightHover.hovered && !islandBar.isOpen && openProgress === 0
    readonly property bool isTranslated: isHovered || isTarget || openProgress > 0
    readonly property bool hasPlayingMedia: root.mediaAvailable
    readonly property bool showMedia: islandBar ? islandBar.showMediaOnRight : ((root.rightMode === "music") || (root.rightMode === "auto" && hasPlayingMedia))
    readonly property bool isMusicActive: showMedia && root.mediaPlaying
    property real trayWidth: 0
    property bool trayAvailable: false
    readonly property bool showTray: root.trayEnabled && trayAvailable
    // Media block: artwork 20 + gap 8 + visualizer 14 (4 bars + 3 gaps).
    readonly property real artSize: 20
    readonly property real artGap: 8
    readonly property real cavaWidth: 12 + 2
    readonly property real playingMediaW: artSize + artGap + cavaWidth
    readonly property real pausedMediaW: artSize
    readonly property real tuneMediaW: artSize
    readonly property real mediaW: isMusicActive ? playingMediaW : (showMedia ? pausedMediaW : tuneMediaW)
    readonly property real sidePadding: 8
    readonly property real targetIdleW: sidePadding * 2 + mediaW + (showTray ? (islandBar.idleSpacing + trayWidth) : 0)
    property real smoothIdleW: targetIdleW
    readonly property real idleW: smoothIdleW
    readonly property real idleH: islandBar.idleHeight
    readonly property real idleR: islandBar.idleRadius
    readonly property real panelW: isTarget ? islandComponents.getTargetWidth(islandBar.effectivePanel, rightLoader.item, 0) : idleW
    readonly property real panelH: isTarget ? islandComponents.getTargetHeight(islandBar.effectivePanel, rightLoader.item) : idleH
    readonly property real panelR: isTarget ? islandComponents.getTargetRadius(islandBar.effectivePanel) : idleR
    readonly property alias activeItem: rightLoader.item

    z: isTarget ? 10 : 1
    x: Math.min(islandContainer.width - width - islandBar.edgeMargin - (isTarget ? 4 : 0), Math.round(centerPill.x + centerPill.width + islandBar.pillGap))
    y: 0
    width: idleW + (panelW - idleW) * openProgress
    height: idleH + (panelH - idleH) * openProgress
    radius: idleR + (panelR - idleR) * openProgress

    HoverHandler {
        id: rightHover

        enabled: !islandBar.isOpen && root.openProgress === 0
        margin: root.isHovered ? 8 : 0
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        enabled: root.openProgress > 0.05
    }

    Item {
        anchors.fill: parent
        opacity: Math.min(1, Math.max(0, 1 - root.openProgress / 0.15))
        visible: opacity > 0.001
        clip: true

        RowLayout {
            id: rightIdleRow

            anchors.centerIn: parent
            spacing: islandBar.idleSpacing

            SyntheticMedia {
                showMedia: root.showMedia
                playing: root.isMusicActive
                animationsEnabled: root.animationsEnabled
                onRequested: root.panelRequested()
                id: mediaArt

                Layout.alignment: Qt.AlignVCenter
                artSize: root.artSize
                implicitWidth: root.mediaW
                implicitHeight: root.idleH
                clickable: !islandBar.isOpen
            }

            SyntheticTray {
                available: root.syntheticTrayAvailable
                enabled: !islandBar.isOpen && !islandBar.isRemoving
                onRequested: index => root.trayRequested(index)
                id: trayGroup

                Layout.alignment: Qt.AlignVCenter
                compact: true
                hasBackground: false
                maxWidth: 88
                itemSize: 12
                iconSize: 12
                hitPadding: 2
                itemSpacing: islandBar.idleSpacing
                sideMargin: 0
                visible: root.trayEnabled
                onImplicitWidthChanged: {
                    root.trayWidth = implicitWidth;
                    root.trayAvailable = shouldShow;
                }
                onShouldShowChanged: root.trayAvailable = shouldShow
                Component.onCompleted: {
                    root.trayWidth = implicitWidth;
                    root.trayAvailable = shouldShow;
                }
            }

        }

    }

    Item {
        anchors.fill: parent
        anchors.margins: 16
        opacity: islandBar.isRemoving ? Math.min(1, Math.max(0, (root.openProgress - 0.4) / 0.6)) : Math.min(1, Math.max(0, (root.openProgress - 0.2) / 0.8))
        scale: islandBar.isRemoving ? (0.94 + 0.06 * Math.min(1, Math.max(0, (root.openProgress - 0.3) / 0.7))) : (0.94 + 0.06 * Math.min(1, Math.max(0, (root.openProgress - 0.15) / 0.85)))
        visible: opacity > 0.001
        clip: true

        Loader {
            id: rightLoader

            property real targetW: islandComponents.getContentWidth(islandBar.effectivePanel, item)
            property real targetH: islandComponents.getContentHeight(islandBar.effectivePanel, item)

            width: targetW > 0 ? targetW : parent.width
            height: targetH > 0 ? targetH : parent.height
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            active: root.isTarget
            sourceComponent: islandComponents.getComponent(islandBar.effectivePanel)
            opacity: status === Loader.Ready ? 1 : 0
            onStatusChanged: {
                if (status === Loader.Ready && item) {
                    if (item.widget !== undefined)
                        item.widget = islandBar;

                }
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: root.fastDuration
                    easing.type: Easing.OutCubic
                }

            }

        }

    }

    Behavior on smoothIdleW {
        enabled: root.animationsEnabled

        NumberAnimation {
            duration: root.normalDuration
            easing.type: Easing.OutQuint
        }

    }

    transform: Translate {
        x: root.isTranslated ? 4 : 0
        y: root.isTranslated ? 4 : 0

        Behavior on x {
            enabled: root.animationsEnabled

            NumberAnimation {
                duration: root.normalDuration
                easing.type: Easing.OutQuint
            }

        }

        Behavior on y {
            enabled: root.animationsEnabled

            NumberAnimation {
                duration: root.normalDuration
                easing.type: Easing.OutQuint
            }

        }

    }

    Behavior on openProgress {
        enabled: root.animationsEnabled

        NumberAnimation {
            duration: islandBar.isRemoving ? root.normalDuration : root.expressiveDuration
            easing.type: islandBar.isRemoving ? Easing.OutCubic : Easing.OutQuint
            onRunningChanged: {
                if (!running && islandBar.isRemoving)
                    islandBar.checkFinishClosing();

            }
        }

    }

}
