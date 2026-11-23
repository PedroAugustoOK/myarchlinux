// Partial synthetic composition based on Minflair MiniMusicWidget and MusicCavaBars.
// GPLv3 source and pinned revision are documented in experiments/visual/README.md.
import QtQuick
import QtQuick.Controls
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
    implicitWidth: playerWidth; implicitHeight: main.implicitHeight
    width: implicitWidth; height: implicitHeight
    ColumnLayout {
        id: main; anchors.fill: parent; spacing: 14
        RowLayout {
            Layout.preferredWidth: root.playerWidth; Layout.fillWidth: false; spacing: 16
            Rectangle {
                objectName: "musicArtwork"; Layout.preferredWidth: root.artSize; Layout.preferredHeight: root.artSize
                radius: 16; color: root.state.artwork ? "#54406a" : "#191420"; antialiasing: true
                gradient: Gradient {
                    GradientStop { position: 0; color: root.state.artwork ? "#765091" : "#191420" }
                    GradientStop { position: 1; color: root.state.artwork ? "#30243e" : "#191420" }
                }
                Text { anchors.centerIn: parent; text: root.state.artwork ? "✦" : "♫"; font.pixelSize: parent.width*0.4; color: "#a77ef5" }
            }
            ColumnLayout {
                id: metadata; Layout.fillWidth: true; Layout.minimumWidth: 0; spacing: 4
                Rectangle {
                    Layout.preferredHeight: 24; Layout.preferredWidth: badge.implicitWidth+24; radius: 12
                    color: root.state.playerConfigured ? "#292531" : "#a77ef5"
                    Text { id: badge; anchors.centerIn: parent; text: root.state.playerConfigured ? "Synthetic Player" : "Configure Player"; color: root.state.playerConfigured ? "#d1d1d1" : "#030107"; font.family: "Geist"; font.pixelSize: 10; font.bold: true }
                }
                Lab.TypewriterText { objectName: "musicTitle"; Layout.fillWidth: true; text: root.state.media ? root.state.title : "No Music"; color: "#d1d1d1"; customSize: 14; font.bold: true; elide: Text.ElideRight; animationsEnabled: root.animationsEnabled }
                Lab.TypewriterText { Layout.fillWidth: true; text: root.state.media ? root.state.artist : (root.state.playerConfigured ? "Open a music player to get started" : "Click below to configure"); color: "#f57eb6"; customSize: 12; elide: Text.ElideRight; animationsEnabled: root.animationsEnabled }
                Slider {
                    id: progress; objectName: "musicProgress"; implicitHeight: 14; Layout.fillWidth: true; from: 0; to: 1
                    enabled: root.state.media && root.state.duration>0
                    value: root.state.media && root.state.duration>0 ? Math.max(0,Math.min(1,root.state.position/root.state.duration)) : 0
                    onMoved: root.intent("seek",value*root.state.duration)
                    background: Rectangle { x: progress.leftPadding; y: progress.topPadding+progress.availableHeight/2-height/2; width: progress.availableWidth; height: progress.hovered || progress.pressed ? 5 : 3; radius: height/2; color: "#403948"
                        Rectangle { width: parent.width*progress.visualPosition; height: parent.height; radius: height/2; color: "#a77ef5" }
                        Behavior on height { enabled: root.animationsEnabled; NumberAnimation { duration: 150 } }
                    }
                    handle: Rectangle { x: progress.leftPadding+progress.visualPosition*(progress.availableWidth-width); y: progress.topPadding+progress.availableHeight/2-height/2; width: progress.pressed ? 12 : progress.hovered ? 10 : 6; height: width; radius: width/2; color: "#d1d1d1"; visible: progress.enabled }
                }
                RowLayout { Layout.fillWidth: true
                    Text { objectName: "musicElapsed"; text: root.formatTime(root.state.media ? root.state.position : 0); color: "#aaa3b2"; font.family: "Geist"; font.pixelSize: 10 }
                    Item { Layout.fillWidth: true }
                    Text { objectName: "musicDuration"; text: root.formatTime(root.state.media ? root.state.duration : 0); color: "#aaa3b2"; font.family: "Geist"; font.pixelSize: 10 }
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
                                MusicTransportIcon { objectName: visible ? "musicIcon-"+modelData : ""; anchors.centerIn: parent; visible: modelData==="play" || modelData==="previous" || modelData==="next"; symbol: modelData==="play" ? (root.state.playing ? "pause" : "play") : modelData; color: modelData==="play" ? "#030107" : "#d1d1d1" }
                                Text { objectName: visible ? "musicIcon-"+modelData : ""; anchors.centerIn: parent; visible: modelData==="shuffle" || modelData==="loop"; text: modelData==="shuffle" ? "⤨" : "↻"; font.pixelSize: 14; color: ((modelData==="shuffle" && root.state.shuffle) || (modelData==="loop" && root.state.loop)) ? "#a77ef5" : "#d1d1d1" }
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
                                Rectangle { objectName: "musicBar-"+index; anchors.centerIn: parent; width: 3; radius: 1.5; color: "#a77ef5"
                                    height: !root.state.playing || root.state.powerSaver ? 2 : 2+(Math.max(0,Math.min(100,root.state.levels[Math.min(35,Math.floor(index*35/27))] || 0))/100)*16
                                    Behavior on height { enabled: root.animationsEnabled; NumberAnimation { duration: 100; easing.type: Easing.OutQuad } }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    function formatTime(seconds) { let n=Math.max(0,Math.floor(seconds)); return Math.floor(n/60)+":"+("0"+(n%60)).slice(-2) }
}
