# Active development round

- **Round** `straight-bar-calendar-clock-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `4cb13cf5ca918b0a92a573ce086a3d07728ae98f`
- **Work branch** `main`
- **Delivery** The calendar and clock design, keyboard verification and captures.
- **Next actor and action** Codex implements and verifies the panel below the center clock.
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
