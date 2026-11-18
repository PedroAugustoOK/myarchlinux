import QtQuick
import QtQuick.Window

Window {
    id: window
    width: 1280; height: 720; visible: true
    title: "MyArchLinux — partial Island preview"
    PreviewScene { id: scene; objectName:"previewScene"; anchors.fill: parent; focus: true
        Keys.onSpacePressed: togglePanel()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_F8) { requestNamedPanel("wallpaper"); event.accepted=true }
            else if (event.key === Qt.Key_F7) { requestNamedPanel("systemTray_0"); event.accepted=true }
            else if (event.key === Qt.Key_F6) { requestNamedPanel("systemUsage"); event.accepted=true }
            else if (event.key === Qt.Key_F4) { requestNamedPanel("powerMenu"); event.accepted=true }
            else if (event.key === Qt.Key_F5) { requestNamedPanel("screenshot"); event.accepted=true }
            else if (event.key === Qt.Key_F3) { requestNamedPanel("clipboard"); event.accepted=true }
            else if (event.key === Qt.Key_F2) { requestNamedPanel("launcher"); event.accepted=true }
            else if (event.key === Qt.Key_Y) { requestNamedPanel("notificationsCenter"); event.accepted=true }
            else if (event.key === Qt.Key_I) { singlePill=!singlePill; event.accepted=true }
            else if (event.key === Qt.Key_P) { rightMode=rightMode === "auto" ? "music" : rightMode === "music" ? "control_center" : "auto"; event.accepted=true }
            else if (event.key === Qt.Key_N) { showSyntheticNotification(); event.accepted=true }
            else if (event.key === Qt.Key_B) { showSecondNotification(); event.accepted=true }
            else if (event.key === Qt.Key_K) { showCriticalNotification(); event.accepted=true }
            else if (event.key === Qt.Key_V) { cycleVolumeOsd(); event.accepted=true }
            else if (event.key === Qt.Key_O) { showDiscreteOsd(); event.accepted=true }
            else if (event.key === Qt.Key_A) { animationsEnabled=!animationsEnabled; event.accepted=true }
            else if (event.key === Qt.Key_W) { showWorkspaces=!showWorkspaces; event.accepted=true }
            else if (event.key === Qt.Key_S) { clockSeconds=!clockSeconds; event.accepted=true }
            else if (event.key === Qt.Key_D) { clockShowDate=!clockShowDate; event.accepted=true }
            else if (event.key === Qt.Key_H) { clock24h=!clock24h; event.accepted=true }
            else if (event.key === Qt.Key_J) { activeWorkspace=activeWorkspace%5+1; event.accepted=true }
            else if (event.key === Qt.Key_C) { toggleCenter(); event.accepted=true }
            else if (event.key === Qt.Key_R) { toggleRight(); event.accepted=true }
            else if (event.key === Qt.Key_M) { mediaMode=(mediaMode+1)%3; event.accepted=true }
            else if (event.key === Qt.Key_T) { trayVisible=!trayVisible; event.accepted=true }
            else if (event.key === Qt.Key_Escape) { window.close(); event.accepted=true }
        }
    }
    Text {
        anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottomMargin: 18
        text: "Preview controls: F8 wallpaper · F7 tray menu · F6 usage · F4 power · F5 capture · F3 clipboard · F2 launcher · Y history · I mode · P right preference · N/B/K notifications · V/O OSD · Space open/close · W workspaces · A animations · S seconds · D date · H 12/24h · J workspace · C center · R right · M media · T tray · Esc exit"
        color: "#b8b3c2"; font.pixelSize: 12
    }
}
