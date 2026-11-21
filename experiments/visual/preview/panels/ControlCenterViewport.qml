import QtQuick
import QtQuick.Controls

// Temporary presentation wrapper; the provisional panel remains unchanged.
Flickable {
    id: root
    required property var state
    property var widget
    property bool animationsEnabled:true
    property real availableWidth:500
    property real availableHeight:10000
    property alias activePageIndex: content.activePageIndex
    implicitWidth:Math.min(content.implicitWidth,availableWidth)
    implicitHeight:Math.min(content.implicitHeight,availableHeight)
    width:implicitWidth; height:implicitHeight
    contentWidth:content.implicitWidth; contentHeight:content.implicitHeight
    clip:true; boundsBehavior:Flickable.StopAtBounds
    flickableDirection:Flickable.AutoFlickIfNeeded
    ScrollBar.horizontal:ScrollBar { policy:root.contentWidth>root.width ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
    ScrollBar.vertical:ScrollBar { policy:root.contentHeight>root.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
    ControlCenter { id:content; width:implicitWidth; state:root.state; animationsEnabled:root.animationsEnabled; widget:root.widget }
}
