pragma ComponentBehavior: Bound
import QtQuick
import "appearance"

Item {
    id: avatar
    property string imageSource: ""
    property string iconSource: ""
    property string initials: ""
    property string glyph: "\ue7f5"
    property string iconFamily: "sans-serif"
    property string fontFamily: "sans-serif"
    readonly property bool hasPortrait: portrait.status === Image.Ready || initials !== ""
    implicitWidth: 40
    implicitHeight: 40

    Rectangle {
        anchors.fill: parent
        color: DesktopTheme.colors.raised
    }
    Image {
        id: portrait
        objectName: "notificationPortrait"
        anchors.fill: parent
        source: avatar.imageSource
        asynchronous: true
        sourceSize.width: 80
        sourceSize.height: 80
        fillMode: Image.PreserveAspectCrop
        visible: status === Image.Ready
    }
    Text {
        anchors.centerIn: parent
        visible: portrait.status !== Image.Ready && avatar.initials !== ""
        text: avatar.initials
        color: DesktopTheme.colors.accent
        font.family: avatar.fontFamily
        font.pixelSize: 16
        font.weight: Font.Medium
    }
    Image {
        id: applicationIcon
        objectName: "notificationAppIcon"
        anchors.centerIn: parent
        width: 25; height: 25
        source: avatar.hasPortrait ? "" : avatar.iconSource
        asynchronous: true
        sourceSize.width: 50; sourceSize.height: 50
        fillMode: Image.PreserveAspectFit
        visible: status === Image.Ready
    }
    Text {
        objectName: "notificationGenericIcon"
        anchors.centerIn: parent
        visible: !avatar.hasPortrait && applicationIcon.status !== Image.Ready
        text: avatar.glyph
        color: DesktopTheme.colors.accent
        font.family: avatar.iconFamily
        font.pixelSize: 20
    }
    Rectangle {
        objectName: "notificationSourceBadge"
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: -3
        anchors.bottomMargin: -3
        width: 16; height: 16
        color: DesktopTheme.colors.frame
        border.width: 1
        border.color: DesktopTheme.colors.divider
        visible: avatar.hasPortrait && badge.status === Image.Ready
        Image {
            id: badge
            anchors.centerIn: parent
            width: 12; height: 12
            source: avatar.iconSource
            asynchronous: true
            sourceSize.width: 24; sourceSize.height: 24
            fillMode: Image.PreserveAspectFit
        }
    }
}
