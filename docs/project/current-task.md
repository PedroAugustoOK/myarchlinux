# Active development round

- **Round** `straight-bar-notifications-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `bbef258b465366d6ce6b6f4dc271057342fc874b`
- **Work branch** `main`
- **Delivery** The independent Notifications design, captures and verification.
- **Next actor and action** The owner can review the Notifications captures and try the archive and keyboard flows.
- **Authorization** The owner asked to continue with the Notifications panel in the design phase.

> Perfeito. Podemos seguir para o painel de notificações.

## Plan

- Use the square reference for a compact list with timestamps, a preview
  Do Not Disturb state, and actions shown when a notification is expanded.
- Add a bell after Monitors, preserving the relative order of the existing
  status buttons. Use sample data for recent, archive, history and empty states.
- Integrate the shared panel with the Qt preview and experimental Quickshell
  host. Verify keyboard focus, compact width, panel switching and the
  read-through history flow. Publish review captures.

## Result and review

- Added the rightmost bell and a square panel. Recent notices show a short
  message and timestamp, with actions exposed when expanded. Archive moves
  notices into read-only history, and Do Not Disturb updates the sample state
  and bell icon.
- Reviewed [five captures](../visual/straight-bar/notifications/README.md)
  including the 320 × 220 keyboard flow. The shared viewport now rechecks
  focused controls when expanding content changes its geometry.
- `qmllint` passed for the standalone QML files. The straight-bar suite
  passed all five Python tests and reported 28 Qt passes, including the
  archive and history flow, compact focus, mute state and overlay switching.
- The full suite passed all 24 Python tests. The nested Qt suites reported
  387 passes and the existing offscreen skip for the Island shadow raster.
- Consulted the Quickshell MCP for the Qt
  [Popup API](https://doc.qt.io/qt-6.12/qml-qtquick-controls-popup.html).
  The bundled icon subset retains the 20 previous glyph outlines and adds
  four symbols under the existing Apache 2.0 license.
- Three private nested Hyprland runs verified a 384 × 319 panel at (888, 34)
  on a 1280 × 720 output, keyboard expansion and Escape with one virtual
  keyboard, IPC reopening and switching to Wi-Fi. The 26-unit reservation
  stayed assigned to the bar.
