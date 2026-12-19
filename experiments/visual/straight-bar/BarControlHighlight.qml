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
    property bool showSelectionMark: true
    property string outlineName: "barPanelFocus"

    anchors.fill: parent
    anchors.leftMargin: compact ? 0 : 2
    anchors.rightMargin: anchors.leftMargin
    anchors.topMargin: 3
    anchors.bottomMargin: 3
    z: -1
    color: selected ? DesktopTheme.colors.selected : hover.hovered ? hoverFill : "transparent"
    radius: ShellStyle.controlRadius

    HoverHandler { id: hover }

    Rectangle {
        objectName: highlight.outlineName
        anchors.fill: parent
        color: "transparent"
        radius: highlight.radius
        border.color: highlight.ink
        border.width: ShellStyle.focusStroke
        visible: (highlight.parent?.activeFocus ?? false) && (highlight.Window.window?.active ?? false)
                 && highlight.allowFocus
    }

    Rectangle {
        objectName: "barPanelMarker"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Math.min(3, highlight.radius)
        anchors.rightMargin: anchors.leftMargin
        anchors.bottom: parent.bottom
        height: ShellStyle.focusStroke
        radius: Math.min(height / 2, highlight.radius)
        color: highlight.ink
        visible: highlight.selected && highlight.showSelectionMark
    }
}
