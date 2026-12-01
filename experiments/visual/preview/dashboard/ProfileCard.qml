// Synthetic partial visual based on Minflair GithubWidget.qml. No network or external assets.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "profileCard"
    property bool profileAvailable: true
    property bool profileLoading: false
    property bool animationsEnabled: true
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
                Text { objectName: "profileName"; Layout.fillWidth: true; elide: Text.ElideRight; text: "Alex Example"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 14; font.bold: true }
                Text { Layout.fillWidth: true; elide: Text.ElideRight; text: "@example-dev"; color: "#908a99"; font.family: "Geist"; font.pixelSize: 12 }
            }
        }
        Text { objectName: "profileBiography"; Layout.fillWidth: true; text: "Building thoughtful tools, one small idea at a time."; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 12; font.italic: true; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#37313f" }
        Repeater { model: [ ["Total Commits", "1,284"], ["Total Stars", "342"], ["Repositories", "28"], ["Total Forks", "76"] ]
            RowLayout { Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: modelData[0]; color: "#aaa3b2"; font.family: "Geist"; font.pixelSize: 12 }
                Text { text: modelData[1]; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 12; font.bold: true }
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#37313f" }
        Rectangle {
            objectName: "featuredRepository"; Layout.fillWidth: true; implicitHeight: repo.implicitHeight + 24
            radius: 8; color: "#23202a"; border.color: "#37313f"; scale: repoHover.hovered ? 1.02 : 1
            Behavior on scale { enabled: root.animationsEnabled; NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
            HoverHandler { id: repoHover }
            ColumnLayout { id: repo; anchors.fill: parent; anchors.margins: 12; spacing: 4
                Text { text: "◈  example-project"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 13; font.bold: true }
                Text { Layout.fillWidth: true; text: "A small collection of useful ideas."; color: "#aaa3b2"; font.family: "Geist"; font.pixelSize: 11; wrapMode: Text.Wrap }
                Text { text: "●  QML        ☆  128        ⑂  24"; color: "#a77ef5"; font.family: "Geist"; font.pixelSize: 11 }
            }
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
