import QtQuick

// Derived from SystemUsageCard.qml, Minflair d2d47d005932455ba5dadf82d7b7fec48c0d0ad6 (GPLv3).
Item {
    id:ring
    property real usage:0
    property bool animationsEnabled:true
    property string kind:"usage"
    property color accent:"#a77ef5"
    property color complement:"#f57eb6"
    property color inactive:Qt.rgba((209 / 255) * 0.3 + accent.r * 0.7,
                                    (209 / 255) * 0.3 + accent.g * 0.7,
                                    (209 / 255) * 0.3 + accent.b * 0.7, 0.06)
    readonly property int size:90
    readonly property int segmentCount:24
    readonly property real clampedUsage:Math.max(0,Math.min(100,usage))
    readonly property int activeSegments:Math.round(clampedUsage/100*segmentCount)
    readonly property real innerRadius:size*0.27
    readonly property real outerRadius:size*0.5
    readonly property real segmentWidth:3.5
    readonly property real startAngle:-225
    readonly property real sweepAngle:270
    readonly property real heat:Math.max(0,Math.min(1,(clampedUsage-60)/40))
    implicitWidth:size; implicitHeight:size; width:size; height:size
    objectName:kind+"Ring"
    function mix(a, b, t) {
        const fraction = Math.max(0, Math.min(1, t))
        return Qt.rgba(a.r + (b.r - a.r) * fraction,
                       a.g + (b.g - a.g) * fraction,
                       a.b + (b.b - a.b) * fraction,
                       a.a + (b.a - a.a) * fraction)
    }
    Repeater {
        model:ring.segmentCount
        Rectangle {
            id:seg; required property int index
            readonly property real fraction:index/(ring.segmentCount-1)
            readonly property real angleDeg:ring.startAngle+fraction*ring.sweepAngle
            readonly property real angleRad:angleDeg*Math.PI/180
            readonly property real midRadius:(ring.innerRadius+ring.outerRadius)/2
            readonly property bool active:index<ring.activeSegments
            readonly property int staggerDelay:(active ? index : ring.segmentCount-1-index)*13
            property real lit:0
            property color segmentColor:ring.mix(ring.accent,ring.complement,ring.heat*fraction)
            objectName:ring.kind+"Segment-"+index
            width:ring.segmentWidth; height:ring.outerRadius-ring.innerRadius-2; radius:width/2
            x:ring.size/2+midRadius*Math.cos(angleRad)-width/2
            y:ring.size/2+midRadius*Math.sin(angleRad)-height/2
            rotation:angleDeg+90; color:ring.mix(ring.inactive,segmentColor,lit)
            function syncLit() { litAnimation.stop(); if(!ring.animationsEnabled) lit=active ? 1 : 0; else litAnimation.restart() }
            onActiveChanged:syncLit()
            Component.onCompleted:syncLit()
            Connections {
                target: ring
                function onAnimationsEnabledChanged() {
                    if (!ring.animationsEnabled)
                        seg.syncLit()
                }
            }
            SequentialAnimation { id:litAnimation; PauseAnimation { duration:seg.staggerDelay } NumberAnimation { target:seg; property:"lit"; to:seg.active ? 1 : 0; duration:150; easing.type:Easing.OutCubic } }
            Behavior on segmentColor { enabled:ring.animationsEnabled; ColorAnimation { duration:250; easing.type:Easing.OutCubic } }
        }
    }
    Text { objectName:ring.kind+"Percent"; anchors.centerIn:parent; text:Math.round(ring.clampedUsage)+"%"; font.family:"Geist"; font.pixelSize:11; font.bold:true; color:"#a77ef5" }
}
