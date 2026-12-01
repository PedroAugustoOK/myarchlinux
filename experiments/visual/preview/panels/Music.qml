// Partial synthetic composition based on Minflair MiniMusicWidget and MusicCavaBars.
// GPLv3 source and pinned revision are documented in experiments/visual/README.md.
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import "../dashboard" as Lab
Item {
    id: root
    objectName: "musicPanel"
    property var widget
    required property QtObject state
    property bool animationsEnabled: true
    signal intent(string action, real value)
    property real availableWidth: 410
    readonly property real playerWidth: Math.min(410, availableWidth)
    readonly property real artSize: Math.min(metadata.implicitHeight, Math.max(60, playerWidth - 172))
    readonly property color progressForeground: "#d1d1d1"
    readonly property color progressMuted: Qt.rgba(progressForeground.r, progressForeground.g, progressForeground.b, 0.4)
    readonly property color progressAccent: "#a77ef5"
    implicitWidth: playerWidth; implicitHeight: main.implicitHeight
    width: implicitWidth; height: implicitHeight
    ColumnLayout {
        id: main; anchors.fill: parent; spacing: 14
        RowLayout {
            Layout.preferredWidth: root.playerWidth; Layout.fillWidth: false; spacing: 16
            Item {
                id: artwork
                readonly property bool hasCover: root.state.media && root.state.artwork
                readonly property bool software: GraphicsInfo.api === GraphicsInfo.Software
                objectName: "musicArtwork"
                Layout.preferredWidth: root.artSize
                Layout.preferredHeight: root.artSize

                Image {
                    id: cover
                    objectName: "musicArtworkImage"
                    anchors.fill: parent
                    source: artwork.hasCover && !artwork.software ? Qt.resolvedUrl("../wallpapers/synthetic-2.png") : ""
                    fillMode: Image.PreserveAspectCrop
                    mipmap: true
                    asynchronous: true
                    visible: false
                }
                Rectangle {
                    id: maskShape
                    anchors.fill: parent
                    radius: 16
                    color: "white"
                    antialiasing: true
                    visible: false
                }
                MultiEffect {
                    id: coverEffect
                    objectName: "musicArtworkEffect"
                    anchors.fill: parent
                    source: cover
                    visible: artwork.hasCover && !artwork.software && cover.status === Image.Ready
                    maskEnabled: true
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                    maskSource: ShaderEffectSource {
                        visible: false
                        hideSource: true
                        smooth: true
                        sourceItem: maskShape
                    }
                }
                Rectangle {
                    id: artFallback
                    readonly property bool standIn: artwork.hasCover && artwork.software
                    objectName: "musicArtworkFallback"
                    anchors.fill: parent
                    visible: !coverEffect.visible
                    radius: 16
                    antialiasing: true
                    gradient: Gradient {
                        GradientStop { position: 0; color: artFallback.standIn ? "#765091" : "#191420" }
                        GradientStop { position: 1; color: artFallback.standIn ? "#30243e" : "#191420" }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: artFallback.standIn ? "✦" : "♫"
                        font.pixelSize: parent.width * 0.4
                        color: "#a77ef5"
                    }
                }
            }
            ColumnLayout {
                id: metadata; Layout.fillWidth: true; Layout.minimumWidth: 0; spacing: 4
                Rectangle {
                    Layout.preferredHeight: 24; Layout.preferredWidth: badge.implicitWidth+24; radius: 12
                    color: root.state.playerConfigured ? "#292531" : "#a77ef5"
                    Text { id: badge; anchors.centerIn: parent; text: root.state.playerConfigured ? "Synthetic Player" : "Configure Player"; color: root.state.playerConfigured ? "#d1d1d1" : "#030107"; font.family: "Geist"; font.pixelSize: 10; font.bold: true }
                }
                Lab.TypewriterText {
                    objectName: "musicTitle"
                    Layout.fillWidth: true
                    text: root.state.media ? (root.state.title || "Not Playing") : "No Music"
                    color: "#d1d1d1"
                    customSize: 14
                    font.bold: true
                    elide: Text.ElideRight
                    animationsEnabled: root.animationsEnabled
                }
                Lab.TypewriterText {
                    Layout.fillWidth: true
                    text: root.state.media ? (root.state.artist || "Unknown Artist")
                                           : (root.state.playerConfigured ? "Open a music player to get started"
                                                                          : "Click below to configure")
                    color: "#f57eb6"
                    customSize: 12
                    elide: Text.ElideRight
                    animationsEnabled: root.animationsEnabled
                }
                Slider {
                    id: progress; objectName: "musicProgress"; implicitHeight: 14; Layout.fillWidth: true; from: 0; to: 1
                    hoverEnabled: true
                    enabled: root.state.media && Number.isFinite(root.state.duration) && root.state.duration > 0
                    value: enabled && Number.isFinite(root.state.position)
                           ? Math.max(0, Math.min(1, root.state.position / root.state.duration)) : 0
                    onMoved: root.intent("seek",value*root.state.duration)
                    background: Rectangle {
                        objectName: "musicTrack"
                        x: progress.leftPadding; y: progress.topPadding+progress.availableHeight/2-height/2
                        width: progress.availableWidth; height: progress.hovered || progress.pressed ? 5 : 3
                        radius: height / 2
                        color: Qt.rgba(root.progressForeground.r, root.progressForeground.g, root.progressForeground.b, 0.15)
                        Rectangle {
                            objectName: "musicTrackFill"
                            width: parent.width * progress.visualPosition
                            height: parent.height
                            radius: height / 2
                            color: root.progressAccent
                        }
                        Behavior on height {
                            enabled: root.animationsEnabled
                            NumberAnimation { duration: 150; easing.type: Easing.OutQuad }
                        }
                    }
                    handle: Rectangle {
                        objectName: "musicThumb"
                        x: progress.leftPadding+progress.visualPosition*(progress.availableWidth-width)
                        y: progress.topPadding+progress.availableHeight/2-height/2
                        width: progress.pressed ? 12 : progress.hovered ? 10 : 6
                        height: width; radius: width / 2; color: root.progressAccent; visible: progress.enabled
                    }
                }
                RowLayout { Layout.fillWidth: true
                    Text { objectName: "musicElapsed"; text: root.formatTime(root.state.media ? root.state.position : 0); color: root.progressMuted; font.family: "Geist"; font.pixelSize: 8 }
                    Item { Layout.fillWidth: true }
                    Text { objectName: "musicDuration"; text: root.formatTime(root.state.media ? root.state.duration : 0); color: root.progressMuted; font.family: "Geist"; font.pixelSize: 8 }
                }
                RowLayout {
                    Layout.fillWidth: true; spacing: 0
                    Repeater {
                        model: ["shuffle", "previous", "play", "next", "loop"]
                        Item {
                            required property string modelData; Layout.fillWidth: true; implicitHeight: 36
                            Rectangle {
                                anchors.centerIn: parent; width: modelData==="play" ? 32 : 28; height: width; radius: width/2
                                color: modelData==="play" ? "#a77ef5" : "transparent"; scale: mouse.containsMouse && modelData==="play" ? 1.05 : 1
                                Behavior on scale { enabled: root.animationsEnabled; NumberAnimation { duration: 150 } }
                                MusicTransportIcon {
                                    objectName: "musicIcon-"+modelData; anchors.centerIn: parent
                                    symbol: modelData==="play" ? (root.state.playing ? "pause" : "play") : modelData
                                    color: modelData==="play" ? "#030107" : ((modelData==="shuffle" && root.state.shuffle) || (modelData==="loop" && root.state.loop)) ? "#a77ef5" : "#d1d1d1"
                                }
                                MouseArea { id: mouse; objectName: "music-"+modelData; anchors.fill: parent; hoverEnabled:true; enabled: root.state.media
                                    onClicked: root.intent(modelData,0)
                                }
                            }
                        }
                    }
                }
                Item {
                    objectName: "musicVisualizer"; Layout.fillWidth: true; implicitHeight: 18; Layout.preferredHeight: 18
                    Row { anchors.centerIn: parent; spacing: 2; height: 18
                        Repeater { model: 28
                            Item { required property int index; width: 3; height: 18
                                Rectangle {
                                    id: bar
                                    objectName: "musicBar-" + index
                                    readonly property int sampleIndex: Math.floor(index * 35 / 27)
                                    readonly property real sample: Math.max(0, Math.min(100, root.state.levels[sampleIndex] || 0))
                                    readonly property real targetHeight: !root.state.playing || root.state.powerSaver
                                                                         ? 2 : 2 + sample * 0.16
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: (parent.height - height) / 2
                                    width: 3
                                    height: 2
                                    radius: 1.5
                                    color: "#a77ef5"

                                    function syncHeight(animate) {
                                        heightMotion.stop()
                                        if (animate) {
                                            heightMotion.from = bar.height
                                            heightMotion.to = bar.targetHeight
                                            heightMotion.start()
                                        } else {
                                            bar.height = bar.targetHeight
                                        }
                                    }
                                    onTargetHeightChanged: syncHeight(root.animationsEnabled)
                                    Component.onCompleted: syncHeight(false)
                                    Connections {
                                        target: root
                                        function onAnimationsEnabledChanged() {
                                            if (!root.animationsEnabled)
                                                bar.syncHeight(false)
                                        }
                                    }
                                    NumberAnimation {
                                        id: heightMotion
                                        target: bar
                                        property: "height"
                                        duration: 100
                                        easing.type: Easing.OutQuad
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    function formatTime(seconds) {
        const whole = Number.isFinite(seconds) ? Math.max(0, Math.floor(seconds)) : 0
        return Math.floor(whole / 60) + ":" + ("0" + (whole % 60)).slice(-2)
    }
}
