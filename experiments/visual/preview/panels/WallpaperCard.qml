import QtQuick
import QtQuick.Effects

Item {
    id: root
    required property var wallpaper
    required property int index
    property bool selected: false
    readonly property bool hovered: hover.hovered
    readonly property real cornerRadius: Math.min(16, 16 * height / 162)
    property bool animationsEnabled: true
    signal activated(int index)
    width: 240; height: 162
    objectName: "wallpaperCard-" + index
    // Never resolve arbitrary fixture paths: only the eight bundled IDs are accepted.
    readonly property int assetIndex: /^wall-[1-8]$/.test(wallpaper.id) ? Number(wallpaper.id.slice(5)) : 0
    readonly property url bundledSource: assetIndex ? Qt.resolvedUrl("../wallpapers/synthetic-"+assetIndex+".png") : ""
    readonly property url softwareSource: assetIndex ? Qt.resolvedUrl("../wallpapers/synthetic-"+assetIndex+"-software.png") : ""
    readonly property bool softwareRenderer: GraphicsInfo.api === GraphicsInfo.Software
    Rectangle {
        anchors.fill: parent; radius: root.cornerRadius; color: "#211e27"
        Item {
            id: imageLayer
            anchors.fill: parent; anchors.margins: borderRect.border.width
            visible: !root.softwareRenderer
            layer.enabled: !root.softwareRenderer
            Image {
                id: image
                objectName: "wallpaperImage-" + root.index
                anchors.fill: parent
                source: root.bundledSource
                fillMode: Image.PreserveAspectCrop
                asynchronous: true; cache: true; sourceSize: Qt.size(450, 270); mipmap: true
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { enabled: root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutCubic } }
            }
            Rectangle {
                objectName: "wallpaperGradient"
                anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                height: parent.height * 0.55
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 0.35; color: "#59000000" }
                    GradientStop { position: 1; color: "#d9000000" }
                }
            }
            layer.effect: MultiEffect {
                maskEnabled: true; maskThresholdMin: 0.5; maskSpreadAtMin: 1
                maskSource: ShaderEffectSource {
                    visible: false; hideSource: true; smooth: true
                    sourceItem: Rectangle { width:imageLayer.width; height:imageLayer.height; radius:Math.max(0,root.cornerRadius-borderRect.border.width); antialiasing:true; color:"white" }
                }
            }
        }
        Image {
            objectName:"wallpaperSoftwareImage"
            anchors.fill:parent; anchors.margins:borderRect.border.width
            visible:root.softwareRenderer; source:root.softwareSource
            fillMode:Image.PreserveAspectCrop; asynchronous:true; cache:true; smooth:true
        }
        Text {
            objectName:"wallpaperTitle"
            anchors.left:parent.left; anchors.right:parent.right; anchors.bottom:parent.bottom; anchors.margins:12
            text:root.wallpaper.name; font.family:"Geist"; font.pixelSize:12; font.bold:root.selected
            horizontalAlignment:Text.AlignHCenter; elide:Text.ElideRight; color:root.selected ? "#a77ef5" : "white"; z:11
            Behavior on color { enabled:root.animationsEnabled; ColorAnimation { duration:150 } }
        }
        Rectangle {
            id:borderRect; objectName:"wallpaperBorder"; anchors.fill:parent; radius:root.cornerRadius; color:"transparent"; z:10
            border.width:root.selected ? 2 : 1
            border.color:root.selected ? "#a77ef5" : (hover.hovered ? "#736d7c" : "#49444f")
            Behavior on border.color { enabled:root.animationsEnabled; ColorAnimation { duration:150 } }
            Behavior on border.width { enabled:root.animationsEnabled; NumberAnimation { duration:150 } }
        }
    }
    HoverHandler { id:hover; cursorShape:Qt.PointingHandCursor }
    TapHandler { onTapped:root.activated(root.index) }
}
