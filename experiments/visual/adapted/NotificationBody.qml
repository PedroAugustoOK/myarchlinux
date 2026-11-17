// Partial synthetic notification content based on Minflair NotificationDelegateContent.qml.
// GPLv3 provenance: ../README.md. No application icons or notification service.
import QtQuick
import QtQuick.Layouts
Item {
    id: root
    property var notifData: ({})
    objectName: "notificationBody"
    // Measure at the notification's fixed content width; this avoids a height/layout binding cycle.
    implicitHeight: Math.max(24,measure.implicitHeight)
    Column {
        id: measure; width: 296; visible: false; spacing: 0
        Text { width: parent.width; text: root.notifData.app || ""; font.family: "Geist"; font.pixelSize: 9; visible: text!==""; maximumLineCount: 1; elide: Text.ElideRight }
        Text { width: parent.width; text: root.notifData.title || ""; font.family: "Geist"; font.pixelSize: 12; font.weight: Font.DemiBold; visible: text!==""; maximumLineCount: 1; elide: Text.ElideRight; wrapMode: Text.Wrap }
        Text { width: parent.width; text: root.notifData.body || ""; font.family: "Geist"; font.pixelSize: 10; visible: text!==""; maximumLineCount: 2; elide: Text.ElideRight; wrapMode: Text.Wrap }
    }
    RowLayout {
        anchors.fill: parent; spacing: 12
        Rectangle {
            objectName: "notificationIcon"; Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: Math.max(16,Math.round(measure.implicitHeight)); Layout.preferredHeight: Layout.preferredWidth
            radius: 8; color: "#211a2a"
            Text { anchors.centerIn: parent; text: root.notifData.critical ? "!" : "✦"; color: "#a77ef5"; font.family: "Geist"; font.bold: true; font.pixelSize: 16 }
        }
        ColumnLayout {
            id: texts; Layout.fillWidth: true; spacing: 0
            Text { objectName: "notificationApp"; Layout.fillWidth: true; text: root.notifData.app || ""; color: "#90899a"; font.family: "Geist"; font.pixelSize: 9; maximumLineCount: 1; elide: Text.ElideRight; visible: text!=="" }
            Text { objectName: "notificationTitle"; Layout.fillWidth: true; text: root.notifData.title || ""; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 12; font.weight: Font.DemiBold; maximumLineCount: 1; elide: Text.ElideRight; wrapMode: Text.Wrap; visible: text!=="" }
            Text { objectName: "notificationMessage"; Layout.fillWidth: true; text: root.notifData.body || ""; color: Qt.rgba(0.82,0.82,0.82,0.4); font.family: "Geist"; font.pixelSize: 10; maximumLineCount: 2; elide: Text.ElideRight; wrapMode: Text.Wrap; visible: text!=="" }
        }
    }
}
