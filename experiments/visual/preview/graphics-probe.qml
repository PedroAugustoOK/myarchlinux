import QtQuick
import QtQuick.Window
import "." as P

// Controlled, short-lived ordinary window; capture only the synthetic item.
Window {
    width: 640; height: 200; visible: true
    P.PreviewScene { id: scene; width: 640; height: 200; anchors.centerIn: parent; animationsEnabled: false }
    Timer {
        running: true; repeat: false; interval: 1200
        onTriggered: {
            let api=scene.GraphicsInfo.api
            if (!scene.grabToImage(function(result) {
                let ok=result.saveToFile("opengl-window.png")
                Qt.exit(ok ? (api===GraphicsInfo.OpenGL ? 11 : api===GraphicsInfo.Software ? 12 : 13) : 2)
            })) Qt.exit(3)
        }
    }
}
