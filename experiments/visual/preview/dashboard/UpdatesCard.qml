// Synthetic presentation based on Minflair UpdatesCard.qml; no update operations.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "updatesCard"
    property var widget
    property string updateState: "available"
    implicitWidth: 350; implicitHeight: column.implicitHeight + 32
    radius: 12; color: "#17141d"; border.color: "#37313f"
    ColumnLayout { id: column; anchors.fill: parent; anchors.margins: 16; spacing: 8
        RowLayout { Layout.fillWidth: true
            Text { text: "System Updates"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 14; font.bold: true }
            Rectangle { visible: root.updateState === "available"; radius: 9; implicitWidth: badge.implicitWidth+12; implicitHeight: 18; color: "#493861"
                Text { id: badge; anchors.centerIn: parent; text: "7"; font.pixelSize: 10; color: "#d1d1d1" }
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#37313f" }
        RowLayout { Layout.fillWidth: true; spacing: 14
            Text { text: root.updateState === "current" ? "✓" : "↻"; color: "#a77ef5"; font.pixelSize: 23 }
            ColumnLayout { Layout.fillWidth: true; spacing: 2
                Text { text: root.updateState === "current" ? "System up to date" : root.updateState === "checking" ? "Checking for updates" : root.updateState === "updating" ? "Updating system" : "Updates available"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 12; font.bold: true }
                Text { text: "Synthetic preview data"; color: "#908a99"; font.family: "Geist"; font.pixelSize: 10 }
            }
            Rectangle { objectName: "syntheticUpdateButton"; implicitWidth: 64; implicitHeight: 28; radius: 8; color: "#40334e"
                Text { anchors.centerIn: parent; text: root.updateState === "available" ? "Update" : "Check"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 11 }
                MouseArea { anchors.fill: parent; onClicked: root.updateState = root.updateState === "current" ? "available" : "current" }
            }
        }
    }
}
