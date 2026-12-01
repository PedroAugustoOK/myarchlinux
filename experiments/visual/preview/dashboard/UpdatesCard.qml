// Synthetic presentation based on Minflair UpdatesCard.qml; no update operations.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "updatesCard"
    property var widget
    property string updateState: "available"
    property bool animationsEnabled: true
    readonly property bool busy: updateState === "checking" || updateState === "updating"
    readonly property int repositoryCount: 5
    readonly property int aurCount: 2
    readonly property int pendingCount: repositoryCount + aurCount
    implicitWidth: 350; implicitHeight: column.implicitHeight + 32
    radius: 12; color: "#17141d"; border.color: "#37313f"
    ColumnLayout { id: column; anchors.fill: parent; anchors.margins: 16; spacing: 8
        RowLayout { Layout.fillWidth: true
            Text { text: "System Updates"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 14; font.bold: true }
            Item { Layout.fillWidth: true }
            Rectangle { objectName: "updatesBadge"; visible: root.updateState === "available"; radius: 9; implicitWidth: badge.implicitWidth+12; implicitHeight: 18; color: "#493861"
                Text { id: badge; objectName: "updatesBadgeText"; anchors.centerIn: parent; text: root.pendingCount + " NEW"; font.family: "Geist"; font.pixelSize: 9; font.bold: true; color: "#a77ef5" }
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#37313f" }
        RowLayout { Layout.fillWidth: true; spacing: 14
            Text {
                id: statusMark
                objectName: "updatesStatusMark"
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.busy ? "↻" : root.updateState === "available" ? "↑" : "✓"
                color: root.updateState === "checking" ? "#908a99" : "#a77ef5"
                font.pixelSize: 23
                RotationAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 1000
                    loops: Animation.Infinite
                    running: root.animationsEnabled && root.busy
                    onRunningChanged: if (!running) statusMark.rotation = 0
                }
            }
            ColumnLayout { Layout.fillWidth: true; spacing: 2
                Text { objectName: "updatesStatusTitle"; Layout.fillWidth: true; elide: Text.ElideRight; text: root.updateState === "current" ? "System up to date" : root.updateState === "checking" ? "Checking updates..." : root.updateState === "updating" ? "Updating system..." : root.pendingCount + " packages pending"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 12; font.bold: true }
                Text { objectName: "updatesStatusDetail"; Layout.fillWidth: true; elide: Text.ElideRight; text: root.busy ? "Please wait" : root.updateState === "available" ? "Pacman: " + root.repositoryCount + " | AUR: " + root.aurCount : "All packages are currently up to date"; color: "#908a99"; font.family: "Geist"; font.pixelSize: 10 }
            }
            Rectangle { objectName: "syntheticUpdateButton"; implicitWidth: 64; implicitHeight: 28; radius: 8; color: "#40334e"
                Text { anchors.centerIn: parent; text: root.updateState === "available" ? "Update" : "Check"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 11 }
                MouseArea { anchors.fill: parent; onClicked: root.updateState = root.updateState === "current" ? "available" : "current" }
            }
        }
    }
}
