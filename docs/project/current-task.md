# Active development round

- **Round** `straight-bar-calendar-clock-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `4cb13cf5ca918b0a92a573ce086a3d07728ae98f`
- **Work branch** `main`
- **Delivery** The calendar and clock design, keyboard verification and captures.
- **Next actor and action** The owner can review the Calendar and Clock captures and try the keyboard flow. Notifications is the proposed next independent surface.
- **Authorization** The owner approved the calendar and clock design in the current design phase.

> faça o calendário e reógio.

## Plan

- Use the square reference for a centered monthly calendar with a large
  clock, full date, today and selected-day states, and a sample event.
- Open from the clock by pointer or keyboard. Start on today, support day
  and month navigation with the keyboard, and show the 12/24-hour options.
  Keep the date-before-time order and the preview shortcut.
- Make the shared panel available in the standalone Qt preview and the
  experimental Quickshell host. Validate compact focus, month boundaries,
  format synchronization and opening/closing behavior.
- Keep event data local to the design preview. Publish verified captures and
  record the host validation scope.

## Result and review

- Implemented the square calendar below the centered clock. The display
  shares the time and 12/24-hour setting with the bar. The standalone preview
  includes one sample event.
- Reviewed [three captures](../visual/straight-bar/calendar/README.md),
  including a 320 × 220 window where the month controls remain fixed above
  the scrolling grid.
- `qmllint` passed for the standalone QML components. All five straight-bar
  Python tests passed, including 26 Qt passes. Tests exercised day and month
  navigation, leap February, tab focus, the 12/24-hour controls, Escape
  and panel switching. Fixed a focus-scroll timing issue exposed by the
  compact Bluetooth test. All six wireless captures matched pixel for pixel
  after the change.
- The complete suite passed across two runs. Discovery finished 14 Python tests
  before the process was interrupted. Running the six remaining modules
  from `tests/` finished the other 10 tests. The nested Qt suites reported
  385 passes and the existing offscreen skip for the Island shadow raster.
- Three private Wayland runs with nested Hyprland and Labwc verified the
  calendar layer at (468, 34), 344 × 361 on a 1280 × 720 output. The bar
  reserved 26 logical units. IPC reopening, Escape and switching to Wi-Fi
  succeeded. The temporary probe reused the namespace setup of the
  [output recovery probe](../../tests/wayland/straight_bar_output_recovery.py).
  Consulted the Quickshell MCP for the
  [PanelWindow](https://quickshell.org/docs/v0.3.2/types/Quickshell/PanelWindow/)
  layout API.
