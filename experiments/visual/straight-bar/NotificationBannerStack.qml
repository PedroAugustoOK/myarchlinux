pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "appearance"

Item {
    id: stack

    required property string fontFamily
    required property string iconFamily
    required property real maximumHeight
    property var entries: []
    property bool interactive: true
    property bool animateUpdates: true
    property bool pointerInside: false
    readonly property bool expanded: pointerInside && entries.length > 1

    signal hoverChanged(bool hovered)
    signal activated(string id)
    signal dismissed(string id)
    signal sourceDismissed()

    implicitHeight: Math.min(maximumHeight, cards.implicitHeight)

    HoverHandler {
        enabled: stack.interactive && stack.visible
        onHoveredChanged: {
            if (hovered) {
                collapseDelay.stop()
                stack.pointerInside = true
            } else if (stack.expanded && stack.interactive && stack.visible) {
                collapseDelay.restart()
            } else {
                stack.pointerInside = false
            }
        }
    }

    // The compositor can briefly deliver a leave while applying the expanded input region.
    Timer {
        id: collapseDelay
        interval: 110
        onTriggered: stack.pointerInside = false
    }

    onPointerInsideChanged: hoverChanged(pointerInside)
    onVisibleChanged: if (!visible) {
        collapseDelay.stop()
        pointerInside = false
    }

    onExpandedChanged: {
        if (!expanded) viewport.contentY = 0
        else if (animateUpdates && ShellStyle.animationsEnabled) reveal.restart()
    }

    NumberAnimation {
        id: reveal
        target: related
        property: "opacity"
        from: 0.7
        to: 1
        duration: 105
        easing.type: Easing.OutCubic
    }

    Connections {
        target: ShellStyle
        function onAnimationsEnabledChanged() {
            if (!ShellStyle.animationsEnabled) {
                reveal.stop()
                related.opacity = 1
            }
        }
    }

    Flickable {
        id: viewport
        objectName: "notificationStackViewport"
        anchors.fill: parent
        contentWidth: width
        contentHeight: cards.implicitHeight
        clip: true
        interactive: stack.expanded && contentHeight > height
        acceptedButtons: Qt.NoButton
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: viewport.interactive ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }

        Column {
            id: cards
            width: viewport.width
            spacing: ShellStyle.inlineGap

            BannerCard {
                visible: stack.entries.length > 0
                entry: stack.entries[0] ?? ({})
                groupCount: Math.max(0, stack.entries.length - 1)
                showStack: !stack.expanded
                dismissSource: groupCount > 0
            }

            Column {
                id: related
                visible: stack.expanded
                width: parent.width
                spacing: cards.spacing

                Repeater {
                    model: stack.expanded ? stack.entries.length - 1 : 0

                    BannerCard {
                        required property int index
                        entry: stack.entries[index + 1] ?? ({})
                    }
                }
            }
        }
    }

    component BannerCard: NotificationBanner {
        required property var entry
        width: parent.width
        height: implicitHeight
        fontFamily: stack.fontFamily
        iconFamily: stack.iconFamily
        interactive: stack.interactive
        animateUpdates: stack.animateUpdates
        entryId: entry.id ?? ""
        title: entry.title ?? ""
        message: entry.message ?? ""
        origin: entry.site ? entry.origin : ""
        imageSource: entry.imageSource ?? ""
        iconSource: entry.iconSource ?? ""
        initials: entry.initials ?? ""
        glyph: entry.glyph ?? "\ue7f5"
        critical: entry.critical === true
        progress: entry.progress ?? -1
        onActivated: stack.activated(entryId)
        onContextDismissed: stack.dismissed(entryId)
        onDismissed: {
            if (dismissSource) stack.sourceDismissed()
            else stack.dismissed(entryId)
        }
    }
}
