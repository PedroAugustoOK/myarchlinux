# Active development round

- **Round** `straight-bar-calendar-refinement`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `a4c70e6a907c8dd50035a656d14676aaeab96247`
- **Work branch** `main`
- **Delivery** A simplified Calendar panel, comparison captures and validation.
- **Next actor and action** The owner can compare the two calendar designs in the screenshots or Qt preview.
- **Authorization** The owner requested a more minimalist calendar design.

> Tente deixar o calendário mais minimalista

## Plan

- Make the month grid the main content. Shorten the header, trim unused
  calendar rows and simplify the sample event styling.
- Keep Today and a single clock-format toggle as secondary controls. Keep
  keyboard navigation, focus visibility and the date-before-time bar layout.
- Compare wide and compact captures against the previous design, verify the
  existing calendar controls and publish the refinement.

## Result and review

- Made the month grid the main content. The bar displays the time and date.
  The calendar shows only the weeks needed, with Today and a single format
  toggle in the footer. A selected sample event takes one line.
- Reviewed [three captures and the baseline comparison](../visual/straight-bar/calendar/README.md).
  The default panel went from 344 × 361 to 304 × 253. In the 320 × 220
  preview the month navigation and footer stay visible during scrolling.
- `qmllint` passed for CalendarPanel and the standalone entry point. All
  five straight-bar Python tests passed, including 26 Qt passes. The calendar
  cases verify four-, five- and six-week layouts, leap February, focus and
  scrolling, the format toggle and the keyboard shortcut. Consulted the
  Quickshell MCP for [Qt Repeater](https://doc.qt.io/qt-6.12/qml-qtquick-repeater.html).
- All 24 Python tests passed across two runs after discovery was interrupted
  midway. The nested Qt suites reported 385 passes and the existing
  offscreen skip for the Island shadow raster.
- A private nested Hyprland run verified the centered 304 × 253 surface at
  (488, 34) on a 1280 × 720 output, Escape dismissal, IPC reopening, and
  switching to Wi-Fi. The bar reserved 26 logical units.
