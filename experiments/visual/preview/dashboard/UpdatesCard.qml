// Modified from Minflair UpdatesCard.qml at d2d47d005932455ba5dadf82d7b7fec48c0d0ad6.
// Source and GPLv3 license: ../../README.md and ../../LICENSE. Synthetic states only.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "updatesCard"
    property var widget
    property string updateState: "available"
    property bool animationsEnabled: true
    readonly property alias actionButton: updateButton
    readonly property bool busy: updateState === "checking" || updateState === "updating"
    readonly property int repositoryCount: 5
    readonly property int aurCount: 2
    readonly property int pendingCount: repositoryCount + aurCount
    readonly property color foreground: "#d1d1d1"
    readonly property color accent: "#a77ef5"
    readonly property color muted: Qt.rgba(foreground.r, foreground.g, foreground.b, 0.4)
    readonly property color secondary: Qt.rgba(foreground.r * 0.3 + accent.r * 0.7,
                                               foreground.g * 0.3 + accent.g * 0.7,
                                               foreground.b * 0.3 + accent.b * 0.7, 0.06)
    implicitWidth: 350; implicitHeight: column.implicitHeight + 28
    radius: 12; color: "#17141d"; border.color: "#37313f"
    ColumnLayout { id: column; anchors.fill: parent; anchors.margins: 14; spacing: 8
        RowLayout { Layout.fillWidth: true
            Text { objectName: "updatesHeading"; text: "System Updates"; color: root.foreground; font.family: "Geist"; font.pixelSize: 14; font.bold: true }
            Item { Layout.fillWidth: true }
            Rectangle { objectName: "updatesBadge"; visible: root.updateState === "available"; radius: 9; implicitWidth: badge.implicitWidth+12; implicitHeight: 18; color: root.secondary
                Text { id: badge; objectName: "updatesBadgeText"; anchors.centerIn: parent; text: root.pendingCount + " NEW"; font.family: "Geist"; font.pixelSize: 9; font.bold: true; color: root.accent }
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#37313f" }
        RowLayout { Layout.fillWidth: true; spacing: 12
            Text {
                id: statusMark
                objectName: "updatesStatusMark"
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.busy ? "↻" : root.updateState === "available" ? "↑" : "✓"
                color: root.updateState === "checking" ? root.muted : root.accent
                font.pixelSize: 16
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
                Text { objectName: "updatesStatusTitle"; Layout.fillWidth: true; elide: Text.ElideRight; text: root.updateState === "current" ? "System up to date" : root.updateState === "checking" ? "Checking updates..." : root.updateState === "updating" ? "Updating system..." : root.pendingCount + " packages pending"; color: root.foreground; font.family: "Geist"; font.pixelSize: 12; font.bold: true }
                Text { objectName: "updatesStatusDetail"; Layout.fillWidth: true; elide: Text.ElideRight; text: root.busy ? "Please wait" : root.updateState === "available" ? "Pacman: " + root.repositoryCount + " | AUR: " + root.aurCount : "All packages are currently up to date"; color: root.muted; font.family: "Geist"; font.pixelSize: 9 }
            }
            Button {
                id: updateButton

                objectName: "syntheticUpdateButton"
                implicitWidth: 64
                implicitHeight: 28
                padding: 0
                focusPolicy: Qt.TabFocus
                text: root.updateState === "available" ? "Update" : "Check"
                onClicked: root.updateState = root.updateState === "current" ? "available" : "current"
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        event.accepted = true
                        if (!event.isAutoRepeat)
                            clicked()
                    }
                }

                background: Rectangle {
                    radius: 8
                    color: "#40334e"
                    border.color: root.accent
                    border.width: updateButton.visualFocus ? 1 : 0
                }
                contentItem: Item {
                    Text {
                        anchors.centerIn: parent
                        text: updateButton.text
                        color: "#d1d1d1"
                        font.family: "Geist"
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
