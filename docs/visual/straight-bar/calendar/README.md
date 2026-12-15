# Calendar and clock design

The square panel opens below the centered bar clock. The month and grid
come first, with only the weeks needed for that month. The clock displays the
time in the bar. **Hoje** and the 12/24-hour format toggle sit below the grid.
Weeks start on Sunday. [Original sketch](../README.md#notifications-calendar-and-clock).

[Light and compact dark refinement](refinement.png)

The redesigned grid uses the same keyboard outline and selection mark as the
menus. The current day keeps its underline when another date is selected.
The event dot uses the theme accent and the full sample event caption can
wrap below the grid. The month controls and footer stay in place as the
calendar body scrolls. Consecutive month navigation retains the chosen
day where possible. From January 31, February displays its last day and
March returns to the 31st. Selecting a different day, moving by one day
or week, or returning to Today starts a new choice.
[Example through leap February and March](month-navigation.png)

| Preview | Details |
| --- | --- |
| [Overview](overview.png) | The current day is focused when opening the panel |
| [Sample event and 12-hour format](event.png) | Selection uses a square outline, today is underlined, and the event appears on one line |
| [Compact window](compact.png) | Month controls and the footer stay visible as the grid scrolls |

[Compare with the first calendar design](https://github.com/PedroAugustoOK/myarchlinux/blob/a4c70e6a907c8dd50035a656d14676aaeab96247/docs/visual/straight-bar/calendar/README.md).

Run `./experiments/visual/straight-bar/run.sh` from the repository root and
click the clock, or focus it and press `Enter` or `Space`. Use the left and
right arrows to move one day, the up and down arrows to move one week,
`Page Up` and `Page Down` to change month, and `Home` or **Hoje** to return to
today. `Tab` and `Shift+Tab` reach the month and footer buttons. Select the
current format in the footer to switch between 12 h and 24 h. `T` also
toggles it in the standalone preview. `Esc` closes the panel.

A marker identifies the sample November event in the standalone preview.
The experimental Quickshell host uses its system clock and the same calendar
surface. The sample event is local to the standalone design.
[Experimental host commands](../runtime-pilots.md#try-the-experimental-bar-in-hyprland).

## Where to edit

- [CalendarPanel.qml](../../../../experiments/visual/straight-bar/CalendarPanel.qml)
  contains the monthly grid, date arithmetic, keyboard navigation and sample event.
- [TopBar.qml](../../../../experiments/visual/straight-bar/TopBar.qml)
  formats the shared time and handles the clock button.
