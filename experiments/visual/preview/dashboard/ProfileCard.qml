// Synthetic partial visual based on Minflair GithubWidget.qml. No network or external assets.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "profileCard"
    property bool profileAvailable: true
    property bool profileLoading: false
    property bool showCommitCount: true
    property bool animationsEnabled: true
    property string fullName: "Alex Example"
    property string username: "example-dev"
    property string biography: "Building thoughtful tools, one small idea at a time."
    readonly property color foreground: "#d1d1d1"
    implicitWidth: 280; implicitHeight: (profileAvailable ? profile.implicitHeight : missing.implicitHeight) + 32
    radius: 12; color: "#17141d"; border.color: "#37313f"; border.width: 1
    ColumnLayout {
        id: profile; anchors.fill: parent; anchors.margins: 16; spacing: 12; visible: root.profileAvailable
        RowLayout {
            Layout.fillWidth: true
            spacing: 14
            Item {
                objectName: "syntheticAvatar"
                Layout.preferredWidth: 54
                Layout.preferredHeight: 54
                Rectangle {
                    id: avatarRing
                    objectName: "syntheticAvatarRing"
                    anchors.fill: parent
                    radius: width / 2
                    gradient: Gradient { GradientStop { position: 0; color: "#a77ef5" } GradientStop { position: 1; color: "#f57eb6" } }
                    scale: avatarHover.hovered ? 1.06 : 1
                    Behavior on scale { enabled: root.animationsEnabled; NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
                    RotationAnimation on rotation {
                        from: 0
                        to: 360
                        duration: 800
                        loops: Animation.Infinite
                        running: root.profileAvailable && root.profileLoading && root.animationsEnabled
                        onRunningChanged: if (!running) avatarRing.rotation = 0
                    }
                }
                Rectangle {
                    objectName: "syntheticAvatarBacking"
                    anchors.centerIn: parent; width: 50; height: 50; radius: width / 2; color: "#030107"
                }
                Rectangle {
                    objectName: "syntheticAvatarContent"
                    anchors.centerIn: parent; width: 44; height: 44; radius: width / 2; color: "#332b41"
                    Text { anchors.centerIn: parent; text: "✦"; color: "#d1d1d1"; font.pixelSize: 16 }
                }
                HoverHandler { id: avatarHover }
            }
            ColumnLayout { Layout.fillWidth: true; spacing: 2
                Text {
                    objectName: "profileName"
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: root.fullName || root.username
                    color: root.foreground
                    font.family: "Geist"
                    font.pixelSize: 14
                    font.bold: true
                }
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: "@" + root.username
                    color: Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.4)
                    font.family: "Geist"
                    font.pixelSize: 12
                }
            }
        }
        Text {
            objectName: "profileBiography"
            Layout.fillWidth: true
            text: root.biography
            visible: text.length > 0
            color: root.foreground
            font.family: "Geist"
            font.pixelSize: 12
            font.italic: true
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#37313f" }
        ColumnLayout {
            id: statistics
            objectName: "profileStatistics"
            Layout.fillWidth: true
            spacing: 4
            readonly property var rows: [
                ["Total Commits", "1284", "◈"],
                ["Total Stars", "342", "☆"],
                ["Repositories", "28", "◇"],
                ["Total Forks", "76", "⑂"],
            ]

            Repeater {
                model: root.showCommitCount ? statistics.rows : statistics.rows.slice(1)
                RowLayout {
                    required property var modelData
                    objectName: "profileStatistic"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    spacing: 12

                    Item {
                        implicitWidth: 14
                        implicitHeight: 14
                        Text {
                            anchors.centerIn: parent
                            text: modelData[2]
                            color: "#a77ef5"
                            font.family: "Geist"
                            font.pixelSize: 14
                        }
                    }
                    Text {
                        Layout.fillWidth: true
                        text: modelData[0]
                        color: "#d1d1d1"
                        font.family: "Geist"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                    Text {
                        text: modelData[1]
                        color: "#d1d1d1"
                        font.family: "Geist"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }
            }
        }
        ProfileRepository {
            Layout.fillWidth: true
            animationsEnabled: root.animationsEnabled
        }
    }
    Column { id: missing; anchors.centerIn: parent; width: parent.width-32; spacing: 12; visible: !root.profileAvailable
        Rectangle {
            objectName: "profileEmptyAvatar"
            anchors.horizontalCenter: parent.horizontalCenter
            width: 64; height: 64; radius: width / 2; color: "#211e27"
            Text { anchors.centerIn: parent; text: "◎"; font.pixelSize: 40; color: "#a77ef5" }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Username Required"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 14; font.bold: true }
        Text { width: parent.width; text: "Configure a synthetic profile to view statistics."; color: "#aaa3b2"; font.family: "Geist"; wrapMode: Text.Wrap; horizontalAlignment: Text.AlignHCenter }
    }
}
