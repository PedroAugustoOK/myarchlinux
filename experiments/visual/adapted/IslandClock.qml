// Modified for the MyArchLinux visual experiment, 2026-11-16.
// Source and license: ../README.md and ../LICENSE.
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property bool clickable: true
    property date currentTime: new Date(2026, 10, 16, 12, 34, 56)
    property bool clock24h: true
    property bool clockSeconds: false
    property bool clockShowDate: false
    property string fontFamily: "Geist"
    property real fontScale: 1
    property color foreground: "#d1d1d1"
    property color muted: Qt.rgba(foreground.r, foreground.g, foreground.b, 0.4)
    property color accent: "#a77ef5"
    readonly property string resolvedFontFamily: baseTimeText.fontInfo.family
    signal calendarRequested()

    implicitWidth: clockRow.implicitWidth
    implicitHeight: clockRow.implicitHeight
    width: implicitWidth
    height: implicitHeight

    RowLayout {
        id: clockRow

        anchors.centerIn: parent
        spacing: 0

        Item {
            id: clockBox

            implicitWidth: clockDateLayout.implicitWidth
            implicitHeight: clockDateLayout.implicitHeight
            width: implicitWidth
            height: implicitHeight
            Layout.preferredWidth: implicitWidth
            Layout.preferredHeight: implicitHeight
            Layout.alignment: Qt.AlignVCenter

            RowLayout {
                id: clockDateLayout

                anchors.fill: parent
                spacing: 4

                ClockText {
                    font.family: root.fontFamily
                    fontScale: root.fontScale
                    color: root.foreground
                    id: baseTimeText

                    text: {
                        let t = root.currentTime;
                        if (root.clock24h)
                            return Qt.formatDateTime(t, "HH:mm");

                        let h = t.getHours() % 12 || 12;
                        let m = t.getMinutes().toString().padStart(2, "0");
                        return h + ":" + m;
                    }
                    font.bold: true
                    Layout.alignment: Qt.AlignVCenter
                }

                ClockText {
                    font.family: root.fontFamily
                    fontScale: root.fontScale
                    id: secondsText

                    text: Qt.formatDateTime(root.currentTime, ":ss")
                    font.bold: true
                    color: root.muted
                    visible: root.clockSeconds
                    Layout.alignment: Qt.AlignVCenter
                }

                ClockText {
                    font.family: root.fontFamily
                    fontScale: root.fontScale
                    id: apText

                    text: root.currentTime.getHours() >= 12 ? "PM" : "AM"
                    font.bold: true
                    color: root.accent
                    visible: !root.clock24h
                    Layout.alignment: Qt.AlignVCenter
                }

                ClockText {
                    font.family: root.fontFamily
                    fontScale: root.fontScale
                    id: dateSeparator

                    text: "•"
                    customSize: 6
                    color: root.muted
                    visible: root.clockShowDate
                    Layout.alignment: Qt.AlignVCenter
                }

                ClockText {
                    font.family: root.fontFamily
                    fontScale: root.fontScale
                    id: dateText

                    text: Qt.formatDateTime(root.currentTime, "ddd, d MMM")
                    color: root.muted
                    font.bold: true
                    visible: root.clockShowDate
                    Layout.alignment: Qt.AlignVCenter
                }

            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                enabled: root.clickable
                onClicked: root.calendarRequested()
            }

        }

        // Recording integration intentionally omitted from this idle-only experiment.


    }

}
