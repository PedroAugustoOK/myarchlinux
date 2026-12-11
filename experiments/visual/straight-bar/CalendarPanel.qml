pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: panel

    required property string fontFamily
    required property date clockDate
    required property bool twelveHourClock
    property bool showSampleEvents: false
    property date selectedDate: dayAt(clockDate.getFullYear(), clockDate.getMonth(), clockDate.getDate())
    readonly property var calendarLocale: Qt.locale("pt_BR")
    readonly property int firstWeekday: dayAt(selectedDate.getFullYear(), selectedDate.getMonth(), 1).getDay()
    readonly property int selectedIndex: firstWeekday + selectedDate.getDate() - 1
    readonly property string selectedEvent: eventFor(selectedDate)
    readonly property int daysInMonth: dayAt(selectedDate.getFullYear(), selectedDate.getMonth() + 1, 0).getDate()
    readonly property int weekCount: Math.ceil((firstWeekday + daysInMonth) / 7)
    readonly property int preferredWidth: 304
    readonly property int preferredHeight: Math.ceil(contentItem.implicitHeight + padding * 2)
    readonly property color foreground: DesktopTheme.colors.foreground
    readonly property color secondary: DesktopTheme.colors.muted
    readonly property color accent: DesktopTheme.colors.accent
    readonly property color eventColor: "#efacbe"

    signal clockFormatRequested(bool twelveHour)
    signal dayFocusRequested()

    objectName: "calendarPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: 10
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: selectToday()
    onOpened: {
        scroll.resetScroll()
        dayFocusRequested()
    }

    // Local noon keeps calendar-day arithmetic away from midnight clock changes.
    function dayAt(year: int, month: int, day: int): date {
        const result = new Date(2000, 0, 1, 12)
        result.setFullYear(year, month, day)
        return result
    }

    function capitalize(text: string): string {
        return text.charAt(0).toUpperCase() + text.slice(1)
    }

    function sameDay(a: date, b: date): bool {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate()
    }

    function eventFor(day: date): string {
        return showSampleEvents && day.getFullYear() === 2026 && day.getMonth() === 10 && day.getDate() === 15
            ? qsTr("Proclamação da República") : ""
    }

    function selectToday() {
        selectedDate = dayAt(clockDate.getFullYear(), clockDate.getMonth(), clockDate.getDate())
    }

    function moveDays(offset: int) {
        selectedDate = dayAt(selectedDate.getFullYear(), selectedDate.getMonth(), selectedDate.getDate() + offset)
    }

    function moveMonth(offset: int) {
        const year = selectedDate.getFullYear()
        const month = selectedDate.getMonth() + offset
        const lastDay = dayAt(year, month + 1, 0).getDate()
        selectedDate = dayAt(year, month, Math.min(selectedDate.getDate(), lastDay))
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 3

            Text {
                objectName: "calendarMonth"
                Layout.fillWidth: true
                Layout.leftMargin: 4
                text: panel.capitalize(panel.selectedDate.toLocaleDateString(panel.calendarLocale, "MMMM yyyy"))
                color: panel.foreground
                font.family: panel.fontFamily
                font.pixelSize: 16
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            CalendarButton {
                objectName: "calendarPrevious"
                text: "‹"
                Accessible.name: qsTr("Mês anterior")
                Layout.preferredWidth: 28
                onClicked: panel.moveMonth(-1)
            }

            CalendarButton {
                objectName: "calendarNext"
                text: "›"
                Accessible.name: qsTr("Próximo mês")
                Layout.preferredWidth: 28
                onClicked: panel.moveMonth(1)
            }
        }

        PanelScroll {
            id: scroll

            objectName: "calendarScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: scroll.bodyHeight
            revealFocus: panel.opened

            body: ColumnLayout {
                spacing: 8

                Connections {
                    target: panel
                    function onDayFocusRequested() {
                        days.itemAt(panel.selectedIndex)?.forceActiveFocus()
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 7
                    columnSpacing: 3
                    rowSpacing: 2

                    Repeater {
                        model: [qsTr("Dom"), qsTr("Seg"), qsTr("Ter"), qsTr("Qua"), qsTr("Qui"), qsTr("Sex"), qsTr("Sáb")]

                        Text {
                            required property string modelData
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            color: panel.secondary
                            font.family: panel.fontFamily
                            font.pixelSize: 11
                        }
                    }

                    Repeater {
                        id: days
                        model: panel.weekCount * 7

                        Button {
                            id: cell

                            required property int index
                            readonly property date day: panel.dayAt(panel.selectedDate.getFullYear(), panel.selectedDate.getMonth(),
                                1 - panel.firstWeekday + index)
                            readonly property bool inMonth: day.getMonth() === panel.selectedDate.getMonth()
                            readonly property bool today: panel.sameDay(day, panel.clockDate)
                            readonly property bool selected: index === panel.selectedIndex
                            readonly property string eventTitle: panel.eventFor(day)

                            objectName: "calendarDay" + index
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.preferredHeight: 28
                            focusPolicy: selected || activeFocus ? Qt.StrongFocus : Qt.ClickFocus
                            padding: 0
                            Accessible.name: day.toLocaleDateString(panel.calendarLocale, "dddd, d 'de' MMMM 'de' yyyy")
                            Accessible.description: today ? qsTr("Hoje") : eventTitle
                            Accessible.checkable: true
                            Accessible.checked: selected

                            function stepDay(offset: int) {
                                panel.moveDays(offset)
                                panel.dayFocusRequested()
                            }

                            function stepMonth(offset: int) {
                                panel.moveMonth(offset)
                                panel.dayFocusRequested()
                            }

                            Keys.onLeftPressed: stepDay(-1)
                            Keys.onRightPressed: stepDay(1)
                            Keys.onUpPressed: stepDay(-7)
                            Keys.onDownPressed: stepDay(7)
                            Keys.onPressed: event => {
                                switch (event.key) {
                                case Qt.Key_PageUp:
                                    stepMonth(-1)
                                    break
                                case Qt.Key_PageDown:
                                    stepMonth(1)
                                    break
                                case Qt.Key_Home:
                                    panel.selectToday()
                                    panel.dayFocusRequested()
                                    break
                                default:
                                    return
                                }
                                event.accepted = true
                            }

                            onClicked: {
                                panel.selectedDate = day
                                panel.dayFocusRequested()
                            }

                            background: Rectangle {
                                color: cell.selected ? DesktopTheme.colors.selected : cell.hovered ? DesktopTheme.colors.tile : "transparent"
                                border.color: panel.accent
                                border.width: cell.activeFocus ? 2 : 0
                            }

                            contentItem: Text {
                                text: cell.day.getDate()
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                color: cell.today ? panel.accent : cell.inMonth ? panel.foreground : DesktopTheme.colors.muted
                                font.family: panel.fontFamily
                                font.features: ({ tnum: 1 })
                                font.pixelSize: 13
                                font.weight: cell.today || cell.selected ? Font.Medium : Font.Normal
                            }

                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 3
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 8
                                height: 1
                                visible: cell.today && !cell.selected
                                color: panel.accent
                            }

                            Rectangle {
                                anchors.top: parent.top
                                anchors.topMargin: 4
                                anchors.right: parent.right
                                anchors.rightMargin: 4
                                width: 3
                                height: 3
                                visible: cell.eventTitle !== ""
                                color: panel.eventColor
                            }
                        }
                    }
                }

                Text {
                    objectName: "calendarEvent"
                    Layout.fillWidth: true
                    Layout.leftMargin: 4
                    visible: panel.selectedEvent !== ""
                    text: panel.selectedEvent
                    Accessible.name: qsTr("Evento de exemplo: %1").arg(text)
                    color: panel.secondary
                    font.family: panel.fontFamily
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true

            CalendarButton {
                objectName: "calendarToday"
                text: qsTr("Hoje")
                onClicked: {
                    panel.selectToday()
                    panel.dayFocusRequested()
                }
            }

            Item { Layout.fillWidth: true }

            CalendarButton {
                objectName: "calendarFormat"
                text: panel.twelveHourClock ? qsTr("12 h") : qsTr("24 h")
                Accessible.name: qsTr("Formato atual: %1. Alternar formato da hora").arg(text)
                ToolTip.visible: hovered
                ToolTip.delay: 500
                ToolTip.text: qsTr("Alternar formato da hora")
                onClicked: panel.clockFormatRequested(!panel.twelveHourClock)
            }
        }
    }

    component CalendarButton: RadioRow {
        fontFamily: panel.fontFamily
        implicitHeight: 28
        fill: "transparent"
    }
}
