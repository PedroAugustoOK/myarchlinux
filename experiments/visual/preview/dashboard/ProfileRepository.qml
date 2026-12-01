// Modified from the featured card in Minflair GithubWidget.qml at d2d47d005932455ba5dadf82d7b7fec48c0d0ad6.
// Source and GPLv3 license: ../../README.md and ../../LICENSE. Synthetic metadata and local marks.
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    objectName: "featuredRepository"
    property bool animationsEnabled: true
    property var repository: ({
        name: "example-project",
        description: "A small collection of useful ideas.",
        language: "QML",
        stars: 128,
        forks: 24,
    })
    readonly property color accent: "#a77ef5"
    readonly property color muted: Qt.rgba(209 / 255, 209 / 255, 209 / 255, 0.4)

    visible: repository.name !== "" && repository.name !== "..." && repository.name !== "None"
    implicitHeight: content.implicitHeight + 24
    radius: 8
    color: Qt.rgba(180 / 255, 151 / 255, 234 / 255, 0.06)
    scale: repoHover.hovered ? 1.02 : 1
    Behavior on scale {
        enabled: root.animationsEnabled
        NumberAnimation { duration: 150; easing.type: Easing.OutQuad }
    }
    HoverHandler { id: repoHover }

    component Metric: RowLayout {
        id: metric
        required property string value
        property string mark
        visible: value !== ""
        spacing: 4

        Item {
            implicitWidth: metric.mark === "" ? 6 : 10
            implicitHeight: implicitWidth
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: root.accent
                visible: metric.mark === ""
            }
            Text {
                anchors.centerIn: parent
                text: metric.mark
                font.family: "Geist"
                font.pixelSize: 10
                color: root.accent
            }
        }
        Text {
            text: metric.value
            font.family: "Geist"
            font.pixelSize: 10
            color: root.muted
        }
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 12
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Item {
                implicitWidth: 14
                implicitHeight: 14
                Text {
                    anchors.centerIn: parent
                    text: "◈"
                    font.family: "Geist"
                    font.pixelSize: 14
                    color: root.accent
                }
            }
            Text {
                objectName: "repositoryName"
                Layout.fillWidth: true
                text: root.repository.name
                font.family: "Geist"
                font.pixelSize: 12
                font.bold: true
                elide: Text.ElideRight
                color: "#d1d1d1"
            }
        }
        Text {
            objectName: "repositoryDescription"
            Layout.fillWidth: true
            visible: text !== ""
            text: root.repository.description
            font.family: "Geist"
            font.pixelSize: 10
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            color: root.muted
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 2
            spacing: 14

            Metric { objectName: "repositoryLanguage"; value: root.repository.language }
            Metric {
                objectName: "repositoryStars"
                value: root.repository.stars > 0 ? String(root.repository.stars) : ""
                mark: "☆"
            }
            Metric {
                objectName: "repositoryForks"
                value: root.repository.forks > 0 ? String(root.repository.forks) : ""
                mark: "⑂"
            }
        }
    }
}
