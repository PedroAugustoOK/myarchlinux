// Modified from Minflair GithubContributionsWidget.qml at d2d47d005932455ba5dadf82d7b7fec48c0d0ad6.
// Source and GPLv3 license: ../../README.md and ../../LICENSE. Synthetic data only.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "contributionsCard"
    property var contributionLevels: null
    property string username: "example-dev"
    property int cellCount: contributionLevels !== null && contributionLevels.length > 0
                            ? contributionLevels.length : 364
    readonly property real cellSize: 11
    readonly property real cellSpacing: 3
    readonly property alias scroll: flick
    readonly property color accent: "#a77ef5"
    readonly property color foreground: "#d1d1d1"
    readonly property color emptyCell: Qt.rgba(foreground.r * 0.3 + accent.r * 0.7,
                                               foreground.g * 0.3 + accent.g * 0.7,
                                               foreground.b * 0.3 + accent.b * 0.7, 0.06)
    implicitWidth: 420; implicitHeight: 16 + 12 + 95 + 28
    radius: 12; color: "#17141d"
    border.color: flick.activeFocus ? root.accent : "#37313f"

    function levelFor(index) {
        if (contributionLevels !== null)
            return contributionLevels[index] ?? 0
        return (index * 13 + Math.floor(index / 7)) % 9 < 4
               ? 0 : (index * 7 + Math.floor(index / 11)) % 4 + 1
    }

    function cellColor(level) {
        const opacity = [0, 0.35, 0.6, 0.85, 1][level]
        return opacity ? Qt.rgba(accent.r, accent.g, accent.b, opacity) : emptyCell
    }

    component EdgeFade: Rectangle {
        width: Math.min(24, parent.width / 2)
        height: parent.height
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: root.color }
            GradientStop { position: 1; color: "transparent" }
        }
    }

    ColumnLayout { anchors.fill: parent; anchors.margins: 14; spacing: 12
        RowLayout {
            Layout.fillWidth: true
            Item {
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                Text {
                    anchors.centerIn: parent
                    text: "◉"
                    font.family: "Geist"
                    font.pixelSize: 14
                    font.bold: true
                    color: root.foreground
                }
            }
            Text {
                objectName: "contributionsHeading"
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: "Contributions"
                font.family: "Geist"
                font.pixelSize: 14
                font.bold: true
                color: root.foreground
            }
            Text {
                objectName: "contributionsUsername"
                text: root.username
                visible: text.length > 0
                font.family: "Geist"
                font.pixelSize: 10
                color: Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.4)
            }
        }
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 95
            Flickable {
                id: flick
                objectName: "contributionsScroll"
                anchors.fill: parent
                readonly property real latestX: Math.max(0, contentWidth - width)
                contentWidth: grid.width
                contentHeight: height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.HorizontalFlick
                activeFocusOnTab: true
                Accessible.role: Accessible.Pane
                Accessible.name: qsTr("Contribution grid")
                Keys.onLeftPressed: contentX = Math.max(0, contentX - root.cellSize - root.cellSpacing)
                Keys.onRightPressed: contentX = Math.min(latestX, contentX + root.cellSize + root.cellSpacing)
                onLatestXChanged: contentX = latestX
                Grid {
                    id: grid; rows: 7; flow: Grid.TopToBottom; spacing: root.cellSpacing
                    Repeater { model: root.cellCount
                        Rectangle {
                            required property int index
                            objectName: "contributionCell"
                            width: root.cellSize
                            height: root.cellSize
                            radius: 2
                            readonly property int level: root.levelFor(index)
                            color: root.cellColor(level)
                        }
                    }
                }
            }
            EdgeFade {
                objectName: "contributionsEarlierFade"
                anchors.left: parent.left
                visible: flick.contentX > 4
            }
            EdgeFade {
                objectName: "contributionsLaterFade"
                anchors.right: parent.right
                rotation: 180
                visible: flick.contentX < flick.latestX - 4
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                onWheel: event => {
                    const delta = event.angleDelta.y || event.angleDelta.x
                    const next = Math.max(0, Math.min(flick.latestX, flick.contentX - delta))
                    event.accepted = next !== flick.contentX
                    if (event.accepted)
                        flick.contentX = next
                }
            }
        }
    }
}
