pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    required property date clockDate
    required property string clockTime
    required property bool twelveHourClock
    property bool showSampleEvents: false
    property date selectedDate: dayAt(clockDate.getFullYear(), clockDate.getMonth(), clockDate.getDate())
    readonly property var calendarLocale: Qt.locale("pt_BR")
    readonly property int firstWeekday: dayAt(selectedDate.getFullYear(), selectedDate.getMonth(), 1).getDay()
    readonly property int selectedIndex: firstWeekday + selectedDate.getDate() - 1
    readonly property string selectedEvent: eventFor(selectedDate)
    readonly property int preferredWidth: 344
    readonly property bool compact: width < 328
    readonly property int preferredHeight: Math.ceil(padding * 2 + layout.spacing + header.implicitHeight + scroll.bodyHeight)
    readonly property color foreground: "#e9e1f1"
    readonly property color secondary: "#b2a8bf"
    readonly property color accent: "#cbb8f4"
    readonly property color eventColor: "#efacbe"

    signal clockFormatRequested(bool twelveHour)
    signal dayFocusRequested()

    objectName: "calendarPanel"
    width: Math.min(preferredWidth, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: compact ? 10 : 14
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

    background: Rectangle {
        color: "#1d1b25"
        border.color: "#51485f"
    }

    contentItem: ColumnLayout {
        id: layout
        spacing: panel.compact ? 8 : 12

        ColumnLayout {
            id: header

            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    objectName: "calendarClock"
                    Layout.fillWidth: true
                    text: panel.clockTime
                    color: panel.foreground
                    font.family: panel.fontFamily
                    font.features: ({ tnum: 1 })
                    font.pixelSize: panel.compact ? 26 : 36
                    font.weight: Font.Medium
                }

                CalendarButton {
                    objectName: "calendarFormat12"
                    text: qsTr("12 h")
                    Accessible.name: qsTr("Formato de 12 horas")
                    Accessible.checkable: true
                    Accessible.checked: selected
                    selected: panel.twelveHourClock
                    onClicked: panel.clockFormatRequested(true)
                }

                CalendarButton {
                    objectName: "calendarFormat24"
                    text: qsTr("24 h")
                    Accessible.name: qsTr("Formato de 24 horas")
                    Accessible.checkable: true
                    Accessible.checked: selected
                    selected: !panel.twelveHourClock
                    onClicked: panel.clockFormatRequested(false)
                }
            }

            Text {
                objectName: "calendarFullDate"
                Layout.fillWidth: true
                text: panel.capitalize(panel.clockDate.toLocaleDateString(panel.calendarLocale, "dddd, d 'de' MMMM 'de' yyyy"))
                color: panel.secondary
                font.family: panel.fontFamily
                font.pixelSize: 13
                elide: Text.ElideRight
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 8
                spacing: 4

                CalendarButton {
                    objectName: "calendarPrevious"
                    text: "‹"
                    Accessible.name: qsTr("Mês anterior")
                    onClicked: panel.moveMonth(-1)
                }

                Text {
                    objectName: "calendarMonth"
                    Layout.fillWidth: true
                    text: panel.capitalize(panel.selectedDate.toLocaleDateString(panel.calendarLocale, "MMMM yyyy"))
                    horizontalAlignment: Text.AlignHCenter
                    color: panel.foreground
                    font.family: panel.fontFamily
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                CalendarButton {
                    objectName: "calendarNext"
                    text: "›"
                    Accessible.name: qsTr("Próximo mês")
                    onClicked: panel.moveMonth(1)
                }

                CalendarButton {
                    objectName: "calendarToday"
                    text: qsTr("Hoje")
                    onClicked: {
                        panel.selectToday()
                        panel.dayFocusRequested()
                    }
                }
            }
        }

        PanelScroll {
            id: scroll

            objectName: "calendarScroll"
            Layout.fillWidth: true
            Layout.fillHeight: true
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
                    rowSpacing: 3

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
                        model: 42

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
                            Layout.preferredHeight: panel.compact ? 26 : 30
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
                                color: cell.selected ? panel.accent : cell.hovered ? "#383045" : "transparent"
                                border.color: cell.activeFocus ? panel.foreground : panel.accent
                                border.width: cell.activeFocus ? 2 : cell.today ? 1 : 0
                            }

                            contentItem: Text {
                                text: cell.day.getDate()
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                color: cell.selected ? "#21192c" : cell.inMonth ? panel.foreground : "#91879e"
                                font.family: panel.fontFamily
                                font.features: ({ tnum: 1 })
                                font.pixelSize: 13
                                font.weight: cell.today || cell.selected ? Font.Medium : Font.Normal
                            }

                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 3
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 4
                                height: 3
                                visible: cell.eventTitle !== ""
                                color: cell.selected ? "#654259" : panel.eventColor
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: eventLines.implicitHeight + 16
                    visible: panel.selectedEvent !== ""
                    color: "#383045"

                    ColumnLayout {
                        id: eventLines

                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 2

                        Text {
                            text: qsTr("Evento de exemplo")
                            color: panel.secondary
                            font.family: panel.fontFamily
                            font.pixelSize: 11
                        }
                        Text {
                            objectName: "calendarEvent"
                            Layout.fillWidth: true
                            text: panel.selectedEvent
                            color: panel.foreground
                            font.family: panel.fontFamily
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    component CalendarButton: RadioRow {
        fontFamily: panel.fontFamily
        cornerRadius: 0
        focusBorderWidth: 2
    }
}
