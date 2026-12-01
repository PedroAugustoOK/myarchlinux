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
        contentRow.ensurePolished()
        texts.ensurePolished()
    }
    // The visible text determines the required height at its actual allocated width.
    implicitHeight: Math.max(24,
        (app.visible ? app.implicitHeight : 0) +
        (title.visible ? title.implicitHeight : 0) +
        (message.visible ? message.implicitHeight : 0))
    RowLayout {
        id: contentRow
        anchors.fill: parent; spacing: 12
        Canvas {
            readonly property bool critical: !!root.notifData.critical
            objectName: "notificationIcon"
            Layout.alignment: Qt.AlignTop | Qt.AlignLeft
            Layout.topMargin: 2
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
            onCriticalChanged: requestPaint()
            onPaint: {
                const c = getContext("2d")
                c.reset()
                c.clearRect(0, 0, width, height)
                c.strokeStyle = "#a77ef5"
                c.lineWidth = 1.5
                c.lineCap = "round"
                c.lineJoin = "round"
                c.beginPath()
                if (critical) {
                    c.moveTo(8, 2)
                    c.lineTo(14.5, 13.5)
                    c.lineTo(1.5, 13.5)
                    c.closePath()
                    c.moveTo(8, 6.5)
                    c.lineTo(8, 9)
                    c.moveTo(8, 11)
                    c.lineTo(8, 11.1)
                } else {
                    c.arc(8, 8, 6, 0, 2 * Math.PI)
                    c.moveTo(8, 5)
                    c.lineTo(8, 5.1)
                    c.moveTo(8, 7.5)
                    c.lineTo(8, 11)
                }
                c.stroke()
            }
        }
        ColumnLayout {
            id: texts; Layout.fillWidth: true; Layout.alignment: Qt.AlignVCenter; spacing: 0
            Text { id: app; objectName: "notificationApp"; Layout.fillWidth: true; Layout.preferredHeight: implicitHeight; text: root.notifData.app || ""; color: "#90899a"; font.family: root.fontFamily; font.pixelSize: 9; maximumLineCount: 1; elide: Text.ElideRight; visible: text!=="" }
            Text { id: title; objectName: "notificationTitle"; Layout.fillWidth: true; Layout.preferredHeight: implicitHeight; text: root.notifData.title || ""; color: "#d1d1d1"; font.family: root.fontFamily; font.pixelSize: 12; font.weight: Font.DemiBold; maximumLineCount: 1; elide: Text.ElideRight; wrapMode: Text.Wrap; visible: text!=="" }
            Text { id: message; objectName: "notificationMessage"; Layout.fillWidth: true; Layout.preferredHeight: implicitHeight; text: root.notifData.body || ""; color: Qt.rgba(0.82,0.82,0.82,0.4); font.family: root.fontFamily; font.pixelSize: 10; maximumLineCount: 2; elide: Text.ElideRight; wrapMode: Text.Wrap; visible: text!=="" }
        }
    }
}
