// Modified for MyArchLinux visual experiment, 2026-11-16.
// Source and license: ../README.md and ../LICENSE.
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Item {
    id: root
    property real fontScale: 1
    property real durationFactor: 1
    property bool animationsEnabled: true
    property bool shadowAllowed: false
    property int fastDuration: Math.round(150 * durationFactor)
    property int expressiveDuration: Math.round(500 * durationFactor)
    property int ultraSlowDuration: Math.round(400 * durationFactor)

    property int iconSize: 32
    property color iconColor: "#a77ef5"
    property string plusStarPath: "M 11.6 2.5 Q 12 1.2 12.4 2.5 L 14 10 L 21.5 11.6 Q 22.8 12 21.5 12.4 L 14 14 L 12.4 21.5 Q 12 22.8 11.6 21.5 L 10 14 L 2.5 12.4 Q 1.2 12 2.5 11.6 L 10 10 Z"
    readonly property int scaledIconSize: Math.round(iconSize * root.fontScale)
    property bool enableIntroAnim: true
    property bool enableIntervalAnim: true
    // Static capture and disabled-animation mode must not retain a partial intro.
    onAnimationsEnabledChanged: if (!animationsEnabled) {
        introAnim.stop(); intervalAnim.stop()
        mainStarShape.scale=1; mainStarShape.rotation=0
        xStarShape.scale=1; xStarShape.rotation=45
    }

    width: scaledIconSize
    height: scaledIconSize
    implicitWidth: scaledIconSize
    implicitHeight: scaledIconSize
    layer.enabled: root.shadowAllowed

    Item {
        id: starContainer

        width: 24
        height: 24
        scale: root.scaledIconSize / 24
        rotation: 45
        anchors.centerIn: parent
        enabled: false

        Item {
            id: mainStarShape
            objectName: "mainStarShape"

            width: 24
            height: 24
            transformOrigin: Item.Center
            rotation: 0

            Shape {
                width: 24
                height: 24
                preferredRendererType: Shape.CurveRenderer
                opacity: 0.4

                ShapePath {
                    fillColor: root.iconColor
                    strokeColor: "transparent"
                    strokeWidth: 0

                    PathSvg {
                        path: root.plusStarPath
                    }

                }

            }

        }

        Item {
            id: xStarShape
            objectName: "xStarShape"

            width: 24
            height: 24
            transformOrigin: Item.Center
            rotation: 45
            scale: 1

            Shape {
                width: 24
                height: 24
                preferredRendererType: Shape.CurveRenderer
                opacity: 1

                ShapePath {
                    fillColor: root.iconColor
                    strokeColor: "transparent"
                    strokeWidth: 0

                    PathSvg {
                        path: root.plusStarPath
                    }

                }

            }

        }

        SequentialAnimation {
            id: introAnim

            running: root.animationsEnabled && root.enableIntroAnim

            PropertyAction {
                target: mainStarShape
                property: "scale"
                value: 0
            }

            PropertyAction {
                target: xStarShape
                property: "scale"
                value: 0
            }

            PropertyAction {
                target: mainStarShape
                property: "rotation"
                value: -360
            }

            PropertyAction {
                target: xStarShape
                property: "rotation"
                value: -315
            }

            PauseAnimation {
                duration: Math.round(200 * root.durationFactor)
            }

            ParallelAnimation {
                ParallelAnimation {
                    NumberAnimation {
                        target: mainStarShape
                        property: "scale"
                        to: 1
                        duration: Math.round(900 * root.durationFactor)
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.2
                    }

                    NumberAnimation {
                        target: mainStarShape
                        property: "rotation"
                        to: 0
                        duration: Math.round(900 * root.durationFactor)
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.2
                    }

                }

                SequentialAnimation {
                    PauseAnimation {
                        duration: root.fastDuration
                    }

                    ParallelAnimation {
                        NumberAnimation {
                            target: xStarShape
                            property: "scale"
                            to: 1
                            duration: Math.round(900 * root.durationFactor)
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.2
                        }

                        NumberAnimation {
                            target: xStarShape
                            property: "rotation"
                            to: 45
                            duration: Math.round(900 * root.durationFactor)
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.2
                        }

                    }

                }

            }

        }

        SequentialAnimation {
            id: intervalAnim

            running: root.animationsEnabled && root.durationFactor > 0 && root.enableIntervalAnim && !introAnim.running
            loops: Animation.Infinite

            PauseAnimation {
                duration: root.expressiveDuration * 10
            }

            ParallelAnimation {
                NumberAnimation {
                    target: mainStarShape
                    property: "rotation"
                    from: 0
                    to: 90
                    duration: root.ultraSlowDuration * 3
                    easing.type: Easing.InOutBack
                    easing.overshoot: 1.2
                }

                NumberAnimation {
                    target: xStarShape
                    property: "rotation"
                    from: 45
                    to: -45
                    duration: root.ultraSlowDuration * 3
                    easing.type: Easing.InOutBack
                    easing.overshoot: 1.2
                }

            }

            PropertyAction {
                target: mainStarShape
                property: "rotation"
                value: 0
            }

            PropertyAction {
                target: xStarShape
                property: "rotation"
                value: 45
            }

        }

    }

    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: root.iconColor
        blurMax: 8 * 2
        shadowBlur: 1
        shadowVerticalOffset: 0
        shadowHorizontalOffset: 0
    }

}
