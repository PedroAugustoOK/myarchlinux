# Active development round

- **Round** `straight-bar-agent-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `454c7f6c28d27bb8248066c38be5b678b06ac24c`
- **Work branch** `main`
- **Delivery** The requested bell order and an independent IA design with captures.
- **Next actor and action** The owner can review the IA captures. The detailed Notifications review remains deferred.
- **Authorization** The owner requested the bell position and asked to continue. The recent design discussion identified the agent and subscription panel as the next surface.

> Perfeito, revisamos ela depois. Deixe ela entre a IA e o Wifi.
>
> Vamos seguir

## Plan

- Move Notifications between IA and Wi-Fi. Update the button order
  verification and the notification capture that shows the bar.
- Refine the IA panel around agent and subscription status. Keep the default
  disconnected state and add a labeled standalone example for an active
  agent, subscription and usage windows.
- Keep account, usage and agent values local to the design example. Verify
  tab focus and scrolling in compact windows, panel switching and the
  experimental host, then publish the design evidence.

## Result and review

- Moved the bell between IA and Wi-Fi. The
  [Notifications compact capture](../visual/straight-bar/notifications/compact.png)
  shows the new order. Pixels below the 26 px bar matched the prior capture.
- Refined the square IA panel with agent and subscription cards. The
  standalone example adds a labeled sample agent, plan, and five-hour and
  weekly usage windows. The experimental host displays the disconnected
  state.
- Reviewed [three captures](../visual/straight-bar/agent/README.md),
  including the 320 × 220 view scrolled with the arrow keys. Consulted the
  Quickshell MCP for the Qt [ProgressBar](https://doc.qt.io/qt-6.12/qml-qtquick-controls-progressbar.html).
- `qmllint` passed on the four standalone QML files. All five
  straight-bar Python tests passed, including 28 Qt passes. The tests cover
  notification order, example switching, compact scrolling and dismissal.
- The full suite passed all 24 Python tests. The nested Qt suites reported
  387 passes and the existing offscreen skip for the Island shadow raster.
- Two private nested Hyprland runs verified the disconnected 384 × 162
  surface at (888, 34), Escape dismissal, reopening via IPC, and switching to
  Wi-Fi. The bar retained the 26-unit reservation.
