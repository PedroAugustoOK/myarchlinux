// Partial synthetic notification content based on Minflair NotificationDelegateContent.qml.
// GPLv3 provenance: ../README.md. No application icons or notification service.
import QtQuick
import QtQuick.Layouts
Item {
    id: root
    property var notifData: ({})
    property string fontFamily: "Geist"
    objectName: "notificationBody"
    function polishContent() {
        measure.ensurePolished()
        contentRow.ensurePolished()
        texts.ensurePolished()
    }
    // The visible text determines the required height at its actual allocated width.
    implicitHeight: Math.max(24, measure.implicitHeight,
        (app.visible ? app.implicitHeight : 0) +
        (title.visible ? title.implicitHeight : 0) +
        (message.visible ? message.implicitHeight : 0))
    // The source sizes the icon from text height. This width-only premeasurement avoids
    // making the icon width depend cyclically on the width of the displayed text.
    Column {
        id: measure; width: 296; opacity: 0; enabled: false; spacing: 0
        Text { width: parent.width; text: root.notifData.app || ""; font.family: root.fontFamily; font.pixelSize: 9; visible: text!==""; maximumLineCount: 1; elide: Text.ElideRight }
        Text { width: parent.width; text: root.notifData.title || ""; font.family: root.fontFamily; font.pixelSize: 12; font.weight: Font.DemiBold; visible: text!==""; maximumLineCount: 1; elide: Text.ElideRight; wrapMode: Text.Wrap }
        Text { width: parent.width; text: root.notifData.body || ""; font.family: root.fontFamily; font.pixelSize: 10; visible: text!==""; maximumLineCount: 2; elide: Text.ElideRight; wrapMode: Text.Wrap }
    }
    RowLayout {
        id: contentRow
        anchors.fill: parent; spacing: 12
        Rectangle {
            objectName: "notificationIcon"; Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: Math.max(16,Math.round(measure.implicitHeight)); Layout.preferredHeight: Layout.preferredWidth
            radius: 8; color: "#211a2a"
            Text { anchors.centerIn: parent; text: root.notifData.critical ? "!" : "✦"; color: "#a77ef5"; font.family: root.fontFamily; font.bold: true; font.pixelSize: 16 }
        }
        ColumnLayout {
            id: texts; Layout.fillWidth: true; Layout.alignment: Qt.AlignVCenter; spacing: 0
            Text { id: app; objectName: "notificationApp"; Layout.fillWidth: true; Layout.preferredHeight: implicitHeight; text: root.notifData.app || ""; color: "#90899a"; font.family: root.fontFamily; font.pixelSize: 9; maximumLineCount: 1; elide: Text.ElideRight; visible: text!=="" }
            Text { id: title; objectName: "notificationTitle"; Layout.fillWidth: true; Layout.preferredHeight: implicitHeight; text: root.notifData.title || ""; color: "#d1d1d1"; font.family: root.fontFamily; font.pixelSize: 12; font.weight: Font.DemiBold; maximumLineCount: 1; elide: Text.ElideRight; wrapMode: Text.Wrap; visible: text!=="" }
            Text { id: message; objectName: "notificationMessage"; Layout.fillWidth: true; Layout.preferredHeight: implicitHeight; text: root.notifData.body || ""; color: Qt.rgba(0.82,0.82,0.82,0.4); font.family: root.fontFamily; font.pixelSize: 10; maximumLineCount: 2; elide: Text.ElideRight; wrapMode: Text.Wrap; visible: text!=="" }
        }
    }
}
