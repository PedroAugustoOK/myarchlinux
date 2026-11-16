// Synthetic partial visual based on Minflair GithubWidget.qml. No network or external assets.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "profileCard"
    property bool profileAvailable: true
    property bool animationsEnabled: true
    implicitWidth: 280; implicitHeight: (profileAvailable ? profile.implicitHeight : missing.implicitHeight) + 32
    radius: 12; color: "#17141d"; border.color: "#37313f"; border.width: 1
    ColumnLayout {
        id: profile; anchors.fill: parent; anchors.margins: 16; spacing: 12; visible: root.profileAvailable
        RowLayout {
            spacing: 14
            Rectangle {
                objectName: "syntheticAvatar"; Layout.preferredWidth: 54; Layout.preferredHeight: 54; radius: 27
                gradient: Gradient { GradientStop { position: 0; color: "#a77ef5" } GradientStop { position: 1; color: "#f57eb6" } }
                scale: avatarHover.hovered ? 1.06 : 1
                Behavior on scale { enabled: root.animationsEnabled; NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
                HoverHandler { id: avatarHover }
                Rectangle { anchors.fill: parent; anchors.margins: 3; radius: width/2; color: "#332b41"
                    Text { anchors.centerIn: parent; text: "✦"; color: "#d1d1d1"; font.pixelSize: 25 }
                }
            }
            ColumnLayout { spacing: 2
                Text { text: "Alex Example"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 16; font.bold: true }
                Text { text: "@example-dev"; color: "#908a99"; font.family: "Geist"; font.pixelSize: 12 }
            }
        }
        Text { Layout.fillWidth: true; text: "Building thoughtful tools, one small idea at a time."; color: "#aaa3b2"; font.family: "Geist"; font.pixelSize: 12; wrapMode: Text.Wrap }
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
            radius: 8; color: "#23202a"; border.color: "#37313f"; scale: repoHover.hovered ? 1.01 : 1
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
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "◎"; font.pixelSize: 32; color: "#a77ef5" }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Username Required"; color: "#d1d1d1"; font.family: "Geist"; font.bold: true }
        Text { width: parent.width; text: "Configure a synthetic profile to view statistics."; color: "#aaa3b2"; font.family: "Geist"; wrapMode: Text.Wrap; horizontalAlignment: Text.AlignHCenter }
    }
}
