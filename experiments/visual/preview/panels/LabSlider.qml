// Synthetic visual slider; input signals only, never controls a system device.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
RowLayout {
    id: root
    property real value: 0
    property bool muted: false
    property string symbol: "•"
    signal moved(real value)
    signal muteRequested()
    spacing: 12; implicitHeight: 30
    Text { objectName: "muteIcon"; text: root.muted ? "×" : root.symbol; color: "#d1d1d1"; font.pixelSize: 17
        MouseArea { anchors.fill: parent; onClicked: root.muteRequested() }
    }
    Slider {
        id: slider; objectName: "labSlider"; implicitHeight: 26; Layout.fillWidth: true; from: 0; to: 1; value: root.value
        onMoved: root.moved(value)
        background: Rectangle { x: slider.leftPadding; y: slider.topPadding + slider.availableHeight/2-height/2; width: slider.availableWidth; height: 5; radius: 3; color: "#403948"
            Rectangle { width: parent.width*slider.visualPosition; height: parent.height; radius: 3; color: "#a77ef5" }
        }
        handle: Rectangle { x: slider.leftPadding+slider.visualPosition*(slider.availableWidth-width); y: slider.topPadding+slider.availableHeight/2-height/2; width: 12; height: 12; radius: 6; color: "#d1d1d1" }
    }
    Text { Layout.preferredWidth: 35; text: Math.round(root.value*100)+"%"; color: "#aaa3b2"; horizontalAlignment: Text.AlignRight; font.family: "Geist"; font.pixelSize: 10 }
}
