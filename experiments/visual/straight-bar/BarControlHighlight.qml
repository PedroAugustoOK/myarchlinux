pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import "appearance"

Rectangle {
    id: highlight
    required property bool compact
    required property color ink
    required property color hoverFill
    required property bool allowFocus
    required property bool selected
    property string outlineName: "barPanelFocus"

    anchors.fill: parent
    anchors.leftMargin: compact ? 0 : 2
    anchors.rightMargin: anchors.leftMargin
    anchors.topMargin: 3
    anchors.bottomMargin: 3
    z: -1
    color: selected ? DesktopTheme.colors.selected : hover.hovered ? hoverFill : "transparent"

    HoverHandler { id: hover }

    Rectangle {
        objectName: highlight.outlineName
        anchors.fill: parent
        color: "transparent"
        border.color: highlight.ink
        border.width: ShellStyle.focusStroke
        visible: (highlight.parent?.activeFocus ?? false) && (highlight.Window.window?.active ?? false)
                 && highlight.allowFocus
    }

    Rectangle {
        objectName: "barPanelMarker"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: ShellStyle.focusStroke
        color: highlight.ink
        visible: highlight.selected
    }
}
