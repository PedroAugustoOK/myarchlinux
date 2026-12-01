// Synthetic visual contract derived from Minflair GithubContributionsWidget.qml.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "contributionsCard"
    property int cellCount: 364
    readonly property real cellSize: 11
    readonly property real cellSpacing: 3
    readonly property alias scroll: flick
    implicitWidth: 420; implicitHeight: 16 + 12 + 95 + 28
    radius: 12; color: "#17141d"; border.color: "#37313f"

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
        RowLayout { Layout.fillWidth: true
            Text { text: "◉  Contributions"; font.family: "Geist"; font.pixelSize: 14; font.bold: true; color: "#d1d1d1" }
            Item { Layout.fillWidth: true }
            Text { text: "example-dev"; font.family: "Geist"; font.pixelSize: 10; color: "#908a99" }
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
                onLatestXChanged: contentX = latestX
                Grid {
                    id: grid; rows: 7; flow: Grid.TopToBottom; spacing: 3
                    Repeater { model: root.cellCount
                        Rectangle {
                            required property int index
                            objectName: "contributionCell"; width: 11; height: 11; radius: 2
                            property int level: ((index * 13 + Math.floor(index/7)) % 9 < 4) ? 0 : ((index * 7 + Math.floor(index/11)) % 4 + 1)
                            color: ["#292530", "#43375d", "#66518b", "#8667be", "#a77ef5"][level]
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
