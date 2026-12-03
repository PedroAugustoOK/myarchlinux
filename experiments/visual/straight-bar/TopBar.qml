pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

Rectangle {
    id: bar

    property int activeWorkspace: 2
    readonly property bool compact: width < 560
    readonly property int horizontalInset: compact ? 8 : 12
    readonly property color foreground: "#e4e3e8"

    implicitHeight: 32
    color: "#15161a"

    Row {
        objectName: "workspaces"
        anchors.left: parent.left
        anchors.leftMargin: bar.horizontalInset
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Repeater {
            model: 4

            Rectangle {
                id: workspace

                required property int index
                readonly property bool selected: index + 1 === bar.activeWorkspace
                width: bar.compact ? 17 : 25
                height: 22
                color: selected ? "#352d44" : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: workspace.index + 1
                    color: workspace.selected ? "#e2d0ff" : bar.foreground
                    font.pixelSize: 12
                }
            }
        }
    }

    Row {
        objectName: "dateTime"
        anchors.centerIn: parent
        spacing: bar.compact ? 6 : 9

        Text {
            text: "14:27"
            color: bar.foreground
            font.pixelSize: 12
            font.weight: Font.Medium
        }

        Text {
            text: bar.compact ? "03/12" : "Thu, 3 Dec"
            color: "#afadb7"
            font.pixelSize: 12
        }
    }

    Row {
        objectName: "statusItems"
        anchors.right: parent.right
        anchors.rightMargin: bar.horizontalInset
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: [
                { label: "System tray", path: "M4 9 L8 5 L12 9" },
                { label: "Internet", path: "M2 6 Q8 1 14 6 M4 8 Q8 5 12 8 M6 10 Q8 8 10 10 M8 12 L8 13" },
                { label: "Bluetooth", path: "M4 5 L12 11 L8 14 L8 2 L12 5 L4 11" },
                { label: "Volume", path: "M2 6 H5 L8 3 V13 L5 10 H2 Z M10 6 Q13 8 10 10 M12 4 Q16 8 12 12" },
                { label: "Displays", path: "M2 3 H14 V11 H2 Z M8 11 V14 M5 14 H11" }
            ]

            Item {
                id: status

                required property var modelData
                width: bar.compact ? 18 : 27
                height: bar.height
                Accessible.role: Accessible.StaticText
                Accessible.name: modelData.label

                Shape {
                    anchors.centerIn: parent
                    width: 16
                    height: 16

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: bar.foreground
                        strokeWidth: 1.25
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: status.modelData.path }
                    }
                }
            }
        }

        Item {
            width: bar.compact ? 19 : 27
            height: bar.height
            Accessible.role: Accessible.StaticText
            Accessible.name: "AI agent and subscription"

            Text {
                anchors.centerIn: parent
                text: "AI"
                color: bar.foreground
                font.pixelSize: 11
                font.weight: Font.Medium
            }
        }
    }
}
