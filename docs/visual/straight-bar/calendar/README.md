# Calendar and clock design

The square panel opens below the centered bar clock. It shares the bar's
time and 12/24-hour setting and displays the full date in Brazilian
Portuguese. The calendar starts its weeks on Sunday, following the
[owner's sketch](../README.md#notifications-calendar-and-clock).

| Preview | Details |
| --- | --- |
| [Overview](overview.png) | The current day is focused when opening the panel |
| [Sample event and 12-hour format](event.png) | The selected day and today's outline are distinct |
| [Compact window](compact.png) | The month controls stay visible while the grid scrolls |

Run `./experiments/visual/straight-bar/run.sh` from the repository root and
click the clock, or focus it and press `Enter` or `Space`. Use the left and
right arrows to move one day, the up and down arrows to move one week,
`Page Up` and `Page Down` to change month, and `Home` or **Hoje** to return to
today. `Tab` and `Shift+Tab` reach the month and clock format buttons. `T`
also toggles the format in the standalone preview. `Esc` closes the panel.

A marker identifies the sample November event in the standalone preview.
The experimental Quickshell host uses its system clock and the same calendar
surface. The sample event is local to the standalone design.
[Experimental host commands](../runtime-pilots.md#try-the-experimental-bar-in-hyprland).

## Where to edit

- [CalendarPanel.qml](../../../../experiments/visual/straight-bar/CalendarPanel.qml)
  contains the monthly grid, date arithmetic, keyboard navigation and sample event.
- [TopBar.qml](../../../../experiments/visual/straight-bar/TopBar.qml)
  formats the shared time and handles the clock button.
