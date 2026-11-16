import QtQuick
import QtQuick.Window

Window {
    id: window
    width: 1000; height: 420; visible: true
    title: "MyArchLinux — partial Island preview"
    PreviewScene { id: scene; anchors.fill: parent; focus: true
        Keys.onSpacePressed: togglePanel()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_A) { animationsEnabled=!animationsEnabled; event.accepted=true }
            else if (event.key === Qt.Key_W) { showWorkspaces=!showWorkspaces; event.accepted=true }
            else if (event.key === Qt.Key_Escape) { window.close(); event.accepted=true }
        }
    }
    Text {
        anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottomMargin: 18
        text: "Preview controls: Space open/close · W workspaces · A animations · Esc exit"
        color: "#b8b3c2"; font.pixelSize: 12
    }
}
