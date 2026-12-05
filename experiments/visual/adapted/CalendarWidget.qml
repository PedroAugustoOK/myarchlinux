// Modified from Minflair CalendarWidget.qml, d2d47d005932455ba5dadf82d7b7fec48c0d0ad6. See ../README.md and LICENSE.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    activeFocusOnTab: isVisibleOnScreen
    Accessible.role: Accessible.Pane
    Accessible.name: qsTr("Calendar")
    Accessible.description: qsTr("Use Left and Right to change month and Home to return to the current month.")
    Keys.onLeftPressed: shiftMonth(-1)
    Keys.onRightPressed: shiftMonth(1)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) {
            goToToday()
            event.accepted = true
        }
    }

    property var widget: null
    property real calendarWidth: 320
    readonly property bool isVisibleOnScreen: widget !== null && widget.isOpen !== undefined ? widget.isOpen : true
    property date today: new Date(2026, 10, 16, 12, 34, 56)
    property var calendarLocale: Qt.locale("en_US")
    property color foreground: "#d1d1d1"
    property color accent: "#a77ef5"
    property color background: "#030107"
    property color muted: Qt.rgba(foreground.r, foreground.g, foreground.b, 0.4)
    property color bgSecondary: Qt.rgba(foreground.r * 0.3 + accent.r * 0.7, foreground.g * 0.3 + accent.g * 0.7, foreground.b * 0.3 + accent.b * 0.7, 0.06)
    property int viewMonth: today.getMonth()
    property int viewYear: today.getFullYear()
    readonly property bool isCurrentMonth: viewMonth === today.getMonth() && viewYear === today.getFullYear()

    function shiftMonth(delta) {
        let m = viewMonth + delta;
        let y = viewYear;
        while (m < 0) {
            m += 12;
            y--;
        }
        while (m > 11) {
            m -= 12;
            y++;
        }
        viewMonth = m;
        viewYear = y;
    }

    function goToToday() {
        const d = root.today;
        viewMonth = d.getMonth();
        viewYear = d.getFullYear();
    }

    onIsVisibleOnScreenChanged: {
        if (!isVisibleOnScreen)
            goToToday();

    }
    implicitWidth: calendarWidth
    implicitHeight: mainColumn.implicitHeight
    width: implicitWidth
    height: implicitHeight

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (event) => {
            root.shiftMonth(event.angleDelta.y > 0 ? -1 : 1);
        }
    }

    Rectangle {
        objectName: "calendarKeyboardFocus"
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: header.height
        radius: 12
        color: "transparent"
        border.color: root.accent
        visible: root.activeFocus
        z: 1
    }

    ColumnLayout {
        id: mainColumn

        anchors.fill: parent
        spacing: 14

        RowLayout {
            id: header

            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                id: prevBtn
                objectName: "calendarPrevious"

                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                radius: 12
                color: prevArea.containsMouse ? root.bgSecondary : "transparent"

                CalendarText {
                    anchors.centerIn: parent
                    text: "‹"
                    font.bold: true
                    customSize: 14
                }

                MouseArea {
                    id: prevArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.shiftMonth(-1)
                }

            }

            Item {
                objectName: "calendarTitleButton"
                Layout.fillWidth: true
                Layout.preferredHeight: 24

                CalendarText {
                    objectName: "calendarTitle"
                    anchors.centerIn: parent
                    text: root.calendarLocale.monthName(root.viewMonth) + " " + root.viewYear
                    font.bold: true
                    customSize: 14
                    color: root.isCurrentMonth ? root.foreground : root.accent
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: root.isCurrentMonth ? Qt.ArrowCursor : Qt.PointingHandCursor
                    enabled: !root.isCurrentMonth
                    onClicked: root.goToToday()
                }

            }

            Rectangle {
                id: nextBtn
                objectName: "calendarNext"

                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                radius: 12
                color: nextArea.containsMouse ? root.bgSecondary : "transparent"

                CalendarText {
                    anchors.centerIn: parent
                    text: "›"
                    font.bold: true
                    customSize: 14
                }

                MouseArea {
                    id: nextArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.shiftMonth(1)
                }

            }

        }

        DayOfWeekRow {
            objectName: "calendarWeekdays"
            Layout.minimumWidth: 0
            Layout.fillWidth: true
            locale: root.calendarLocale

            delegate: CalendarText {
                objectName: "calendarWeekday-" + index
                text: model.shortName
                horizontalAlignment: Text.AlignHCenter
                customSize: 8 + 2
                color: root.muted
            }

        }

        MonthGrid {
            id: grid
            objectName: "calendarGrid"

            Layout.minimumWidth: 0
            Layout.fillWidth: true
            month: root.viewMonth
            year: root.viewYear
            locale: root.calendarLocale

            delegate: Item {
                id: cell
                objectName: "calendarDay-" + model.year + "-" + model.month + "-" + model.day

                readonly property bool inMonth: model.month === root.viewMonth
                readonly property bool isToday: model.day === root.today.getDate() && model.month === root.today.getMonth() && model.year === root.today.getFullYear()

                implicitWidth: 40
                implicitHeight: 36

                Rectangle {
                    objectName: "calendarDayFill"
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height)
                    height: width
                    radius: width / 2
                    color: cell.isToday ? root.accent : (cellArea.containsMouse && cell.inMonth ? root.bgSecondary : "transparent")
                }

                CalendarText {
                    objectName: "calendarDayText"
                    anchors.centerIn: parent
                    text: model.day
                    customSize: 12
                    font.bold: cell.isToday
                    opacity: cell.inMonth ? 1 : 0.3
                    color: cell.isToday ? root.background : root.foreground
                }

                MouseArea {
                    id: cellArea

                    anchors.fill: parent
                    hoverEnabled: true
                }

            }

        }

    }

}
