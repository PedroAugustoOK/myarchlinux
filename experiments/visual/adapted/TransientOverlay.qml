// Partial source-contract experiment based on Minflair IslandCenterPill / BaseNotifLayer.
// Source revision and GPLv3 license: ../README.md and ../LICENSE. Synthetic events only.
import QtQuick
import QtQuick.Layouts
Item {
    id: root
    required property Item center
    property bool animationsEnabled: true
    property bool notificationActive: false
    property bool removing: false
    property bool critical: false
    property bool effectiveHover: false
    property bool slotBActive: false
    property var dataA: ({})
    property var dataB: ({})
    property real remainingRatio: 1
    property int notificationDuration: 5500
    property real dragOffset: 0
    property bool osdActive: false
    property bool showProgress: true
    property bool muted: false
    property real level: 0
    property string osdTitle: "Volume"
    property string osdValue: "0%"
    property string osdIcon: "♫"
    readonly property color osdForeground: "#d1d1d1"
    readonly property color osdAccent: "#a77ef5"
    readonly property color osdMuted: Qt.rgba(osdForeground.r, osdForeground.g, osdForeground.b, 0.4)
    readonly property color osdTrackColor: Qt.rgba(osdForeground.r * 0.3 + osdAccent.r * 0.7,
                                                  osdForeground.g * 0.3 + osdAccent.g * 0.7,
                                                  osdForeground.b * 0.3 + osdAccent.b * 0.7, 0.06)
    readonly property real notificationWidth: Math.min(380, Math.max(0, center.islandContainer.width - 32))
    readonly property real notificationHeight: Math.max((slotBActive ? bodyB.implicitHeight : bodyA.implicitHeight) + 28,36)
    readonly property real osdWidth: Math.min(Math.max(0, center.islandContainer.width - 32), showProgress ? 260 : (discreteRow.implicitWidth>0 ? Math.round(discreteRow.implicitWidth+32) : 175))
    readonly property alias notificationOpacity: notifContent.opacity
    readonly property alias osdOpacity: osdContent.opacity
    readonly property alias hover: notifMouse.containsMouse
    objectName: "transientOverlay"

    component NotificationSlot: NotificationBody {
        id: slot
        property real slide: 0
        // Keep layout measurement active during the zero-opacity entrance pause.
        transform: Translate { y: slot.slide }
    }

    function defaultDuration(title, isCritical) {
        if (isCritical) return 0
        if (title==="Volume" || title==="Brightness" || title==="Microphone") return 1800
        if (title==="Power Menu") return 10000
        return 5500
    }
    function showNotification(app,title,body,isCritical,duration,artwork) {
        let data={app:app || "", title:title || "", body:body || "", critical:!!isCritical, artwork:!!artwork}
        const replacing = notificationActive && !removing
        removalTimer.stop(); unhoverTimer.stop(); elapsed.stop()
        const activeSlot = slotBActive ? bodyB : bodyA
        const inactiveSlot = slotBActive ? bodyA : bodyB
        // During a burst, keep the more visible message as the outgoing slot.
        const reuseIncoming = replacement.running && activeSlot.opacity < inactiveSlot.opacity
        replacement.stop()
        slotBActive = replacing && (reuseIncoming ? slotBActive : !slotBActive)
        if (slotBActive)
            dataB = data
        else
            dataA = data
        if (replacing && animationsEnabled) {
            replacement.incoming = slotBActive ? bodyB : bodyA
            replacement.outgoing = slotBActive ? bodyA : bodyB
            setSlot(replacement.incoming, 0, 0.98, 4)
            replacement.incoming.polishContent()
            replacement.start()
        } else {
            settleContent()
        }
        critical=!!isCritical; removing=false; notificationActive=true; remainingRatio=1; dragOffset=0
        effectiveHover=notifMouse.containsMouse
        notificationDuration=duration===undefined ? defaultDuration(title,critical) : Math.max(250,duration)
        if (!critical) { elapsed.duration=notificationDuration; elapsed.start(); if (effectiveHover) elapsed.pause() }
    }
    function dismissNotification() {
        if (!notificationActive) return
        elapsed.stop(); unhoverTimer.stop(); effectiveHover=false; removing=true; dragOffset=0
        if (animationsEnabled) removalTimer.restart(); else finishRemoval()
    }
    function finishRemoval() {
        if (!removing)
            return
        removing=false; notificationActive=false
        settleContent()
    }
    function setSlot(slot, opacity, scale, slide) {
        slot.opacity = opacity
        slot.scale = scale
        slot.slide = slide
    }
    function settleContent() {
        replacement.stop()
        setSlot(slotBActive ? bodyB : bodyA, 1, 1, 0)
        setSlot(slotBActive ? bodyA : bodyB, 0, 0.98, -4)
    }
    function showOsd(title,value,amount,isMuted,progress,icon,duration) {
        osdTitle=title; osdValue=value; level=Math.max(0,Math.min(1,amount)); muted=!!isMuted; showProgress=!!progress; osdIcon=icon || "•"
        osdActive=true; osdTimer.interval=duration===undefined ? (showProgress ? 1500 : 2000) : Math.max(1,duration); osdTimer.restart()
    }
    function clear() { elapsed.stop(); osdTimer.stop(); removalTimer.stop(); unhoverTimer.stop(); notificationActive=false; removing=false; osdActive=false; remainingRatio=1; dragOffset=0; settleContent() }
    onAnimationsEnabledChanged: if (!animationsEnabled) {
        if (removing)
            finishRemoval()
        else
            settleContent()
    }
    NumberAnimation { id: elapsed; target: root; property: "remainingRatio"; from: 1; to: 0; onFinished: if (root.notificationActive && !root.critical && !root.effectiveHover) root.dismissNotification() }
    ParallelAnimation {
        id: replacement
        property Item incoming
        property Item outgoing
        NumberAnimation { target: replacement.outgoing; property: "opacity"; to: 0; duration: 150; easing.type: Easing.OutCubic }
        NumberAnimation { target: replacement.outgoing; property: "scale"; to: 0.98; duration: 150; easing.type: Easing.OutCubic }
        NumberAnimation { target: replacement.outgoing; property: "slide"; to: -4; duration: 150; easing.type: Easing.OutCubic }
        SequentialAnimation {
            PauseAnimation { objectName: "notificationIncomingDelay"; duration: 30 }
            ParallelAnimation {
                NumberAnimation { target: replacement.incoming; property: "opacity"; to: 1; duration: 350; easing.type: Easing.OutCubic }
                NumberAnimation { target: replacement.incoming; property: "scale"; to: 1; duration: 350; easing.type: Easing.OutQuint }
                NumberAnimation { target: replacement.incoming; property: "slide"; to: 0; duration: 350; easing.type: Easing.OutQuint }
            }
        }
    }
    Timer { id: osdTimer; repeat: false; onTriggered: root.osdActive=false }
    Timer { id: removalTimer; interval: 150; repeat: false; onTriggered: root.finishRemoval() }
    Timer { id: unhoverTimer; interval: 350; repeat: false; onTriggered: { if (!notifMouse.containsMouse) { root.effectiveHover=false; if (elapsed.paused) elapsed.resume() } } }
    Item {
        id: notifContent; objectName: "notificationLayer"; anchors.fill: parent; clip: true
        opacity: root.center.openProgress>0 ? Math.min(1,Math.max(0,(0.35-root.center.openProgress)/0.35))*root.center.notifProgress : root.center.notifProgress
        scale: root.center.openProgress>0 ? 0.95+0.05*Math.min(1,Math.max(0,(0.35-root.center.openProgress)/0.35)) : 0.95+0.05*root.center.notifProgress
        visible: opacity>0.001
        transform: Translate { x: root.dragOffset }
        NotificationSlot { id: bodyA; objectName: "notificationSlotA"; anchors.fill: parent; anchors.margins: 12; notifData: root.dataA }
        NotificationSlot { id: bodyB; objectName: "notificationSlotB"; anchors.fill: parent; anchors.margins: 12; notifData: root.dataB; opacity: 0; scale: 0.98; slide: -4 }
        Rectangle { objectName: "notificationTimerTrack"; anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; anchors.leftMargin: 12; anchors.rightMargin: 12; height: 2; radius: 1; color: "#25202d"; visible: (root.slotBActive ? root.dataB.title : root.dataA.title)!=="Volume" && (root.slotBActive ? root.dataB.title : root.dataA.title)!=="Brightness" && (root.slotBActive ? root.dataB.title : root.dataA.title)!=="Microphone"
            Rectangle { objectName: "notificationTimerFill"; width: parent.width*root.remainingRatio; height: parent.height; radius: 1; color: "#a77ef5" }
        }
        MouseArea {
            id: notifMouse; objectName: "notificationMouse"; anchors.fill: parent; hoverEnabled: true; enabled: root.center.openProgress===0 && root.notificationActive
            property point startPoint
            property bool moved: false
            onEntered: { unhoverTimer.stop(); root.effectiveHover=true; if (elapsed.running) elapsed.pause() }
            onExited: unhoverTimer.restart()
            onPressed: mouse=>{ startPoint=mapToItem(null,mouse.x,mouse.y); moved=false; root.dragOffset=0 }
            onPositionChanged: mouse=>{ if (pressed) { let p=mapToItem(null,mouse.x,mouse.y), dx=p.x-startPoint.x, dy=p.y-startPoint.y; if (Math.abs(dx)>6 || Math.abs(dy)>6) moved=true; if (Math.abs(dx)>Math.abs(dy)) root.dragOffset=dx; else if (dy < -15) root.dismissNotification() } }
            onReleased: { if (Math.abs(root.dragOffset)>root.width/4) root.dismissNotification(); else root.dragOffset=0 }
            onClicked: if (!moved) root.dismissNotification()
        }
    }
    Behavior on dragOffset { enabled: root.animationsEnabled && !notifMouse.pressed; NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
    Item {
        id: osdContent; objectName: "osdLayer"; anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16
        opacity: Math.min(1,Math.max(0,(root.center.osdProgress-0.15)/0.85)) * (root.center.openProgress>0 || root.center.hasActiveNotifications ? 0 : 1)
        visible: opacity>0.001
        RowLayout {
            anchors.fill: parent; spacing: 8; visible: root.showProgress
            Text {
                objectName: "osdProgressMark"
                Layout.preferredWidth: 14
                Layout.alignment: Qt.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                text: root.osdIcon
                font.pixelSize: 14
                color: root.muted ? root.osdMuted : root.osdAccent
            }
            Rectangle {
                objectName: "osdTrack"
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                height: 5
                radius: 2.5
                color: root.osdTrackColor
                Rectangle {
                    id: progressFill
                    objectName: "osdFill"
                    readonly property real targetWidth: parent.width * root.level
                    width: 0
                    height: parent.height
                    radius: parent.radius
                    color: root.muted ? root.osdMuted : root.osdAccent

                    function syncWidth(animate) {
                        fillMotion.stop()
                        if (animate) {
                            fillMotion.from = progressFill.width
                            fillMotion.to = progressFill.targetWidth
                            fillMotion.start()
                        } else {
                            progressFill.width = progressFill.targetWidth
                        }
                    }
                    onTargetWidthChanged: syncWidth(root.animationsEnabled)
                    Component.onCompleted: syncWidth(false)
                    Connections {
                        target: root
                        function onAnimationsEnabledChanged() {
                            if (!root.animationsEnabled)
                                progressFill.syncWidth(false)
                        }
                    }
                    NumberAnimation {
                        id: fillMotion
                        target: progressFill
                        property: "width"
                        duration: 150
                        easing.type: Easing.OutQuad
                    }
                }
            }
            Text {
                objectName: "osdValue"
                Layout.maximumWidth: Math.max(0, Math.max(0, root.center.islandContainer.width - 32) * 0.4)
                elide: Text.ElideRight
                text: root.osdValue
                font.family: "Geist"
                font.pixelSize: 9
                font.weight: Font.DemiBold
                color: root.muted ? root.osdMuted : root.osdForeground
            }
        }
        RowLayout {
            id: discreteRow; anchors.centerIn: parent; width: Math.min(implicitWidth, parent.width); spacing: 12; visible: !root.showProgress
            Text {
                objectName: "osdDiscreteMark"
                Layout.preferredWidth: 14
                Layout.alignment: Qt.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                text: root.osdIcon
                font.pixelSize: 14
                color: root.muted ? root.osdMuted : root.osdAccent
            }
            Text {
                objectName: "osdTitle"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignVCenter
                elide: Text.ElideRight
                text: root.osdTitle
                font.family: "Geist"
                font.pixelSize: 9
                font.weight: Font.Medium
                color: root.muted ? root.osdMuted : root.osdForeground
            }
            Rectangle {
                objectName: "osdBadge"
                Layout.alignment: Qt.AlignVCenter
                height: 18
                implicitHeight: height
                implicitWidth: Math.min(badge.implicitWidth + 12, Math.max(0, root.center.islandContainer.width - 32) * 0.4)
                radius: 9
                color: "#17141d"
                border.width: 1
                border.color: root.muted ? "#444444" : root.osdAccent
                Text {
                    id: badge
                    objectName: "osdBadgeText"
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: root.osdValue
                    color: root.muted ? root.osdMuted : root.osdAccent
                    font.family: "Geist"
                    font.pixelSize: 8
                    font.bold: true
                }
            }
        }
    }
}
