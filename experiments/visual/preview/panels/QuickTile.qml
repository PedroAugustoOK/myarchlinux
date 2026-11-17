// Partial visual derivative of Minflair QuickSettingsTile, pinned commit; see laboratory README.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    property bool active: false
    property bool available: true
    property bool hasMenu: false
    property bool animationsEnabled: true
    property string label: ""
    property string subtitle: ""
    property string symbol: "•"
    signal toggleRequested()
    signal menuRequested()
    implicitWidth: 200; implicitHeight: 52; radius: 26
    color: Qt.rgba(0.66,0.5,0.96,0.08); opacity: available ? 1 : 0.45
    scale: iconMouse.pressed || textMouse.pressed ? 0.98 : 1
    Behavior on scale { enabled: root.animationsEnabled; NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
    RowLayout {
        anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 12
        Rectangle {
            objectName: "tileIcon"; Layout.preferredWidth: 38; Layout.preferredHeight: 38; radius: 19
            color: root.active ? "#a77ef5" : "#292531"
            Text { anchors.centerIn: parent; text: root.symbol; font.pixelSize: 18; color: root.active ? "#030107" : "#d1d1d1"; scale: iconMouse.containsMouse ? 1.08 : 1
                Behavior on scale { enabled: root.animationsEnabled; NumberAnimation { duration: 150; easing.type: Easing.OutQuint } }
            }
            MouseArea { id: iconMouse; anchors.fill: parent; enabled: root.available; hoverEnabled: true; onClicked: root.toggleRequested() }
            Behavior on color { enabled: root.animationsEnabled; ColorAnimation { duration: 150 } }
        }
        Item {
            Layout.fillWidth: true; Layout.fillHeight: true
            Column { anchors.verticalCenter: parent.verticalCenter; width: parent.width; spacing: 2
                Text { width: parent.width; text: root.label; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 12; font.bold: true; elide: Text.ElideRight }
                Text { width: parent.width; text: root.subtitle; visible: text!==""; color: "#90899a"; font.family: "Geist"; font.pixelSize: 10; elide: Text.ElideRight }
            }
            MouseArea { id: textMouse; anchors.fill: parent; enabled: root.available; hoverEnabled: true; onClicked: if (root.hasMenu && root.active) root.menuRequested(); else root.toggleRequested() }
        }
    }
}
